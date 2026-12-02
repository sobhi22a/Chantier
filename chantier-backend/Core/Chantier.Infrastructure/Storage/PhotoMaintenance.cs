using Chantier.Core.Abstractions;
using Chantier.Core.Entities.Materials;
using Chantier.Core.Materials;
using Chantier.Core.Sync;
using Chantier.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;

namespace Chantier.Infrastructure.Storage;

/// <summary>Ce qu'une passe de maintenance a fait ou constate.</summary>
public sealed record MaintenanceReport(int StagingFilesDeleted, int PendingPhotosExpired, int MissingFiles, int OrphanFiles, int OperationLogsPurged);

/// <summary>
/// Maintenance periodique (R2-10, ADR 0013) : fichiers temporaires abandonnes par un arret brutal, photos en attente depuis trop longtemps, <b>controle de coherence base / disque</b>
/// (rapport seulement : rien n'est supprime automatiquement, ni ligne ni fichier) et purge du journal d'operations de synchronisation. Idempotente ; rien de personnel dans les journaux
/// (des nombres seulement).
/// </summary>
public sealed class PhotoMaintenance(
    ApplicationDbContext db,
    IPhotoStorage storage,
    IOptions<PhotoStorageOptions> storageOptions,
    IOptions<MaterialsOptions> materialsOptions,
    IOptions<SyncOptions> syncOptions,
    TimeProvider time,
    ILogger<PhotoMaintenance> logger)
{
    private const int Page = 500;

    public async Task<MaintenanceReport> RunAsync(CancellationToken cancellationToken = default)
    {
        var staging = storage.DeleteStaleStagingFiles(TimeSpan.FromMinutes(storageOptions.Value.StagingMaxAgeMinutes));
        var expired = await ExpirePendingPhotosAsync(cancellationToken);
        var missing = await CountMissingFilesAsync(cancellationToken);
        var orphans = await CountOrphanFilesAsync(cancellationToken);
        var purged = await PurgeOperationLogsAsync(cancellationToken);

        var report = new MaintenanceReport(staging, expired, missing, orphans, purged);
        if (missing > 0 || orphans > 0)
        {
            // A traiter par l'exploitation (restauration de sauvegarde, controle manuel) : jamais corrige automatiquement.
            logger.LogWarning(
                "Incoherence photos base / disque : {MissingFiles} photos sans fichier, {OrphanFiles} fichiers sans ligne",
                missing, orphans);
        }

        logger.LogInformation(
            "Maintenance photos : {StagingFiles} fichiers temporaires supprimes, {Expired} photos en attente expirees, {Logs} operations de synchronisation purgees",
            staging, expired, purged);
        return report;
    }

    /// <summary>
    /// Une photo <b>de bon</b> dont le fichier n'est jamais arrive (plus de <c>PendingPhotoExpiryDays</c> jours) est supprimee (suppression logique, auteur systeme).
    /// Un justificatif de depense n'expire <b>jamais</b> (ADR 0025) : une semaine sans reseau ne doit pas perdre un recu.
    /// </summary>
    private async Task<int> ExpirePendingPhotosAsync(CancellationToken cancellationToken)
    {
        var limit = time.GetUtcNow().AddDays(-materialsOptions.Value.PendingPhotoExpiryDays);
        var total = 0;
        while (true)
        {
            var batch = await db.Photos
                .Where(photo => photo.DeliveryId != null && photo.ContentStatus == PhotoContentStatus.Pending && photo.CreatedAt < limit)
                .OrderBy(photo => photo.CreatedAt)
                .Take(Page)
                .ToListAsync(cancellationToken);
            if (batch.Count == 0)
            {
                return total;
            }

            db.Photos.RemoveRange(batch);
            await db.SaveChangesAsync(cancellationToken);
            db.ChangeTracker.Clear();
            total += batch.Count;
        }
    }

    private async Task<int> CountMissingFilesAsync(CancellationToken cancellationToken)
    {
        var missing = 0;
        Guid? last = null;
        while (true)
        {
            var query = db.Photos.AsNoTracking().Where(photo => photo.ContentStatus == PhotoContentStatus.Uploaded && photo.StorageKey != null);
            if (last is { } after)
            {
                query = query.Where(photo => photo.Id > after);
            }

            var batch = await query.OrderBy(photo => photo.Id).Take(Page).Select(photo => new { photo.Id, photo.StorageKey }).ToListAsync(cancellationToken);
            if (batch.Count == 0)
            {
                return missing;
            }

            missing += batch.Count(photo => !storage.Exists(photo.StorageKey!));
            last = batch[^1].Id;
        }
    }

    private async Task<int> CountOrphanFilesAsync(CancellationToken cancellationToken)
    {
        var orphans = 0;
        foreach (var keys in storage.EnumerateKeys().Chunk(Page))
        {
            // Lignes supprimees comprises : un fichier dont la photo est supprimee logiquement n'est pas orphelin (restauration possible).
            var known = await db.Photos.IgnoreQueryFilters().AsNoTracking()
                .Where(photo => photo.StorageKey != null && keys.Contains(photo.StorageKey))
                .Select(photo => photo.StorageKey!)
                .ToListAsync(cancellationToken);
            orphans += keys.Length - known.Count;
        }

        return orphans;
    }

    private async Task<int> PurgeOperationLogsAsync(CancellationToken cancellationToken)
    {
        var days = syncOptions.Value.OperationLogRetentionDays;
        if (days <= 0)
        {
            return 0;
        }

        var limit = time.GetUtcNow().AddDays(-days);
        return await db.SyncOperationLogs.Where(log => log.CreatedAt < limit).ExecuteDeleteAsync(cancellationToken);
    }
}

/// <summary>Lance <see cref="PhotoMaintenance"/> apres un delai puis a intervalle regulier ; une erreur est journalisee et la boucle continue.</summary>
public sealed class PhotoMaintenanceWorker(IServiceScopeFactory scopes, IOptions<PhotoStorageOptions> options, ILogger<PhotoMaintenanceWorker> logger) : BackgroundService
{
    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        var interval = options.Value.MaintenanceIntervalMinutes;
        if (interval <= 0)
        {
            return;
        }

        try
        {
            await Task.Delay(TimeSpan.FromMinutes(options.Value.MaintenanceInitialDelayMinutes), stoppingToken);
            using var timer = new PeriodicTimer(TimeSpan.FromMinutes(interval));
            do
            {
                try
                {
                    await using var scope = scopes.CreateAsyncScope();
                    await scope.ServiceProvider.GetRequiredService<PhotoMaintenance>().RunAsync(stoppingToken);
                }
                catch (Exception exception) when (exception is not OperationCanceledException)
                {
                    logger.LogError("Echec de la maintenance des photos {ExceptionType}", exception.GetType().Name);
                }
            }
            while (await timer.WaitForNextTickAsync(stoppingToken));
        }
        catch (OperationCanceledException)
        {
            // Arret de l'application.
        }
    }
}

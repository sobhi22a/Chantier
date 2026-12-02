using Chantier.Core.Abstractions;
using Chantier.Core.Cash;
using Chantier.Core.DTOs.Cash;
using Chantier.Core.DTOs.Materials;
using Chantier.Core.Entities.Cash;
using Chantier.Core.Entities.Materials;
using Chantier.Core.Exceptions;
using Chantier.Core.Identity;
using Chantier.Core.Materials;
using Chantier.Infrastructure.Imaging;
using Chantier.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;

namespace Chantier.Infrastructure.Services.Cash;

/// <summary>
/// Justificatifs de depense (ADR 0025) : meme envoi en deux temps que les photos de bon (<see cref="JpegUpload"/>), mais routes, droits et synchro
/// distincts. Une photo de depense n'expire jamais ; elle se retire tant que la depense n'est pas controlee. Pour qui ne voit pas la caisse, elle
/// est introuvable.
/// </summary>
public sealed class CashPhotoService(
    ApplicationDbContext db,
    CashAccess access,
    IPhotoStorage storage,
    IOptions<CashOptions> options,
    IOptions<PhotoStorageOptions> storageOptions,
    TimeProvider time) : ICashPhotoService
{
    private long MaxBytes => storageOptions.Value.MaxPhotoBytes;

    public async Task<CashPhotoCreationResult> CreateAsync(
        Guid boxId, Guid expenseId, CreatePhotoDto dto, CashActionContext? context = null, CancellationToken cancellationToken = default)
    {
        context ??= CashActionContext.Api;
        await access.RequireAsync(Permissions.CashBoxesUse, cancellationToken);
        JpegUpload.CheckMetadata(dto, MaxBytes);
        var clientId = dto.ClientId!.Value;

        return await CashWrites.RunAsync(db, async () =>
        {
            await AppLocks.AcquireAsync(db, CashLocks.Box(boxId), cancellationToken);
            var box = await access.HolderBoxAsync(boxId, cancellationToken);
            var expense = await LoadExpenseAsync(boxId, expenseId, cancellationToken);

            // Renvoi : les memes metadonnees, avant tout controle d'etat. Lignes retirees comprises (l'index unique les garde).
            var known = await db.Photos.IgnoreQueryFilters([QueryFilterNames.SoftDelete])
                .FirstOrDefaultAsync(photo => photo.SiteId == expense.SiteId && photo.ClientId == clientId, cancellationToken);
            if (known is not null)
            {
                if (known.CashExpenseId != expenseId || known.IsDeleted)
                {
                    throw CashTransferInput.ClientIdAlreadyUsed();
                }

                return new CashPhotoCreationResult(Response(known, box.Id), Created: false);
            }

            box.EnsureOpen();
            expense.EnsureAcceptsPhoto();

            // Une photo en attente garde sa place : elle n'expire jamais (le titulaire peut la retirer).
            var live = await db.Photos.Where(photo => photo.CashExpenseId == expenseId).ToListAsync(cancellationToken);
            if (live.Count >= options.Value.MaxPhotosPerExpense)
            {
                throw new DomainRuleException(ErrorCodes.PhotosTropNombreuses, "Le nombre maximal de photos est atteint.");
            }

            var photo = Photo.CreateForExpense(
                expense.SiteId, expense.Id, clientId, dto.ClientCreatedAt, dto.TakenAt!.Value, dto.SizeBytes!.Value, dto.Sha256!.ToLowerInvariant());
            db.Photos.Add(photo);
            CountPhotos(expense, [.. live, photo]);
            box.RecordHolderOperation(time.GetUtcNow());
            await db.SaveChangesAsync(cancellationToken);

            return new CashPhotoCreationResult(Response(photo, box.Id), Created: true);
        }, cancellationToken);
    }

    public async Task<CashPhotoResponse> UploadAsync(
        Guid photoId, Stream content, string? contentType, long? declaredLength, CashActionContext? context = null, CancellationToken cancellationToken = default)
    {
        context ??= CashActionContext.Api;
        await access.RequireAsync(Permissions.CashBoxesUse, cancellationToken);
        JpegUpload.CheckContent(contentType, declaredLength, MaxBytes);

        var (photo, expense) = await LoadPhotoAsync(photoId, cancellationToken);
        var box = await access.HolderBoxAsync(expense.CashBoxId, cancellationToken);
        await using var metered = new MeteredStream(content, MaxBytes);

        // Deja envoyee : le meme contenu est un renvoi (200 sans effet), un autre contenu est refuse.
        if (photo.IsUploaded)
        {
            return await JpegUpload.IsSameContentAsync(metered, photo, cancellationToken)
                ? Response(photo, box.Id)
                : throw new ConflictException(Response(photo, box.Id), ErrorCodes.PhotoDejaEnvoyee);
        }

        // Le fichier, hors base, est ecrit avant la transaction et supprime si elle echoue (A-12). Une caisse cloturee recoit encore le fichier
        // d'une photo deja declaree.
        var (key, storedBytes) = await JpegUpload.StoreAsync(storage, metered, photo, time.GetUtcNow(), cancellationToken);
        var used = false;
        try
        {
            var response = await CashWrites.RunAsync(db, async () =>
            {
                await AppLocks.AcquireAsync(db, CashLocks.Box(box.Id), cancellationToken);
                var lockedBox = await access.HolderBoxAsync(box.Id, cancellationToken);
                var (current, linked) = await LoadPhotoAsync(photoId, cancellationToken);

                // Un autre envoi du meme fichier a gagne la course : le notre est sans effet.
                if (current.IsUploaded)
                {
                    used = false;
                    return Response(current, lockedBox.Id);
                }

                current.MarkUploaded(key, storedBytes, time.GetUtcNow());
                var live = await db.Photos.Where(candidate => candidate.CashExpenseId == linked.Id).ToListAsync(cancellationToken);
                CountPhotos(linked, live);

                // La photo n'existe pour de bon qu'ici : l'historique n'avance qu'avec le fichier.
                CashHistory.Expense(db, linked, CashEventType.PhotoAdded, context, linked.Status);
                lockedBox.RecordHolderOperation(time.GetUtcNow());
                await db.SaveChangesAsync(cancellationToken);
                used = true;
                return Response(current, lockedBox.Id);
            }, cancellationToken);

            if (!used)
            {
                await storage.DeleteAsync(key, CancellationToken.None);
            }

            return response;
        }
        catch
        {
            // Jamais de fichier orphelin si l'ecriture de la ligne echoue.
            await storage.DeleteAsync(key, CancellationToken.None);
            throw;
        }
    }

    public async Task<CashPhotoContent> OpenAsync(Guid photoId, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(Permissions.CashBoxesView, cancellationToken);
        var (photo, expense) = await LoadPhotoAsync(photoId, cancellationToken);
        await access.VisibleBoxAsync(expense.CashBoxId, cancellationToken);

        if (photo.StorageKey is not { } key || storage.OpenRead(key) is not { } stream)
        {
            throw new NotFoundException();
        }

        return new CashPhotoContent(stream, photo.ContentType);
    }

    public async Task RemoveAsync(
        Guid boxId, Guid expenseId, Guid photoId, CashActionContext? context = null, CancellationToken cancellationToken = default)
    {
        context ??= CashActionContext.Api;
        await access.RequireAsync(Permissions.CashBoxesUse, cancellationToken);

        await CashWrites.RunAsync(db, async () =>
        {
            await AppLocks.AcquireAsync(db, CashLocks.Box(boxId), cancellationToken);
            var box = await access.HolderBoxAsync(boxId, cancellationToken);
            var expense = await LoadExpenseAsync(boxId, expenseId, cancellationToken);
            var photo = await db.Photos.IgnoreQueryFilters([QueryFilterNames.SoftDelete])
                    .FirstOrDefaultAsync(candidate => candidate.Id == photoId && candidate.CashExpenseId == expenseId, cancellationToken)
                ?? throw new NotFoundException();

            // Deja retiree : rien a faire.
            if (photo.IsDeleted)
            {
                return false;
            }

            box.EnsureOpen();
            expense.EnsureEditable();
            var remaining = await db.Photos
                .Where(candidate => candidate.CashExpenseId == expenseId && candidate.Id != photoId)
                .ToListAsync(cancellationToken);
            if (remaining.Count == 0 && expense.NoProofReasonCode is null)
            {
                throw new DomainRuleException(
                    ErrorCodes.JustificatifOuMotifObligatoire, "Ajoutez une autre photo ou un motif avant de retirer la dernière.");
            }

            // Suppression logique (intercepteur d'audit) : le fichier reste, rien n'est efface.
            db.Photos.Remove(photo);
            CountPhotos(expense, remaining);
            CashHistory.Expense(db, expense, CashEventType.PhotoRemoved, context, expense.Status);
            box.RecordHolderOperation(time.GetUtcNow());
            await db.SaveChangesAsync(cancellationToken);
            return true;
        }, cancellationToken);
    }

    // --- Outils ---

    private static void CountPhotos(CashExpense expense, IReadOnlyCollection<Photo> live)
        => expense.SetPhotoCounts(live.Count(photo => photo.IsUploaded), live.Count(photo => !photo.IsUploaded));

    private static CashPhotoResponse Response(Photo photo, Guid boxId) => new(
        photo.Id, photo.ClientId, photo.CashExpenseId!.Value, boxId, photo.SiteId, photo.TakenAt, photo.ContentType, photo.SizeBytes,
        photo.ContentStatus, photo.Version, photo.CreatedAt);

    private async Task<CashExpense> LoadExpenseAsync(Guid boxId, Guid expenseId, CancellationToken cancellationToken)
        => await db.CashExpenses.FirstOrDefaultAsync(expense => expense.Id == expenseId && expense.CashBoxId == boxId, cancellationToken)
            ?? throw new NotFoundException();

    /// <summary>Une photo <b>de depense</b> et sa depense (une photo de bon est introuvable ici). Le droit sur la caisse se verifie ensuite.</summary>
    private async Task<(Photo Photo, CashExpense Expense)> LoadPhotoAsync(Guid photoId, CancellationToken cancellationToken)
    {
        var photo = await db.Photos.FirstOrDefaultAsync(candidate => candidate.Id == photoId && candidate.CashExpenseId != null, cancellationToken)
            ?? throw new NotFoundException();
        var expense = await db.CashExpenses.FirstAsync(candidate => candidate.Id == photo.CashExpenseId, cancellationToken);
        return (photo, expense);
    }
}

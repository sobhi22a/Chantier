using System.Globalization;
using System.Text.Json;
using Chantier.Core.Abstractions;
using Chantier.Core.Attendances;
using Chantier.Core.Entities.Attendances;
using Chantier.Core.Entities.Sync;
using Chantier.Core.Exceptions;
using Chantier.Core.Identity;
using Chantier.Core.Materials;
using Chantier.Core.Sites;
using Chantier.Core.Sync;
using Chantier.Core.Validation;
using Chantier.Infrastructure.Persistence;
using Chantier.Infrastructure.Services.Payroll;
using Microsoft.EntityFrameworkCore;

namespace Chantier.Infrastructure.Sync;

/// <summary>
/// Pointage vers le telephone (ADR 0027) : reserve a qui pointe (<c>Attendance.Update</c>), limite aux personnes de ses chantiers et a la
/// <b>fenetre</b> du mois en cours et du precedent. Entite par personne, pas par chantier : <c>SiteId</c> nul. Une saisie retiree = pierre tombale.
/// </summary>
public sealed class AttendanceSyncSource(ApplicationDbContext db, IUserDirectory directory, TimeProvider time) : ISyncSource
{
    /// <summary>Premier jour envoye au telephone : le 1er du mois precedent.</summary>
    public static DateOnly FirstDay(DateOnly today) => new DateOnly(today.Year, today.Month, 1).AddMonths(-1);

    public async Task<IReadOnlyList<SyncChangeRow>> ReadAsync(SyncScope scope, ulong since, ulong upper, int take, CancellationToken cancellationToken = default)
    {
        if (!scope.Permissions.Contains(Permissions.AttendanceUpdate) || scope.SiteFilter is not null)
        {
            return [];
        }

        var from = FirstDay(AlgeriaDate.Today(time));
        var query = db.Attendances.AsNoTracking()
            .IgnoreQueryFilters([QueryFilterNames.SoftDelete])
            .Where(mark => mark.RowVersion > since && mark.RowVersion < upper && mark.Date >= from);
        if (scope.VisibleSiteIds is { } visible)
        {
            // Le filtre de suppression logique est leve pour toute la requete : les affectations retirees sont exclues ici.
            query = query.Where(mark =>
                db.SiteTiers.Any(link => link.DeletedAt == null && link.TierId == mark.TierId && visible.Contains(link.SiteId))
                || db.SiteMembers.Any(member => member.DeletedAt == null && member.UserId == mark.TierId && visible.Contains(member.SiteId)));
        }

        var marks = await query.OrderBy(mark => mark.RowVersion).Take(take).ToListAsync(cancellationToken);
        var names = await directory.GetNamesAsync(marks.Select(mark => mark.UpdatedBy ?? mark.CreatedBy), cancellationToken);

        return marks.Select(mark => new SyncChangeRow(
            SyncEntities.Attendance,
            mark.Id,
            null,
            mark.RowVersion,
            mark.IsDeleted
                ? null
                : new SyncAttendanceData(
                    mark.Id,
                    mark.TierId,
                    mark.Date,
                    mark.Type,
                    mark.Note,
                    names.TryGetValue(mark.UpdatedBy ?? mark.CreatedBy, out var name) ? name : null,
                    mark.Version))).ToList();
    }
}

/// <summary>
/// Pointage saisi hors ligne (ADR 0027) : une seule operation, <c>update</c> de l'etat d'une personne a une date
/// (<c>type</c> nul = presente). Comparaison a trois valeurs (ADR 0011) : la premiere saisie arrivee est retenue, l'autre est un conflit.
/// Journalisee : un renvoi rend le meme resultat sans rien rejouer.
/// </summary>
public sealed class AttendanceSyncPushHandler(
    ICurrentUser currentUser,
    IUserPermissions permissions,
    IAttendanceService attendance,
    SyncOperationLogService journal,
    ApplicationDbContext db) : ISyncPushHandler
{
    private const string TypeField = "type";
    private const string NoteField = "note";

    private sealed record Value(AttendanceType? Type, string? Note);

    private sealed record Payload(Guid? TierId, string? Date, AttendanceType? Type, string? Note, Value? Base);

    public string Entity => SyncEntities.Attendance;

    public async Task<SyncPushResult> HandleAsync(SyncOperation operation, CancellationToken cancellationToken = default)
    {
        if (operation.Operation != SyncOperations.Update)
        {
            return SyncPushResult.Rejected(operation.ClientId, ErrorCodes.EntiteNonSynchronisable);
        }

        if (!await permissions.HasAsync(Permissions.AttendanceUpdate, cancellationToken))
        {
            throw new ForbiddenException();
        }

        var (tierId, date, proposed, start) = Read(operation);

        return await DbTransactions.RunAsync(
            db,
            async () =>
            {
                await AppLocks.AcquireAsync(db, PayrollService.Lock, cancellationToken);
                if (await journal.FindAsync(operation.ClientId, cancellationToken) is { } known)
                {
                    return await ReplayAsync(known, operation, tierId, date, cancellationToken);
                }

                var result = await ApplyAsync(operation.ClientId, tierId, date, proposed, start, cancellationToken);
                journal.Add(
                    operation,
                    result.Status == SyncStatuses.Duplicate ? SyncOperationLog.OutcomeApplied : result.Status,
                    result.Code,
                    null,
                    result.ConflictFields);
                await db.SaveChangesAsync(cancellationToken);
                return result;
            },
            cancellationToken);
    }

    private async Task<SyncPushResult> ApplyAsync(
        Guid clientId, Guid tierId, DateOnly date, Value proposed, Value start, CancellationToken cancellationToken)
    {
        var current = await attendance.FindAsync(tierId, date, cancellationToken);

        // Seuls les champs que le telephone a changes sont compares : un motif ajoute par un autre ne gene pas.
        var changes = new Dictionary<string, string?>();
        if (proposed.Type != start.Type)
        {
            changes[TypeField] = proposed.Type?.ToString();
        }

        if (proposed.Type is not null && proposed.Note != start.Note)
        {
            changes[NoteField] = proposed.Note;
        }

        var merge = FieldMergeEvaluator.Evaluate(
            new Dictionary<string, string?> { [TypeField] = current.Type?.ToString(), [NoteField] = current.Note },
            new Dictionary<string, string?> { [TypeField] = start.Type?.ToString(), [NoteField] = start.Note },
            changes);

        // Un motif seul sur une saisie retiree entre-temps : rien ou le porter.
        var orphanNote = current.Type is null && !changes.ContainsKey(TypeField) && changes.ContainsKey(NoteField);
        if (merge.HasConflict || orphanNote)
        {
            return SyncPushResult.Conflict(clientId, current, ErrorCodes.ConflitVersion, orphanNote ? [TypeField] : merge.Conflicts);
        }

        if (merge.ToApply.Count == 0)
        {
            return SyncPushResult.Duplicate(clientId, current);
        }

        var type = merge.ToApply.Contains(TypeField) ? proposed.Type : current.Type;
        if (type is { } kept)
        {
            var note = merge.ToApply.Contains(NoteField) ? proposed.Note : current.Note;
            await attendance.SetAsync(tierId, date, new SetAttendanceDto(kept, note), cancellationToken);
        }
        else
        {
            await attendance.RemoveAsync(tierId, date, cancellationToken);
        }

        return SyncPushResult.Applied(clientId, await attendance.FindAsync(tierId, date, cancellationToken));
    }

    private async Task<SyncPushResult> ReplayAsync(
        SyncOperationLog log, SyncOperation operation, Guid tierId, DateOnly date, CancellationToken cancellationToken)
    {
        if (log.UserId != currentUser.Id)
        {
            return SyncPushResult.Rejected(operation.ClientId, ErrorCodes.Validation);
        }

        var current = await attendance.FindAsync(tierId, date, cancellationToken);
        return log.Outcome == SyncOperationLog.OutcomeConflict
            ? SyncPushResult.Conflict(operation.ClientId, current, log.Code, log.ConflictFields?.Split(',', StringSplitOptions.RemoveEmptyEntries))
            : SyncPushResult.Duplicate(operation.ClientId, current);
    }

    private static (Guid TierId, DateOnly Date, Value Proposed, Value Start) Read(SyncOperation operation)
    {
        Payload? payload;
        try
        {
            payload = operation.Payload is { ValueKind: JsonValueKind.Object } element ? element.Deserialize<Payload>(SyncJson.Options) : null;
        }
        catch (JsonException)
        {
            // Pas d'echo de la valeur recue.
            payload = null;
        }

        if (payload?.TierId is not { } tierId || payload.Base is not { } start)
        {
            throw new Core.Exceptions.ValidationException("payload", "Le contenu de l'opération est invalide.");
        }

        if (!DateOnly.TryParseExact(payload.Date, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out var date))
        {
            throw new Core.Exceptions.ValidationException("date", "La date est incomplète ou impossible.", ErrorCodes.DateInvalide);
        }

        return (tierId, date, new Value(payload.Type, Trimmed(payload.Note)), new Value(start.Type, Trimmed(start.Note)));
    }

    private static string? Trimmed(string? value) => string.IsNullOrWhiteSpace(value) ? null : value.Trim();
}

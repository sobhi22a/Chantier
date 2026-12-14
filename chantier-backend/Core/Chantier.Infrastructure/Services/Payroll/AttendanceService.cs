using Chantier.Core.Abstractions;
using Chantier.Core.Attendances;
using Chantier.Core.Entities.Attendances;
using Chantier.Core.Exceptions;
using Chantier.Core.Identity;
using Chantier.Core.Materials;
using Chantier.Core.Payroll;
using Chantier.Core.Sites;
using Chantier.Core.Validation;
using Chantier.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace Chantier.Infrastructure.Services.Payroll;

/// <summary>
/// Pointage mensuel. Sans <c>AllSites.View</c>, on ne voit et ne pointe que les personnes de ses chantiers (ouvriers affectes,
/// comptes membres). Les ecritures passent sous le verrou de la paie, qui lit ces jours. Motifs : jamais dans les logs (regle 8).
/// </summary>
public sealed class AttendanceService(
    ApplicationDbContext db,
    IUserDirectory directory,
    ICurrentUser currentUser,
    IUserPermissions permissions,
    TimeProvider time) : IAttendanceService
{
    public async Task<AttendanceMonthResponse> MonthAsync(
        string? month, PayrollPersonKind? kind = null, CancellationToken cancellationToken = default)
    {
        var period = MonthText.Parse(month);
        var visible = await VisibleAsync(cancellationToken);
        var marks = await db.Attendances.AsNoTracking()
            .Where(mark => mark.Date >= period.From && mark.Date <= period.To)
            .OrderBy(mark => mark.Date)
            .ToListAsync(cancellationToken);
        var byPerson = marks.ToLookup(mark => mark.TierId);
        var names = await directory.GetNamesAsync(marks.Select(mark => mark.UpdatedBy ?? mark.CreatedBy), cancellationToken);

        var rows = (await PayrollPeople.ListAsync(db, cancellationToken))
            .Where(person => visible is null || visible.Contains(person.Id))
            // Les personnes parties restent visibles les mois ou elles ont ete pointees.
            .Where(person => person.IsActive || byPerson.Contains(person.Id))
            .Where(person => kind is null || person.Kind == kind)
            .OrderBy(person => NameNormalizer.Normalize(person.FullName), StringComparer.Ordinal)
            .ThenBy(person => person.Id)
            .Select(person => new AttendanceRow(
                person.Id,
                person.Kind,
                person.FullName,
                person.IsActive,
                byPerson[person.Id].Sum(mark => Attendance.DaysOf(mark.Type)),
                byPerson[person.Id].Count(mark => mark.Type == AttendanceType.Late),
                byPerson[person.Id].Select(mark => ToResponse(mark, names)).ToList()))
            .ToList();

        return new AttendanceMonthResponse(MonthText.Of(period.From), AlgeriaDate.Today(time), rows);
    }

    public async Task<SyncAttendanceData> FindAsync(Guid tierId, DateOnly date, CancellationToken cancellationToken = default)
    {
        await EnsureVisibleAsync(tierId, cancellationToken);
        var mark = await db.Attendances.AsNoTracking()
            .FirstOrDefaultAsync(candidate => candidate.TierId == tierId && candidate.Date == date, cancellationToken);
        if (mark is null)
        {
            return new SyncAttendanceData(null, tierId, date, null, null, null, null);
        }

        var names = await directory.GetNamesAsync([mark.UpdatedBy ?? mark.CreatedBy], cancellationToken);
        var response = ToResponse(mark, names);
        return new SyncAttendanceData(mark.Id, tierId, date, mark.Type, mark.Note, response.RecordedByName, mark.Version);
    }

    public async Task<AttendanceMarkResponse> SetAsync(
        Guid tierId, DateOnly date, SetAttendanceDto dto, CancellationToken cancellationToken = default)
    {
        if (date.Year < 2000 || date > AlgeriaDate.Today(time))
        {
            throw new Core.Exceptions.ValidationException(
                "date", "La date ne peut pas être dans le futur.", ErrorCodes.DateInvalide);
        }

        await EnsureVisibleAsync(tierId, cancellationToken);
        var saved = await WriteAsync(
            async () =>
            {
                await PayrollPeople.EnsureTierAsync(db, tierId, cancellationToken);
                var mark = await LoadAsync(tierId, date, cancellationToken);
                if (mark is null)
                {
                    mark = Attendance.Create(tierId, date, dto.Type, dto.Note);
                    db.Attendances.Add(mark);
                }
                else
                {
                    mark.Set(dto.Type, dto.Note);
                }

                await db.SaveChangesAsync(cancellationToken);
                return mark;
            },
            cancellationToken);

        var names = await directory.GetNamesAsync([saved.UpdatedBy ?? saved.CreatedBy], cancellationToken);
        return ToResponse(saved, names);
    }

    public async Task RemoveAsync(Guid tierId, DateOnly date, CancellationToken cancellationToken = default)
    {
        await EnsureVisibleAsync(tierId, cancellationToken);
        await WriteAsync(
            async () =>
            {
                var mark = await LoadAsync(tierId, date, cancellationToken);
                if (mark is null)
                {
                    return false;
                }

                // Suppression logique : qui a retire l'absence, et quand, reste connu.
                db.Attendances.Remove(mark);
                await db.SaveChangesAsync(cancellationToken);
                return true;
            },
            cancellationToken);
    }

    private Task<Attendance?> LoadAsync(Guid tierId, DateOnly date, CancellationToken cancellationToken)
        => db.Attendances.FirstOrDefaultAsync(mark => mark.TierId == tierId && mark.Date == date, cancellationToken);

    /// <summary>Personnes des chantiers de l'utilisateur ; <c>null</c> : toutes.</summary>
    private async Task<HashSet<Guid>?> VisibleAsync(CancellationToken cancellationToken)
    {
        var userId = currentUser.Id ?? throw new NotFoundException();
        if (await permissions.HasAsync(Permissions.AllSitesView, cancellationToken))
        {
            return null;
        }

        var sites = db.SiteMembers.Where(member => member.UserId == userId).Select(member => member.SiteId);
        var workers = await db.SiteTiers.Where(link => sites.Contains(link.SiteId)).Select(link => link.TierId)
            .ToListAsync(cancellationToken);
        var accounts = await db.SiteMembers.Where(member => sites.Contains(member.SiteId)).Select(member => member.UserId)
            .ToListAsync(cancellationToken);
        return workers.Concat(accounts).ToHashSet();
    }

    /// <summary>Personne inconnue ou hors de mes chantiers : meme reponse.</summary>
    private async Task EnsureVisibleAsync(Guid tierId, CancellationToken cancellationToken)
    {
        var visible = await VisibleAsync(cancellationToken);
        if ((visible is not null && !visible.Contains(tierId))
            || (await PayrollPeople.ListAsync(db, cancellationToken)).All(person => person.Id != tierId))
        {
            throw new NotFoundException();
        }
    }

    private Task<T> WriteAsync<T>(Func<Task<T>> action, CancellationToken cancellationToken)
        => DbTransactions.RunAsync(
            db,
            async () =>
            {
                await AppLocks.AcquireAsync(db, PayrollService.Lock, cancellationToken);
                return await action();
            },
            cancellationToken);

    private static AttendanceMarkResponse ToResponse(Attendance mark, IReadOnlyDictionary<Guid, string> names)
        => new(
            mark.Date,
            mark.Type,
            mark.Note,
            names.TryGetValue(mark.UpdatedBy ?? mark.CreatedBy, out var name) ? name : null,
            mark.UpdatedAt ?? mark.CreatedAt);
}

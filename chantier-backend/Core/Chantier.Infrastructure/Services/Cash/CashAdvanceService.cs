using System.Globalization;
using Chantier.Core.Cash;
using Chantier.Core.DTOs.Cash;
using Chantier.Core.Entities.Cash;
using Chantier.Core.Exceptions;
using Chantier.Core.Identity;
using Chantier.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace Chantier.Infrastructure.Services.Cash;

/// <summary>
/// Avances aux personnes (US-CAI-005) : somme des depenses des categories « personne », par personne et par chantier, sur le mois de <b>la date de la
/// depense</b>. Saisies, a completer et approuvees comptent ; les rejetees sont montrees a part ; les annulees n'existent pas. Lecture seule : la retenue
/// sur la fiche de paie reste une saisie manuelle.
/// </summary>
public sealed class CashAdvanceService(ApplicationDbContext db, CashAccess access) : ICashAdvanceService
{
    public async Task<CashAdvancesResponse> ForCashAsync(CashAdvancesQuery query, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(Permissions.CashBoxesView, cancellationToken);
        var (first, last) = Month(query.Month);

        // ViewAll : toutes les caisses visibles ; un titulaire : les siennes ; tout autre role : 403.
        var viewAll = await access.HasAsync(Permissions.CashBoxesViewAll, cancellationToken);
        if (!viewAll)
        {
            await access.RequireAsync(Permissions.CashBoxesUse, cancellationToken);
        }

        var userId = access.UserId;
        var boxes = (await access.VisibleBoxesAsync(cancellationToken)).Where(box => viewAll || box.HolderUserId == userId);
        var expenses = db.CashExpenses.AsNoTracking().Where(expense => boxes.Any(box => box.Id == expense.CashBoxId));
        return await BuildAsync(expenses, query, first, last, cancellationToken);
    }

    public async Task<CashAdvancesResponse> ForPayrollAsync(CashAdvancesQuery query, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(Permissions.PayrollView, cancellationToken);
        var (first, last) = Month(query.Month);
        return await BuildAsync(db.CashExpenses.AsNoTracking(), query, first, last, cancellationToken);
    }

    private async Task<CashAdvancesResponse> BuildAsync(
        IQueryable<CashExpense> scope, CashAdvancesQuery query, DateOnly first, DateOnly last, CancellationToken cancellationToken)
    {
        var expenses = scope.Where(expense => expense.TierId != null && expense.Date >= first && expense.Date <= last
            && expense.Status != CashExpenseStatus.Cancelled);

        if (query.SiteId is { } siteId)
        {
            expenses = expenses.Where(expense => expense.SiteId == siteId);
        }

        if (query.TierId is { } tierId)
        {
            expenses = expenses.Where(expense => expense.TierId == tierId);
        }

        if (query.HolderUserId is { } holderId)
        {
            expenses = expenses.Where(expense => db.CashBoxes.Any(box => box.Id == expense.CashBoxId && box.HolderUserId == holderId));
        }

        var rows = await expenses
            .GroupBy(expense => new { expense.TierId, expense.SiteId, Rejected = expense.Status == CashExpenseStatus.Rejected })
            .Select(group => new { TierId = group.Key.TierId!.Value, group.Key.SiteId, group.Key.Rejected, Amount = group.Sum(expense => expense.Amount) })
            .ToListAsync(cancellationToken);

        var tierIds = rows.Select(row => row.TierId).Distinct().ToList();
        var names = await db.Tiers.IgnoreQueryFilters([QueryFilterNames.SoftDelete]).AsNoTracking()
            .Where(tier => tierIds.Contains(tier.Id))
            .ToDictionaryAsync(tier => tier.Id, tier => tier.FullName, cancellationToken);
        var siteIds = rows.Select(row => row.SiteId).Distinct().ToList();
        var codes = await db.Sites.IgnoreQueryFilters([QueryFilterNames.SoftDelete]).AsNoTracking()
            .Where(site => siteIds.Contains(site.Id))
            .ToDictionaryAsync(site => site.Id, site => site.Code, cancellationToken);

        var search = string.IsNullOrWhiteSpace(query.Q) ? null : query.Q.Trim();
        var people = rows.GroupBy(row => row.TierId)
            .Select(person =>
            {
                var sites = person.GroupBy(row => row.SiteId)
                    .Select(site => new CashAdvanceSite(
                        site.Key,
                        codes.GetValueOrDefault(site.Key) ?? string.Empty,
                        site.Where(row => !row.Rejected).Sum(row => row.Amount),
                        site.Where(row => row.Rejected).Sum(row => row.Amount)))
                    .OrderBy(site => site.SiteCode, StringComparer.Ordinal)
                    .ToList();
                return new CashAdvancePerson(
                    person.Key, names.GetValueOrDefault(person.Key) ?? string.Empty, sites.Sum(site => site.Total), sites.Sum(site => site.RejectedTotal), sites);
            })
            .Where(person => search is null || person.FullName.Contains(search, StringComparison.CurrentCultureIgnoreCase))
            .OrderBy(person => person.FullName, StringComparer.CurrentCultureIgnoreCase)
            .ToList();

        return new CashAdvancesResponse(
            first.ToString("yyyy-MM", CultureInfo.InvariantCulture), people.Sum(person => person.Total), people.Sum(person => person.RejectedTotal), people);
    }

    /// <summary>Mois <c>AAAA-MM</c> obligatoire : premier et dernier jour.</summary>
    private static (DateOnly First, DateOnly Last) Month(string? month)
    {
        if (!DateOnly.TryParseExact($"{month}-01", "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out var first))
        {
            throw new Core.Exceptions.ValidationException("month", "Le mois est obligatoire (AAAA-MM).");
        }

        return (first, first.AddMonths(1).AddDays(-1));
    }
}

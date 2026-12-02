using Chantier.Core.Cash;
using Chantier.Core.Entities.Cash;
using Chantier.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace Chantier.Infrastructure.Services.Cash;

/// <summary>
/// <b>Seul ecrivain</b> des totaux d'une caisse et de la marque « Depassement » (A-3, A-4). Tout part des lignes, relues <b>dans la transaction</b> de
/// l'action, apres son premier <c>SaveChanges</c> et sous le verrou de la caisse : le recalcul est complet et idempotent, une erreur ne se propage pas.
/// La formule est pure (<see cref="CashTotals"/>) ; la base ne fait que sommer par statut. L'appelant enregistre ensuite (second <c>SaveChanges</c>).
/// </summary>
public sealed class CashBoxRecalculator(ApplicationDbContext db)
{
    /// <param name="box">Caisse suivie, chargee et verrouillee par l'appelant.</param>
    /// <param name="cancellationToken">Annulation.</param>
    /// <param name="created">
    /// Depense qui vient d'etre creee ou corrigee : elle porte « Depassement » si le solde est negatif juste apres. Les autres operations ne changent
    /// jamais cette marque.
    /// </param>
    public async Task RecomputeAsync(CashBox box, CancellationToken cancellationToken, CashExpense? created = null)
    {
        if (db.Database.CurrentTransaction is null)
        {
            throw new InvalidOperationException("Le recalcul d'une caisse exige la transaction de l'écriture.");
        }

        var transfers = await db.CashTransfers
            .Where(transfer => transfer.CashBoxId == box.Id)
            .GroupBy(transfer => new { transfer.Kind, transfer.Status })
            .Select(group => new { group.Key.Kind, group.Key.Status, Amount = group.Sum(transfer => transfer.Amount) })
            .ToListAsync(cancellationToken);

        var expenses = await db.CashExpenses
            .Where(expense => expense.CashBoxId == box.Id)
            .GroupBy(expense => new { expense.Status, expense.IsOverdraft })
            .Select(group => new { group.Key.Status, group.Key.IsOverdraft, Amount = group.Sum(expense => expense.Amount), Count = group.Count() })
            .ToListAsync(cancellationToken);

        CashTotals Compute() => CashTotals.Compute(
            transfers.Select(sum => new CashTransferSum(sum.Kind, sum.Status, sum.Amount)),
            expenses.Select(sum => new CashExpenseSum(sum.Status, sum.Amount, sum.Count, sum.IsOverdraft ? sum.Count : 0)));

        var totals = Compute();
        if (created is not null)
        {
            // La marque change la ligne : les totaux (nombre de depassements) se recalculent avec sa nouvelle valeur.
            var overdraft = totals.Balance < 0m;
            if (overdraft != created.IsOverdraft)
            {
                var counted = CashTotals.IsCounted(created.Status) ? 1 : 0;
                created.SetOverdraft(overdraft);
                totals = totals with { OverdraftCount = totals.OverdraftCount + (overdraft ? counted : -counted) };
            }
        }

        box.ApplyTotals(totals);
    }
}

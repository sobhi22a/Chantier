using Chantier.Core.Entities.Cash;

namespace Chantier.Core.Cash;

public enum CashLedgerKind
{
    Funding,
    Return,
    Expense,
}

/// <summary>Ligne a classer dans le journal : sa date d'operation, son ordre d'arrivee au serveur et son effet signe sur le solde.</summary>
public interface ICashLedgerEntry
{
    DateOnly Date { get; }

    /// <summary>Arrivee au serveur ; <see cref="Id"/> departage deux lignes arrivees au meme instant (identifiant croissant).</summary>
    DateTimeOffset CreatedAt { get; }

    Guid Id { get; }

    decimal Effect { get; }
}

/// <summary>Journal d'une caisse (A-7) : date d'operation puis ordre d'arrivee ; solde apres chaque ligne calcule sur le journal complet.</summary>
public static class CashLedger
{
    /// <summary>Effet d'un transfert sur le solde : seul un transfert confirme compte.</summary>
    public static decimal Effect(CashTransferKind kind, CashTransferStatus status, decimal amount)
        => status != CashTransferStatus.Confirmed ? 0m : kind == CashTransferKind.Funding ? amount : -amount;

    /// <summary>Effet d'une depense sur le solde : une depense rejetee ou annulee ne compte pas.</summary>
    public static decimal Effect(CashExpenseStatus status, decimal amount)
        => CashTotals.IsCounted(status) ? -amount : 0m;

    /// <summary>
    /// Lignes de la plus ancienne a la plus recente, chacune avec le solde apres elle (une ligne sans effet garde le solde precedent).
    /// Le dernier solde est egal au solde de la caisse.
    /// </summary>
    public static IReadOnlyList<(T Entry, decimal BalanceAfter)> Build<T>(IEnumerable<T> entries)
        where T : ICashLedgerEntry
    {
        var balance = 0m;
        return entries
            .OrderBy(entry => entry.Date)
            .ThenBy(entry => entry.CreatedAt)
            .ThenBy(entry => entry.Id)
            .Select(entry =>
            {
                balance += entry.Effect;
                return (entry, balance);
            })
            .ToList();
    }
}

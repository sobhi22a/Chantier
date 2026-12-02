using Chantier.Core.Entities.Cash;

namespace Chantier.Core.Cash;

/// <summary>Somme de transferts de meme sens et de meme statut (une ligne seule : sa propre somme).</summary>
public sealed record CashTransferSum(CashTransferKind Kind, CashTransferStatus Status, decimal Amount);

/// <summary>Somme de depenses de meme statut ; <paramref name="OverdraftCount"/> = combien portent la marque « Depassement ».</summary>
public sealed record CashExpenseSum(CashExpenseStatus Status, decimal Amount, int Count = 1, int OverdraftCount = 0);

/// <summary>
/// Totaux d'une caisse (A-2, calculs 1, 2 et 7 de la story), recalcules <b>en entier</b> depuis les lignes :
/// solde = alimentations confirmees - restitutions confirmees - depenses (Saisie, A completer, Approuvee) ;
/// disponible = solde - restitutions a confirmer. Que des sommes de montants a 2 decimales : aucun arrondi.
/// </summary>
public sealed record CashTotals(
    decimal ReceivedAmount,
    decimal ReturnedAmount,
    decimal SpentAmount,
    decimal PendingFundingAmount,
    decimal PendingReturnAmount,
    int ToControlCount,
    decimal ToControlAmount,
    decimal RejectedAmount,
    int OverdraftCount)
{
    public decimal Balance => ReceivedAmount - ReturnedAmount - SpentAmount;

    public decimal Available => Balance - PendingReturnAmount;

    /// <summary>Une depense comptee diminue le solde ; rejetee ou annulee, elle ne compte plus.</summary>
    public static bool IsCounted(CashExpenseStatus status)
        => status is CashExpenseStatus.Submitted or CashExpenseStatus.NeedsInfo or CashExpenseStatus.Approved;

    /// <summary>« A controler » en total (H-ARCH-CAI-03) : saisie ou a completer, pour que depense = approuve + a controler.</summary>
    public static bool IsToControl(CashExpenseStatus status)
        => status is CashExpenseStatus.Submitted or CashExpenseStatus.NeedsInfo;

    public static CashTotals Compute(IEnumerable<CashTransferSum> transfers, IEnumerable<CashExpenseSum> expenses)
    {
        var transferList = transfers.ToList();
        var expenseList = expenses.ToList();

        decimal Transfers(CashTransferKind kind, CashTransferStatus status)
            => transferList.Where(sum => sum.Kind == kind && sum.Status == status).Sum(sum => sum.Amount);

        var counted = expenseList.Where(sum => IsCounted(sum.Status)).ToList();
        var toControl = expenseList.Where(sum => IsToControl(sum.Status)).ToList();

        return new CashTotals(
            ReceivedAmount: Transfers(CashTransferKind.Funding, CashTransferStatus.Confirmed),
            ReturnedAmount: Transfers(CashTransferKind.Return, CashTransferStatus.Confirmed),
            SpentAmount: counted.Sum(sum => sum.Amount),
            PendingFundingAmount: Transfers(CashTransferKind.Funding, CashTransferStatus.AwaitingConfirmation),
            PendingReturnAmount: Transfers(CashTransferKind.Return, CashTransferStatus.AwaitingConfirmation),
            ToControlCount: toControl.Sum(sum => sum.Count),
            ToControlAmount: toControl.Sum(sum => sum.Amount),
            RejectedAmount: expenseList.Where(sum => sum.Status == CashExpenseStatus.Rejected).Sum(sum => sum.Amount),
            OverdraftCount: counted.Sum(sum => sum.OverdraftCount));
    }
}

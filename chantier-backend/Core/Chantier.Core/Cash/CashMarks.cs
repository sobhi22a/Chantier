using Chantier.Core.Entities.Cash;

namespace Chantier.Core.Cash;

/// <summary>Marques d'une caisse, calculees a la lecture.</summary>
public enum CashBoxMark
{
    /// <summary>Caisse ouverte avec un seuil, solde strictement sous le seuil.</summary>
    LowBalance,
    Negative,

    /// <summary>Une depense comptee porte la marque « Depassement ».</summary>
    Overdraft,

    /// <summary>Alimentation ou restitution a confirmer.</summary>
    PendingConfirmation,
    HolderDisabled,
}

public enum CashTransferMark
{
    PossibleDuplicate,
}

public enum CashExpenseMark
{
    Overdraft,
    LargeAmount,
    NoProof,
    PhotoPending,
    PossibleDuplicate,
    Old,
}

/// <summary>Ce qui decide les marques d'une depense.</summary>
public sealed record CashExpenseMarkInput(
    CashExpenseStatus Status,
    decimal Amount,
    DateOnly Date,
    bool IsOverdraft,
    string? NoProofReasonCode,
    int PhotoCount,
    int PendingPhotoCount,
    DateOnly BoxOpenedOn,
    DateOnly EntryDay);

/// <summary>Calcul pur des marques. Une depense annulee n'en porte aucune (elle est hors de tous les totaux).</summary>
public static class CashMarks
{
    public static IReadOnlyList<CashBoxMark> ForBox(
        CashBoxStatus status,
        decimal balance,
        decimal? lowBalanceThreshold,
        int overdraftCount,
        decimal pendingFundingAmount,
        decimal pendingReturnAmount,
        bool holderActive)
    {
        var marks = new List<CashBoxMark>();
        if (status == CashBoxStatus.Open && lowBalanceThreshold is { } threshold && balance < threshold)
        {
            marks.Add(CashBoxMark.LowBalance);
        }

        if (balance < 0m)
        {
            marks.Add(CashBoxMark.Negative);
        }

        if (overdraftCount > 0)
        {
            marks.Add(CashBoxMark.Overdraft);
        }

        if (pendingFundingAmount > 0m || pendingReturnAmount > 0m)
        {
            marks.Add(CashBoxMark.PendingConfirmation);
        }

        if (status == CashBoxStatus.Open && !holderActive)
        {
            marks.Add(CashBoxMark.HolderDisabled);
        }

        return marks;
    }

    public static IReadOnlyList<CashExpenseMark> ForExpense(CashExpenseMarkInput expense, CashOptions options, bool possibleDuplicate)
    {
        var marks = new List<CashExpenseMark>();
        if (expense.Status == CashExpenseStatus.Cancelled)
        {
            return marks;
        }

        if (expense.IsOverdraft)
        {
            marks.Add(CashExpenseMark.Overdraft);
        }

        if (options.LargeAmountThreshold is { } threshold && expense.Amount >= threshold)
        {
            marks.Add(CashExpenseMark.LargeAmount);
        }

        if (expense.NoProofReasonCode is not null && expense.PhotoCount == 0)
        {
            marks.Add(CashExpenseMark.NoProof);
        }

        // Une photo annoncee n'est pas arrivee : metadonnees sans fichier, ou ni photo recue ni motif.
        if (expense.PendingPhotoCount > 0 || (expense.PhotoCount == 0 && expense.NoProofReasonCode is null))
        {
            marks.Add(CashExpenseMark.PhotoPending);
        }

        if (possibleDuplicate)
        {
            marks.Add(CashExpenseMark.PossibleDuplicate);
        }

        if (IsOld(expense, options.OldExpenseDays))
        {
            marks.Add(CashExpenseMark.Old);
        }

        return marks;
    }

    /// <summary>Anterieure de plus de <paramref name="days"/> jours au jour de la saisie, ou anterieure a l'ouverture de la caisse (H-CAI-08).</summary>
    public static bool IsOld(CashExpenseMarkInput expense, int days)
        => expense.EntryDay.DayNumber - expense.Date.DayNumber > days || expense.Date < expense.BoxOpenedOn;
}

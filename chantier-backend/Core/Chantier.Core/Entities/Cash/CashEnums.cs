namespace Chantier.Core.Entities.Cash;

public enum CashBoxStatus
{
    Open,
    Closed,
}

/// <summary>Sens d'un transfert : alimentation (direction vers chef) ou restitution (chef vers direction).</summary>
public enum CashTransferKind
{
    Funding,
    Return,
}

public enum CashTransferStatus
{
    AwaitingConfirmation,
    Confirmed,
    Disputed,
    Cancelled,
}

public enum PaymentMode
{
    Cash,
    Cheque,
    BankTransfer,
}

public enum CashExpenseStatus
{
    Submitted,
    NeedsInfo,
    Approved,
    Rejected,
    Cancelled,
}

/// <summary>Sujet d'une ligne d'historique.</summary>
public enum CashSubjectType
{
    Box,
    Transfer,
    Expense,
}

public enum CashEventType
{
    Created,
    ThresholdChanged,
    Confirmed,
    Disputed,
    Cancelled,
    Updated,
    PhotoAdded,
    PhotoRemoved,

    // Passe 1B : toujours a la suite (valeurs stockees).
    Approved,
    InfoRequested,
    Rejected,
    ReviewUndone,
    Resubmitted,
    Closed,
}

/// <summary>Origine d'une action : API REST (web) ou synchronisation du telephone.</summary>
public enum CashEventSource
{
    Api,
    Sync,
}

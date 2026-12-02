using Chantier.Core.Entities.Common;
using Chantier.Core.Exceptions;

namespace Chantier.Core.Entities.Cash;

/// <summary>Champs d'un transfert deja controles et nettoyes.</summary>
public sealed record ValidatedCashTransfer(decimal Amount, DateOnly Date, PaymentMode PaymentMode, string? Reference, string? Note);

/// <summary>
/// Remise d'argent entre la direction et le chef (<c>ALM</c> alimentation, <c>RET</c> restitution). Elle ne compte qu'une fois confirmee par
/// celui qui recoit (H-CAI-02). Transitions : A confirmer -&gt; Confirmee ou Contestee ; A confirmer ou Contestee -&gt; Annulee.
/// Atteindre un etat deja atteint est sans effet (double appui).
/// </summary>
public class CashTransfer : BasicEntity, ISiteScoped, IHasClientId
{
    // EF Core
    private CashTransfer()
    {
    }

    public Guid CashBoxId { get; private set; }

    public Guid SiteId { get; private set; }

    public CashTransferKind Kind { get; private set; }

    public string Number { get; private set; } = string.Empty;

    public decimal Amount { get; private set; }

    /// <summary>Date de remise saisie, complete, jamais future.</summary>
    public DateOnly Date { get; private set; }

    public PaymentMode PaymentMode { get; private set; }

    public string? Reference { get; private set; }

    public string? Note { get; private set; }

    public CashTransferStatus Status { get; private set; }

    /// <summary>Restitution « constatee par la direction » (passe 1B) ; toujours faux pour une alimentation.</summary>
    public bool ObservedByDirection { get; private set; }

    public string? DisputeReasonCode { get; private set; }

    public string? DisputeNote { get; private set; }

    /// <summary>Montant reellement recu, declare par une contestation « Montant different ».</summary>
    public decimal? ReceivedAmount { get; private set; }

    /// <summary>Confirmation ou contestation : quand et par qui.</summary>
    public DateTimeOffset? DecidedAt { get; private set; }

    public Guid? DecidedBy { get; private set; }

    public string? CancelReason { get; private set; }

    public DateTimeOffset? CancelledAt { get; private set; }

    public Guid? CancelledBy { get; private set; }

    public Guid? ClientId { get; private set; }

    public DateTimeOffset? ClientCreatedAt { get; private set; }

    public static CashTransfer Funding(CashBox box, string number, ValidatedCashTransfer fields, Guid clientId, DateTimeOffset? clientCreatedAt)
        => new()
        {
            // Identifiant croissant : departage deux lignes arrivees au meme instant dans le journal.
            Id = MonotonicGuid.Next(),
            CashBoxId = box.Id,
            SiteId = box.SiteId,
            Kind = CashTransferKind.Funding,
            Number = number,
            Amount = fields.Amount,
            Date = fields.Date,
            PaymentMode = fields.PaymentMode,
            Reference = fields.Reference,
            Note = fields.Note,
            Status = CashTransferStatus.AwaitingConfirmation,
            ClientId = clientId,
            ClientCreatedAt = clientCreatedAt,
        };

    /// <summary>Restitution du chef a la direction : a confirmer par la direction.</summary>
    public static CashTransfer Return(CashBox box, string number, ValidatedCashTransfer fields, Guid clientId, DateTimeOffset? clientCreatedAt)
    {
        var transfer = Funding(box, number, fields, clientId, clientCreatedAt);
        transfer.Kind = CashTransferKind.Return;
        return transfer;
    }

    /// <summary>Restitution « constatee par la direction » (chef absent) : creee confirmee, sans accord du chef.</summary>
    public static CashTransfer ObservedReturn(
        CashBox box, string number, ValidatedCashTransfer fields, Guid clientId, DateTimeOffset? clientCreatedAt, Guid by, DateTimeOffset at)
    {
        var transfer = Return(box, number, fields, clientId, clientCreatedAt);
        transfer.Status = CashTransferStatus.Confirmed;
        transfer.ObservedByDirection = true;
        transfer.DecidedBy = by;
        transfer.DecidedAt = at;
        return transfer;
    }

    /// <summary>Renvoie <c>false</c> si le transfert etait deja confirme.</summary>
    public bool Confirm(Guid by, DateTimeOffset at)
    {
        if (Status == CashTransferStatus.Confirmed)
        {
            return false;
        }

        Require(Status == CashTransferStatus.AwaitingConfirmation);
        Status = CashTransferStatus.Confirmed;
        DecidedBy = by;
        DecidedAt = at;
        return true;
    }

    /// <summary>Renvoie <c>false</c> si le transfert etait deja conteste.</summary>
    public bool Dispute(string reasonCode, string? note, decimal? receivedAmount, Guid by, DateTimeOffset at)
    {
        if (Status == CashTransferStatus.Disputed)
        {
            return false;
        }

        Require(Status == CashTransferStatus.AwaitingConfirmation);
        Status = CashTransferStatus.Disputed;
        DisputeReasonCode = reasonCode;
        DisputeNote = note;
        ReceivedAmount = receivedAmount;
        DecidedBy = by;
        DecidedAt = at;
        return true;
    }

    /// <summary>Renvoie <c>false</c> si le transfert etait deja annule. Un transfert confirme est definitif (CA-CAI-002.4).</summary>
    public bool Cancel(string reason, Guid by, DateTimeOffset at)
    {
        if (Status == CashTransferStatus.Cancelled)
        {
            return false;
        }

        Require(Status is CashTransferStatus.AwaitingConfirmation or CashTransferStatus.Disputed);
        Status = CashTransferStatus.Cancelled;
        CancelReason = reason;
        CancelledBy = by;
        CancelledAt = at;
        return true;
    }

    private static void Require(bool allowed)
    {
        if (!allowed)
        {
            throw new DomainRuleException(ErrorCodes.TransitionInterdite, "Ce changement de statut n'est pas autorisé.");
        }
    }
}

using Chantier.Core.Cash;
using Chantier.Core.Entities.Common;
using Chantier.Core.Exceptions;

namespace Chantier.Core.Entities.Cash;

/// <summary>
/// Caisse d'un chef pour un chantier (ADR 0023) : le chantier et le titulaire ne changent jamais, une seule caisse ouverte par couple.
/// Les totaux sont <b>stockes</b> et ecrits uniquement par le recalcul complet depuis les lignes (<see cref="ApplyTotals"/>), sous le verrou
/// de la caisse et dans la transaction de l'action.
/// </summary>
public class CashBox : BasicEntity, ISiteScoped, IHasClientId
{
    public const int NumberMaxLength = 20;

    // EF Core
    private CashBox()
    {
    }

    public Guid SiteId { get; private set; }

    public Guid HolderUserId { get; private set; }

    /// <summary>Numero <c>CAI-nnn</c> du chantier, donne par le serveur.</summary>
    public string Number { get; private set; } = string.Empty;

    public CashBoxStatus Status { get; private set; }

    public DateOnly OpenedOn { get; private set; }

    public DateTimeOffset? ClosedAt { get; private set; }

    public Guid? ClosedBy { get; private set; }

    /// <summary>Seuil « solde bas » regle caisse par caisse ; vide : aucune marque (H-CAI-16).</summary>
    public decimal? LowBalanceThreshold { get; private set; }

    public decimal Balance { get; private set; }

    public decimal PendingFundingAmount { get; private set; }

    public decimal PendingReturnAmount { get; private set; }

    public decimal ReceivedAmount { get; private set; }

    public decimal ReturnedAmount { get; private set; }

    public decimal SpentAmount { get; private set; }

    public int ToControlCount { get; private set; }

    public decimal ToControlAmount { get; private set; }

    public decimal RejectedAmount { get; private set; }

    public int OverdraftCount { get; private set; }

    /// <summary>Derniere operation du titulaire arrivee sur le serveur : permet de reperer un chef silencieux (CA-CAI-008.4).</summary>
    public DateTimeOffset? LastHolderOperationAt { get; private set; }

    public Guid? ClientId { get; private set; }

    public DateTimeOffset? ClientCreatedAt { get; private set; }

    /// <summary>Solde moins les restitutions a confirmer (A-2).</summary>
    public decimal Available => Balance - PendingReturnAmount;

    public bool IsOpen => Status == CashBoxStatus.Open;

    public static CashBox Open(
        Guid siteId, Guid holderUserId, string number, DateOnly openedOn, decimal? lowBalanceThreshold, Guid clientId, DateTimeOffset? clientCreatedAt)
        => new()
        {
            SiteId = siteId,
            HolderUserId = holderUserId,
            Number = number,
            Status = CashBoxStatus.Open,
            OpenedOn = openedOn,
            LowBalanceThreshold = lowBalanceThreshold,
            ClientId = clientId,
            ClientCreatedAt = clientCreatedAt,
        };

    /// <summary>Une caisse cloturee est en lecture seule (<c>CAISSE_CLOTUREE</c>).</summary>
    public void EnsureOpen()
    {
        if (!IsOpen)
        {
            throw new DomainRuleException(ErrorCodes.CaisseCloturee, "Cette caisse est clôturée.");
        }
    }

    /// <summary>Cloture (lecture seule ensuite). Renvoie <c>false</c> si deja cloturee (double appui). Les conditions sont verifiees par le service.</summary>
    public bool Close(Guid by, DateTimeOffset at)
    {
        if (!IsOpen)
        {
            return false;
        }

        Status = CashBoxStatus.Closed;
        ClosedBy = by;
        ClosedAt = at;
        return true;
    }

    /// <summary>Renvoie <c>false</c> si le seuil est deja celui-la.</summary>
    public bool SetThreshold(decimal? threshold)
    {
        if (LowBalanceThreshold == threshold)
        {
            return false;
        }

        LowBalanceThreshold = threshold;
        return true;
    }

    public void ApplyTotals(CashTotals totals)
    {
        Balance = totals.Balance;
        PendingFundingAmount = totals.PendingFundingAmount;
        PendingReturnAmount = totals.PendingReturnAmount;
        ReceivedAmount = totals.ReceivedAmount;
        ReturnedAmount = totals.ReturnedAmount;
        SpentAmount = totals.SpentAmount;
        ToControlCount = totals.ToControlCount;
        ToControlAmount = totals.ToControlAmount;
        RejectedAmount = totals.RejectedAmount;
        OverdraftCount = totals.OverdraftCount;
    }

    public void RecordHolderOperation(DateTimeOffset at) => LastHolderOperationAt = at;
}

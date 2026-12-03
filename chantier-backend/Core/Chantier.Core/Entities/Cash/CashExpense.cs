using System.Globalization;
using Chantier.Core.Cash;
using Chantier.Core.DTOs.Cash;
using Chantier.Core.Entities.Common;
using Chantier.Core.Exceptions;
using Chantier.Core.Materials;

namespace Chantier.Core.Entities.Cash;

/// <summary>Champs d'une depense deja controles et nettoyes (la personne payee et son nom sont resolus par le serveur).</summary>
public sealed record ValidatedCashExpense(
    decimal Amount,
    DateOnly Date,
    Guid CategoryId,
    Guid? TierId,
    string? BeneficiaryName,
    string? Note,
    string? NoProofReasonCode);

/// <summary>
/// Depense d'une caisse (<c>DEC</c>). Corrigeable et annulable tant qu'elle est Saisie ou A completer ; sa caisse ne change jamais.
/// Aucune suppression : une annulation la sort de tous les totaux, son numero n'est pas reutilise.
/// </summary>
public class CashExpense : BasicEntity, ISiteScoped, IHasClientId
{
    // EF Core
    private CashExpense()
    {
    }

    public Guid CashBoxId { get; private set; }

    public Guid SiteId { get; private set; }

    public string Number { get; private set; } = string.Empty;

    public decimal Amount { get; private set; }

    public DateOnly Date { get; private set; }

    public Guid CategoryId { get; private set; }

    /// <summary>Personne payee (categories « avec personne »).</summary>
    public Guid? TierId { get; private set; }

    /// <summary>Nom de la personne payee (rempli par le serveur) ou beneficiaire saisi librement.</summary>
    public string? BeneficiaryName { get; private set; }

    public string? Note { get; private set; }

    public string? NoProofReasonCode { get; private set; }

    public CashExpenseStatus Status { get; private set; }

    /// <summary>Solde negatif juste apres la creation ou la correction de cette depense ; les autres operations ne le changent pas (A-4).</summary>
    public bool IsOverdraft { get; private set; }

    /// <summary>Photos dont le fichier est recu.</summary>
    public int PhotoCount { get; private set; }

    /// <summary>Photos annoncees dont le fichier n'est pas encore arrive.</summary>
    public int PendingPhotoCount { get; private set; }

    public string? ReviewReasonCode { get; private set; }

    public string? ReviewNote { get; private set; }

    public DateTimeOffset? ReviewedAt { get; private set; }

    public Guid? ReviewedBy { get; private set; }

    public string? HolderReply { get; private set; }

    public string? CancelReasonCode { get; private set; }

    public string? CancelNote { get; private set; }

    public DateTimeOffset? CancelledAt { get; private set; }

    public Guid? CancelledBy { get; private set; }

    /// <summary>Changement de caisse (passe 1B) : depense recreee a partir de celle-ci.</summary>
    public Guid? MovedToExpenseId { get; private set; }

    public Guid? MovedFromExpenseId { get; private set; }

    public Guid? ClientId { get; private set; }

    public DateTimeOffset? ClientCreatedAt { get; private set; }

    public bool IsEditable => Status is CashExpenseStatus.Submitted or CashExpenseStatus.NeedsInfo;

    public static CashExpense Create(CashBox box, string number, ValidatedCashExpense fields, Guid clientId, DateTimeOffset? clientCreatedAt)
    {
        var expense = new CashExpense
        {
            Id = MonotonicGuid.Next(),
            CashBoxId = box.Id,
            SiteId = box.SiteId,
            Number = number,
            Status = CashExpenseStatus.Submitted,
            ClientId = clientId,
            ClientCreatedAt = clientCreatedAt,
        };
        expense.Apply(fields);
        return expense;
    }

    /// <summary>Depense recreee sur une autre caisse (changement de caisse) : meme contenu, nouveau numero, <c>MovedFromExpenseId</c> renseigne.</summary>
    public static CashExpense CreateMoved(CashBox box, string number, ValidatedCashExpense fields, Guid clientId, Guid fromExpenseId)
    {
        var expense = Create(box, number, fields, clientId, clientCreatedAt: null);
        expense.MovedFromExpenseId = fromExpenseId;
        return expense;
    }

    /// <summary>Marque l'originale, deja annulee, comme deplacee vers la nouvelle depense.</summary>
    public void MarkMovedTo(Guid expenseId) => MovedToExpenseId = expenseId;

    /// <summary>Approuvee, rejetee ou annulee : plus de correction ni d'annulation (<c>TRANSITION_INTERDITE</c>).</summary>
    public void EnsureEditable()
    {
        if (!IsEditable)
        {
            throw Forbidden("Une dépense contrôlée ou annulée ne se modifie plus.");
        }
    }

    /// <summary>Une photo s'ajoute a une depense Saisie, A completer ou Approuvee (CA-CAI-004.4).</summary>
    public void EnsureAcceptsPhoto()
    {
        if (!IsEditable && Status != CashExpenseStatus.Approved)
        {
            throw Forbidden("Cette dépense ne reçoit plus de photo.");
        }
    }

    /// <summary>Remplace tous les champs ; renvoie les anciennes et nouvelles valeurs des champs reellement changes (historique).</summary>
    public IReadOnlyList<FieldChange> Correct(ValidatedCashExpense fields)
    {
        EnsureEditable();
        var changes = new List<FieldChange>();
        Compare(changes, "amount", Text(Amount), Text(fields.Amount));
        Compare(changes, "date", Text(Date), Text(fields.Date));
        Compare(changes, "categoryId", CategoryId.ToString(), fields.CategoryId.ToString());
        Compare(changes, "tierId", TierId?.ToString(), fields.TierId?.ToString());
        Compare(changes, "beneficiaryName", BeneficiaryName, fields.BeneficiaryName);
        Compare(changes, "note", Note, fields.Note);
        Compare(changes, "noProofReasonCode", NoProofReasonCode, fields.NoProofReasonCode);
        if (changes.Count > 0)
        {
            Apply(fields);
        }

        return changes;
    }

    /// <summary>Renvoie <c>false</c> si la depense etait deja annulee.</summary>
    public bool Cancel(string reasonCode, string? note, Guid by, DateTimeOffset at)
    {
        if (Status == CashExpenseStatus.Cancelled)
        {
            return false;
        }

        EnsureEditable();
        Status = CashExpenseStatus.Cancelled;
        CancelReasonCode = reasonCode;
        CancelNote = note;
        CancelledBy = by;
        CancelledAt = at;
        return true;
    }

    /// <summary>Controle de la direction : Saisie ou A completer -&gt; Approuvee. Renvoie <c>false</c> si deja approuvee (double appui).</summary>
    public bool Approve(Guid by, DateTimeOffset at)
    {
        if (Status == CashExpenseStatus.Approved)
        {
            return false;
        }

        RequireStatus(IsEditable);
        Status = CashExpenseStatus.Approved;
        SetReview(null, null, by, at);
        return true;
    }

    /// <summary>« Demander un complement » : Saisie -&gt; A completer, avec une remarque pour le chef. Renvoie <c>false</c> si deja a completer.</summary>
    public bool RequestInfo(string note, Guid by, DateTimeOffset at)
    {
        if (Status == CashExpenseStatus.NeedsInfo)
        {
            return false;
        }

        RequireStatus(Status == CashExpenseStatus.Submitted);
        Status = CashExpenseStatus.NeedsInfo;
        SetReview(null, note, by, at);
        return true;
    }

    /// <summary>Rejet avec motif : Saisie ou A completer -&gt; Rejetee. Le montant revient au solde (le chef en reste redevable). Renvoie <c>false</c> si deja rejetee.</summary>
    public bool Reject(string reasonCode, string? note, Guid by, DateTimeOffset at)
    {
        if (Status == CashExpenseStatus.Rejected)
        {
            return false;
        }

        RequireStatus(IsEditable);
        Status = CashExpenseStatus.Rejected;
        SetReview(reasonCode, note, by, at);
        return true;
    }

    /// <summary>Annuler un controle : Approuvee ou Rejetee -&gt; Saisie, le controle precedent est efface (il reste dans l'historique). Renvoie <c>false</c> si deja a controler.</summary>
    public bool UndoReview()
    {
        if (Status == CashExpenseStatus.Submitted)
        {
            return false;
        }

        RequireStatus(Status is CashExpenseStatus.Approved or CashExpenseStatus.Rejected);
        Status = CashExpenseStatus.Submitted;
        ReviewReasonCode = null;
        ReviewNote = null;
        ReviewedAt = null;
        ReviewedBy = null;
        return true;
    }

    /// <summary>« Renvoyer » (chef) : A completer -&gt; Saisie, avec sa reponse. Renvoie <c>false</c> si la depense n'est pas a completer (double appui).</summary>
    public bool Resubmit(string? reply)
    {
        if (Status == CashExpenseStatus.Submitted)
        {
            return false;
        }

        RequireStatus(Status == CashExpenseStatus.NeedsInfo);
        Status = CashExpenseStatus.Submitted;
        HolderReply = reply;
        ReviewReasonCode = null;
        ReviewNote = null;
        ReviewedAt = null;
        ReviewedBy = null;
        return true;
    }

    private void SetReview(string? reasonCode, string? note, Guid by, DateTimeOffset at)
    {
        ReviewReasonCode = reasonCode;
        ReviewNote = note;
        ReviewedBy = by;
        ReviewedAt = at;
    }

    private static void RequireStatus(bool allowed)
    {
        if (!allowed)
        {
            throw Forbidden("Ce changement de statut n'est pas autorisé.");
        }
    }

    /// <summary>Reserve au recalcul de la caisse, juste apres la creation ou la correction.</summary>
    public void SetOverdraft(bool value) => IsOverdraft = value;

    public void SetPhotoCounts(int received, int pending)
    {
        PhotoCount = received;
        PendingPhotoCount = pending;
    }

    public CashExpenseFingerprint Fingerprint() => new(Amount, Date, CategoryId, TierId, BeneficiaryName);

    /// <summary>Champs actuels, forme brute (relecture par le serveur) : sert de base a une correction partielle hors ligne (ADR 0011).</summary>
    public CashExpenseFields CurrentFields() => new(Amount, Date, CategoryId, TierId, BeneficiaryName, Note, NoProofReasonCode, PhotoCount + PendingPhotoCount > 0);

    private void Apply(ValidatedCashExpense fields)
    {
        Amount = fields.Amount;
        Date = fields.Date;
        CategoryId = fields.CategoryId;
        TierId = fields.TierId;
        BeneficiaryName = fields.BeneficiaryName;
        Note = fields.Note;
        NoProofReasonCode = fields.NoProofReasonCode;
    }

    private static void Compare(List<FieldChange> changes, string field, string? old, string? updated)
    {
        if (!string.Equals(old, updated, StringComparison.Ordinal))
        {
            changes.Add(new FieldChange(field, old, updated));
        }
    }

    private static string Text(decimal amount) => amount.ToString("0.00", CultureInfo.InvariantCulture);

    private static string Text(DateOnly date) => date.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture);

    private static DomainRuleException Forbidden(string message) => new(ErrorCodes.TransitionInterdite, message);
}

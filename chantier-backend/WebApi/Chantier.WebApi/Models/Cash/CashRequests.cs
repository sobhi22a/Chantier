using System.ComponentModel.DataAnnotations;
using Chantier.Core.DTOs.Cash;
using Chantier.Core.Entities.Cash;

namespace Chantier.WebApi.Models.Cash;

// Aucun champ protege (numero, statut, solde, auteur) : ils sont poses par le serveur. Les montants sont en dinars, 2 decimales au plus ; une
// troisieme decimale est refusee (400), jamais arrondie.

/// <summary>Saisie commune d'une remise d'argent.</summary>
public abstract class CashRemittanceBody
{
    /// <summary>Identifiant généré par le client : un renvoi donne 200 et la même ressource, sans nouveau numéro.</summary>
    /// <example>7c1e6a52-0d3b-4c59-9a43-6f1f2b9d8e10</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public Guid? ClientId { get; set; }

    /// <summary>« Saisi le » de l'appareil : information seulement.</summary>
    public DateTimeOffset? ClientCreatedAt { get; set; }

    /// <summary>Montant en dinars, supérieur à 0, 2 décimales au plus.</summary>
    /// <example>50000.00</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public decimal? Amount { get; set; }

    /// <summary><c>Cash</c> (espèces), <c>Cheque</c> ou <c>BankTransfer</c> (virement ou CCP).</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public PaymentMode? PaymentMode { get; set; }

    /// <summary>Référence (n° de chèque...), 50 caractères au plus.</summary>
    [StringLength(50, ErrorMessage = "Trop long (50 caractères au maximum).")]
    public string? Reference { get; set; }

    [StringLength(200, ErrorMessage = "Trop long (200 caractères au maximum).")]
    public string? Note { get; set; }
}

/// <summary>Ouverture d'une caisse avec sa première alimentation, à confirmer par le chef.</summary>
public sealed class OpenCashBoxRequest : CashRemittanceBody
{
    /// <summary>Chef de chantier actif, affecté au chantier.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public Guid? HolderUserId { get; set; }

    /// <summary>Chantier non archivé, sans caisse ouverte pour ce chef. Il ne change jamais.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public Guid? SiteId { get; set; }

    /// <summary>Date de remise complète, jamais future (heure d'Algérie) ; absente : aujourd'hui.</summary>
    /// <example>2026-11-23</example>
    public DateOnly? Date { get; set; }

    /// <summary>Seuil « solde bas », facultatif (0 ou plus).</summary>
    public decimal? LowBalanceThreshold { get; set; }

    public OpenCashBoxDto ToDto() => new(
        ClientId, ClientCreatedAt, HolderUserId, SiteId, new CashTransferFields(Amount, Date, PaymentMode, Reference, Note), LowBalanceThreshold);
}

/// <summary>Alimentation d'une caisse : le solde ne change qu'après la confirmation du chef.</summary>
public sealed class CreateCashFundingRequest : CashRemittanceBody
{
    /// <summary>Obligatoire : date de remise complète, jamais future (heure d'Algérie) ; 400 <c>DATE_INVALIDE</c> sinon.</summary>
    /// <example>2026-11-29</example>
    public DateOnly? Date { get; set; }

    public CreateCashFundingDto ToDto() => new(ClientId, ClientCreatedAt, new CashTransferFields(Amount, Date, PaymentMode, Reference, Note));
}

/// <summary>Restitution du chef à la direction : le solde ne baisse qu'à la confirmation de la direction.</summary>
public sealed class CreateCashReturnRequest : CashRemittanceBody
{
    /// <summary>Obligatoire : date de remise complète, jamais future (heure d'Algérie) ; 400 <c>DATE_INVALIDE</c> sinon.</summary>
    /// <example>2026-12-01</example>
    public DateOnly? Date { get; set; }

    public CreateCashReturnDto ToDto() => new(ClientId, ClientCreatedAt, new CashTransferFields(Amount, Date, PaymentMode, Reference, Note));
}

/// <summary>Restitution constatée par la direction (chef absent) : créée confirmée, avec une remarque obligatoire.</summary>
public sealed class ObservedCashReturnRequest : CashRemittanceBody
{
    /// <summary>Obligatoire : date de remise complète, jamais future (heure d'Algérie).</summary>
    /// <example>2026-12-01</example>
    public DateOnly? Date { get; set; }

    /// <summary>Pourquoi la direction constate cette restitution (le champ <c>note</c> n'est pas utilisé).</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(200, ErrorMessage = "Trop long (200 caractères au maximum).")]
    public string? ReasonNote { get; set; }

    public CreateCashReturnDto ToDto() => new(ClientId, ClientCreatedAt, new CashTransferFields(Amount, Date, PaymentMode, Reference, ReasonNote));
}

/// <summary>Contestation ou annulation d'une restitution : une remarque obligatoire.</summary>
public sealed class CashReturnReasonBody
{
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(200, ErrorMessage = "Trop long (200 caractères au maximum).")]
    public string? ReasonNote { get; set; }
}

/// <summary>Seuil « solde bas » d'une caisse.</summary>
public sealed class UpdateCashThresholdRequest
{
    /// <summary>Version de la caisse lue.</summary>
    /// <example>52010</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(30, ErrorMessage = "La version est invalide.")]
    public string? Version { get; set; }

    /// <summary><c>null</c> retire le seuil.</summary>
    /// <example>20000.00</example>
    public decimal? LowBalanceThreshold { get; set; }
}

/// <summary>Contestation d'une alimentation par le chef.</summary>
public sealed class DisputeCashFundingBody
{
    /// <summary>Motif de la liste <c>fundingDispute</c> de <c>GET /settings/cash</c>.</summary>
    /// <example>WrongAmount</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(50, ErrorMessage = "Trop long (50 caractères au maximum).")]
    public string? ReasonCode { get; set; }

    /// <summary>Obligatoire avec le motif <c>Other</c>.</summary>
    [StringLength(200, ErrorMessage = "Trop long (200 caractères au maximum).")]
    public string? ReasonNote { get; set; }

    /// <summary>Montant réellement reçu, obligatoire avec le motif <c>WrongAmount</c> (ignoré sinon).</summary>
    public decimal? ReceivedAmount { get; set; }

    public DisputeCashFundingDto ToDto() => new(ReasonCode, ReasonNote, ReceivedAmount);
}

/// <summary>Annulation d'une alimentation non confirmée par la direction.</summary>
public sealed class CancelCashFundingBody
{
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(200, ErrorMessage = "Trop long (200 caractères au maximum).")]
    public string? ReasonNote { get; set; }
}

/// <summary>Champs d'une dépense (saisie et correction).</summary>
public abstract class CashExpenseBody
{
    /// <summary>Montant en dinars, supérieur à 0, 2 décimales au plus. Un dépassement du solde n'est jamais refusé.</summary>
    /// <example>12500.50</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public decimal? Amount { get; set; }

    /// <summary>Obligatoire : date de la dépense, complète, jamais future (heure d'Algérie), sans limite dans le passé ; 400 <c>DATE_INVALIDE</c> sinon.</summary>
    /// <example>2026-11-26</example>
    public DateOnly? Date { get; set; }

    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public Guid? CategoryId { get; set; }

    /// <summary>Personne payée du chantier de la caisse : obligatoire pour une catégorie <c>requiresPerson</c>, refusée sinon.</summary>
    public Guid? TierId { get; set; }

    /// <summary>Bénéficiaire en texte libre (100 caractères au plus) ; remplacé par le nom de la personne quand <c>tierId</c> est donné.</summary>
    [StringLength(100, ErrorMessage = "Trop long (100 caractères au maximum).")]
    public string? BeneficiaryName { get; set; }

    /// <summary>Obligatoire pour une catégorie <c>requiresNote</c> et avec le motif « sans reçu » <c>Other</c>.</summary>
    [StringLength(200, ErrorMessage = "Trop long (200 caractères au maximum).")]
    public string? Note { get; set; }

    /// <summary>Motif « sans reçu » de la liste <c>noProof</c> ; obligatoire sans photo.</summary>
    /// <example>VendorWithoutReceipt</example>
    [StringLength(50, ErrorMessage = "Trop long (50 caractères au maximum).")]
    public string? NoProofReasonCode { get; set; }

    /// <summary><c>true</c> : une photo va suivre (422 <c>JUSTIFICATIF_OU_MOTIF_OBLIGATOIRE</c> sans photo ni motif).</summary>
    public bool WithPhoto { get; set; }

    public CashExpenseFields ToFields() => new(Amount, Date, CategoryId, TierId, BeneficiaryName, Note, NoProofReasonCode, WithPhoto);
}

/// <summary>Nouvelle dépense sur la caisse de la route.</summary>
public sealed class CreateCashExpenseRequest : CashExpenseBody
{
    /// <summary>Identifiant généré par le client : un renvoi donne 200 et la même dépense, sans nouveau numéro.</summary>
    /// <example>7c1e6a52-0d3b-4c59-9a43-6f1f2b9d8e10</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public Guid? ClientId { get; set; }

    /// <summary>« Saisi le » de l'appareil : information seulement.</summary>
    public DateTimeOffset? ClientCreatedAt { get; set; }

    public CreateCashExpenseDto ToDto() => new(ClientId, ClientCreatedAt, ToFields());
}

/// <summary>Correction d'une dépense : <b>remplacement complet</b> des champs (un champ absent est vidé).</summary>
public sealed class UpdateCashExpenseRequest : CashExpenseBody
{
    /// <summary>Version de la dépense lue (elle change aussi à l'ajout d'une photo).</summary>
    /// <example>52044</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(30, ErrorMessage = "La version est invalide.")]
    public string? Version { get; set; }

    public UpdateCashExpenseDto ToDto() => new(Version, ToFields());
}

/// <summary>Approbation d'une dépense : la version lue évite d'approuver une dépense corrigée entre-temps.</summary>
public sealed class ApproveCashExpenseBody
{
    /// <summary>Version de la dépense lue.</summary>
    /// <example>52044</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(30, ErrorMessage = "La version est invalide.")]
    public string? Version { get; set; }
}

/// <summary>Contrôle d'une dépense avec motif ou remarque : rejet, demande de complément, annulation d'un contrôle.</summary>
public sealed class ReviewCashExpenseBody
{
    /// <summary>Version de la dépense lue.</summary>
    /// <example>52044</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(30, ErrorMessage = "La version est invalide.")]
    public string? Version { get; set; }

    /// <summary>Rejet seulement : motif de la liste <c>expenseRejection</c> de <c>GET /settings/cash</c>.</summary>
    /// <example>Unjustified</example>
    [StringLength(50, ErrorMessage = "Trop long (50 caractères au maximum).")]
    public string? ReasonCode { get; set; }

    /// <summary>Obligatoire pour une demande de complément et l'annulation d'un contrôle ; avec le motif <c>Other</c> d'un rejet.</summary>
    [StringLength(200, ErrorMessage = "Trop long (200 caractères au maximum).")]
    public string? ReasonNote { get; set; }

    public CashReviewDto ToDto() => new(Version, ReasonCode, ReasonNote);
}

/// <summary>Une dépense du lot à approuver.</summary>
public sealed class ApproveCashExpenseItem
{
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public Guid? ExpenseId { get; set; }

    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(30, ErrorMessage = "La version est invalide.")]
    public string? Version { get; set; }
}

/// <summary>Approbation de 1 à 50 dépenses, chacune dans sa transaction.</summary>
public sealed class ApproveCashExpensesRequest
{
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [MinLength(1, ErrorMessage = "Au moins une dépense.")]
    [MaxLength(50, ErrorMessage = "50 dépenses au plus.")]
    public List<ApproveCashExpenseItem>? Items { get; set; }

    public IReadOnlyList<CashBatchItemDto> ToItems() => (Items ?? []).Select(item => new CashBatchItemDto(item.ExpenseId, item.Version)).ToList();
}

/// <summary>Réponse du chef à une demande de complément.</summary>
public sealed class ResubmitCashExpenseBody
{
    [StringLength(200, ErrorMessage = "Trop long (200 caractères au maximum).")]
    public string? Reply { get; set; }
}

/// <summary>« Mettre sur une autre caisse » : la dépense est annulée ici (motif « mauvaise caisse ») et recréée sur l'autre caisse ouverte du même chef.</summary>
public sealed class MoveCashExpenseRequest
{
    /// <summary>Autre caisse ouverte du titulaire (404 si ce n'est pas la sienne, 422 <c>CAISSE_CLOTUREE</c> si elle est clôturée).</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public Guid? TargetCashBoxId { get; set; }

    /// <summary>Identifiant de la nouvelle dépense : un renvoi donne 200 et la même dépense, sans nouveau numéro.</summary>
    /// <example>7c1e6a52-0d3b-4c59-9a43-6f1f2b9d8e10</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public Guid? NewClientId { get; set; }

    /// <summary>Autre personne payée, si celle de la dépense n'est pas affectée au chantier de la nouvelle caisse (422 <c>OUVRIER_NON_AFFECTE</c>).</summary>
    public Guid? TierId { get; set; }

    public MoveCashExpenseDto ToDto() => new(TargetCashBoxId, NewClientId, TierId);
}

/// <summary>Annulation d'une dépense par le chef.</summary>
public sealed class CancelCashExpenseBody
{
    /// <summary>Motif de la liste <c>expenseCancellation</c>.</summary>
    /// <example>EntryError</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(50, ErrorMessage = "Trop long (50 caractères au maximum).")]
    public string? ReasonCode { get; set; }

    /// <summary>Obligatoire avec le motif <c>Other</c>.</summary>
    [StringLength(200, ErrorMessage = "Trop long (200 caractères au maximum).")]
    public string? ReasonNote { get; set; }

    public CancelCashExpenseDto ToDto() => new(ReasonCode, ReasonNote);
}

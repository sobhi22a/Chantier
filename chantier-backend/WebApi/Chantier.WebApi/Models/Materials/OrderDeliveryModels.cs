using System.ComponentModel.DataAnnotations;
using Chantier.Core.DTOs.Materials;
using Chantier.Core.Entities.Materials;
using Chantier.Core.Materials;

namespace Chantier.WebApi.Models.Materials;

/// <summary>
/// Commande d'une demande validée. Quantité et unité sont celles de la demande (non modifiables) ; le prix est copié de la fiche produit (ou saisi pour cette
/// commande) et le montant calculé par le serveur ; le client ne fixe ni le statut ni l'auteur. Réservé aux rôles qui voient les prix (Achats, Admin).
/// </summary>
public sealed class CreateOrderRequest
{
    /// <summary>Identifiant généré par le client : un renvoi donne 200 et la même commande, sans nouvel effet.</summary>
    /// <example>7c1e6a52-0d3b-4c59-9a43-6f1f2b9d8e10</example>
    public Guid? ClientId { get; set; }

    /// <summary>Fournisseur du catalogue, actif (422 <c>FOURNISSEUR_INACTIF</c> sinon).</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public Guid? SupplierId { get; set; }

    /// <summary>Date de commande complète, pas dans le futur (heure d'Algérie).</summary>
    /// <example>2026-11-25</example>
    public DateOnly? OrderDate { get; set; }

    /// <summary>Livraison prévue, complète et pas avant la date de commande. Au-delà de la date de besoin : avertissement (<c>plannedAfterNeedDays</c>), jamais un blocage.</summary>
    /// <example>2026-11-26</example>
    public DateOnly? ExpectedDeliveryDate { get; set; }

    /// <summary>Prix propre à cette commande, par unité du prix de la fiche, supérieur à 0 ; absent : celui de la fiche. Demande <c>Prices.View</c>.</summary>
    /// <example>800.00</example>
    public decimal? UnitPrice { get; set; }

    /// <summary>N° du bon de commande (50 caractères au plus).</summary>
    /// <example>BC-2026-044</example>
    [StringLength(50, ErrorMessage = "Trop long (50 caractères au maximum).")]
    public string? PurchaseOrderNumber { get; set; }

    /// <summary>Remarque (200 caractères au plus).</summary>
    [StringLength(200, ErrorMessage = "Trop long (200 caractères au maximum).")]
    public string? Note { get; set; }

    public CreateOrderDto ToDto() => new(ClientId, new OrderFields(SupplierId, OrderDate, ExpectedDeliveryDate, PurchaseOrderNumber, Note), UnitPrice);
}

/// <summary>
/// Commande groupée : plusieurs demandes validées d'un chantier chez un fournisseur, sous un seul bon (BC-nnn attribué par le serveur). Tout ou rien.
/// </summary>
public sealed class CreatePurchaseOrderRequest
{
    /// <summary>Identifiant généré par le client : un renvoi des mêmes demandes donne 200 et le même bon.</summary>
    /// <example>7c1e6a52-0d3b-4c59-9a43-6f1f2b9d8e10</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public Guid? ClientId { get; set; }

    /// <summary>Fournisseur du catalogue, actif (422 <c>FOURNISSEUR_INACTIF</c> sinon).</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public Guid? SupplierId { get; set; }

    /// <summary>Date de commande complète, pas dans le futur (heure d'Algérie).</summary>
    /// <example>2026-11-27</example>
    public DateOnly? OrderDate { get; set; }

    /// <summary>Livraison prévue de toutes les demandes du bon, complète et pas avant la date de commande.</summary>
    /// <example>2026-11-30</example>
    public DateOnly? ExpectedDeliveryDate { get; set; }

    /// <summary>Référence externe (comptabilité, bon papier), 50 caractères au plus ; donnée commerciale.</summary>
    [StringLength(50, ErrorMessage = "Trop long (50 caractères au maximum).")]
    public string? PurchaseOrderNumber { get; set; }

    /// <summary>Remarque (200 caractères au plus), visible du chantier : aucun prix.</summary>
    [StringLength(200, ErrorMessage = "Trop long (200 caractères au maximum).")]
    public string? Note { get; set; }

    /// <summary>1 à 50 demandes distinctes du chantier.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [MinLength(1, ErrorMessage = "Au moins une demande.")]
    [MaxLength(50, ErrorMessage = "50 demandes au plus.")]
    public List<PurchaseOrderLineRequest>? Lines { get; set; }

    public CreatePurchaseOrderDto ToDto() => new(
        ClientId,
        new OrderFields(SupplierId, OrderDate, ExpectedDeliveryDate, PurchaseOrderNumber, Note),
        (Lines ?? []).Select(line => new PurchaseOrderLineDto(line?.RequestId, line?.ExpectedAmount, line?.UnitPrice)).ToList());
}

/// <summary>Demande à commander, au prix de la fiche produit ou à un prix saisi pour cette commande.</summary>
public sealed class PurchaseOrderLineRequest
{
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public Guid? RequestId { get; set; }

    /// <summary>Montant affiché à l'aperçu. S'il ne correspond plus au montant calculé, la ligne est refusée (<c>PRIX_MODIFIE</c>).</summary>
    /// <example>234000.00</example>
    public decimal? ExpectedAmount { get; set; }

    /// <summary>Prix propre à cette commande, par unité du prix de la fiche ; absent : celui de la fiche. Demande <c>Prices.View</c>.</summary>
    /// <example>800.00</example>
    public decimal? UnitPrice { get; set; }
}

/// <summary>Demandes à chiffrer avant de les commander.</summary>
public sealed class OrderPreviewRequest
{
    /// <summary>1 à 50 demandes distinctes.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [MinLength(1, ErrorMessage = "Au moins une demande.")]
    [MaxLength(50, ErrorMessage = "50 demandes au plus.")]
    public List<OrderPreviewLineRequest>? Lines { get; set; }

    public List<OrderPreviewLineDto> ToDto() => (Lines ?? []).Select(line => new OrderPreviewLineDto(line?.RequestId, line?.UnitPrice)).ToList();
}

/// <summary>Demande à chiffrer.</summary>
public sealed class OrderPreviewLineRequest
{
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public Guid? RequestId { get; set; }

    /// <summary>Prix saisi, s'il diffère de la fiche produit.</summary>
    /// <example>800.00</example>
    public decimal? UnitPrice { get; set; }
}

/// <summary>
/// Modification d'une commande : seuls les champs présents changent (la date de commande, la quantité et l'unité ne se modifient pas ; une valeur déjà posée se remplace,
/// elle ne s'efface pas). <c>version</c> détecte une modification concurrente (409 <c>CONFLIT_VERSION</c>).
/// </summary>
public sealed class UpdateOrderRequest
{
    /// <summary>Version de la commande, lue dans <c>order.version</c>.</summary>
    /// <example>51002</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(30, ErrorMessage = "La version est invalide.")]
    public string? Version { get; set; }

    public Guid? SupplierId { get; set; }

    public DateOnly? ExpectedDeliveryDate { get; set; }

    /// <summary>Nouveau prix de cette commande : recalcule son montant et celui de ses livraisons (historique sensible). Demande <c>Prices.View</c>.</summary>
    public decimal? UnitPrice { get; set; }

    [StringLength(50, ErrorMessage = "Trop long (50 caractères au maximum).")]
    public string? PurchaseOrderNumber { get; set; }

    [StringLength(200, ErrorMessage = "Trop long (200 caractères au maximum).")]
    public string? Note { get; set; }

    public UpdateOrderDto ToDto() => new(Version!, new OrderChanges(SupplierId, ExpectedDeliveryDate, PurchaseOrderNumber, Note), UnitPrice);
}

/// <summary>
/// Enregistrement d'une livraison, y compris hors ligne : <c>clientId</c> rend l'envoi idempotent. Le client ne fixe ni le numéro, ni le statut, ni le montant, ni le motif de
/// non-rattachement. Une livraison est un fait de chantier : elle n'est jamais refusée à cause du statut de la demande (elle est alors enregistrée non rattachée).
/// </summary>
public sealed class CreateDeliveryRequest
{
    /// <summary>Identifiant généré par le téléphone : un renvoi donne 200 et la même livraison, sans nouveau numéro.</summary>
    /// <example>7c1e6a52-0d3b-4c59-9a43-6f1f2b9d8e10</example>
    public Guid? ClientId { get; set; }

    /// <summary>Heure du téléphone (« saisi le ») : information seulement.</summary>
    public DateTimeOffset? ClientCreatedAt { get; set; }

    /// <summary>Demande livrée ; absente = livraison non rattachée. Une demande d'un autre chantier : 404.</summary>
    public Guid? RequestId { get; set; }

    /// <summary>Fournisseur du catalogue (par défaut celui de la commande) ; exactement un de <c>supplierId</c> et <c>freeSupplierName</c>.</summary>
    public Guid? SupplierId { get; set; }

    /// <summary>« Autre fournisseur » : nom libre de 3 à 100 caractères.</summary>
    [StringLength(100, ErrorMessage = "Trop long (100 caractères au maximum).")]
    public string? FreeSupplierName { get; set; }

    /// <summary>Produit du catalogue ; sans demande seulement (avec une demande, c'est celui de la demande : un autre produit donne 422 <c>PRODUIT_DIFFERENT</c>).</summary>
    public Guid? ProductId { get; set; }

    [StringLength(100, ErrorMessage = "Trop long (100 caractères au maximum).")]
    public string? FreeProductName { get; set; }

    /// <summary>Quantité reçue, dans l'unité de la demande ou une unité convertible (sac, kg, T) ; sinon 422 <c>UNITES_INCOMPATIBLES</c>.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public QuantityBody? Quantity { get; set; }

    /// <summary>Date de livraison complète, pas dans le futur (heure d'Algérie).</summary>
    /// <example>2026-11-25</example>
    public DateOnly? DeliveryDate { get; set; }

    /// <summary>N° du bon de livraison (30 caractères au plus), mis en majuscules.</summary>
    /// <example>BL-4471</example>
    [StringLength(30, ErrorMessage = "Trop long (30 caractères au maximum).")]
    public string? DeliveryNoteNumber { get; set; }

    /// <summary><c>Conform</c> (défaut) ou <c>WithReserve</c> (exige <c>reserveReasonCode</c>).</summary>
    public Conformity? Conformity { get; set; }

    /// <summary>Motif de réserve, de la liste de <c>GET /settings/materials</c> ; <c>Other</c> impose une remarque.</summary>
    [StringLength(50, ErrorMessage = "Trop long (50 caractères au maximum).")]
    public string? ReserveReasonCode { get; set; }

    [StringLength(200, ErrorMessage = "Trop long (200 caractères au maximum).")]
    public string? ReserveNote { get; set; }

    /// <summary>
    /// Prix d'une unité <b>de la livraison</b> en DZD, facultatif (2 décimales au plus) : il remplace celui de la commande. Demande
    /// <c>Prices.View</c> (403 sinon).
    /// </summary>
    /// <example>780.00</example>
    public decimal? UnitPrice { get; set; }

    public CreateDeliveryDto ToDto() => new(
        ClientId,
        ClientCreatedAt,
        RequestId,
        new DeliveryFields(
            SupplierId, FreeSupplierName, ProductId, FreeProductName, Quantity?.Value, Quantity?.Unit, DeliveryDate, DeliveryNoteNumber,
            Conformity, ReserveReasonCode, ReserveNote),
        UnitPrice: UnitPrice);
}

/// <summary>Correction d'une livraison : seuls les champs présents changent. <c>version</c> détecte une correction concurrente (409 <c>CONFLIT_VERSION</c>).</summary>
public sealed class UpdateDeliveryRequest
{
    /// <summary>Version lue avec la livraison.</summary>
    /// <example>49800</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(30, ErrorMessage = "La version est invalide.")]
    public string? Version { get; set; }

    public QuantityBody? Quantity { get; set; }

    public DateOnly? DeliveryDate { get; set; }

    /// <summary>N° de BL ; une valeur déjà posée se remplace, elle ne s'efface pas.</summary>
    [StringLength(30, ErrorMessage = "Trop long (30 caractères au maximum).")]
    public string? DeliveryNoteNumber { get; set; }

    public Conformity? Conformity { get; set; }

    [StringLength(50, ErrorMessage = "Trop long (50 caractères au maximum).")]
    public string? ReserveReasonCode { get; set; }

    [StringLength(200, ErrorMessage = "Trop long (200 caractères au maximum).")]
    public string? ReserveNote { get; set; }

    /// <summary>
    /// Prix d'une unité <b>de la livraison</b> en DZD, un prix déjà posé se remplace, il ne s'efface pas. Demande
    /// <c>Prices.View</c> (403 sinon).
    /// </summary>
    /// <example>780.00</example>
    public decimal? UnitPrice { get; set; }

    public UpdateDeliveryDto ToDto() => new(
        Version!,
        new DeliveryChanges(Quantity?.ToInput(), DeliveryDate, DeliveryNoteNumber, Conformity, ReserveReasonCode, ReserveNote),
        UnitPrice);
}

/// <summary>Rattachement d'une livraison à une demande du même chantier et du même produit.</summary>
public sealed class AttachBody
{
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public Guid? RequestId { get; set; }
}

/// <summary>Métadonnées d'une photo (bon de livraison ou justificatif de dépense, créables hors ligne) ; le fichier JPEG est envoyé ensuite par <c>PUT .../content</c>.</summary>
public sealed class CreatePhotoRequest
{
    /// <summary>Identifiant généré par le téléphone : un renvoi donne 200 et les mêmes métadonnées.</summary>
    /// <example>7c1e6a52-0d3b-4c59-9a43-6f1f2b9d8e10</example>
    public Guid? ClientId { get; set; }

    public DateTimeOffset? ClientCreatedAt { get; set; }

    /// <summary>Heure de la prise de vue (téléphone) : information seulement.</summary>
    public DateTimeOffset? TakenAt { get; set; }

    /// <summary>Toujours <c>image/jpeg</c> (415 <c>TYPE_FICHIER_REFUSE</c> sinon).</summary>
    /// <example>image/jpeg</example>
    [StringLength(50, ErrorMessage = "Trop long (50 caractères au maximum).")]
    public string? ContentType { get; set; }

    /// <summary>Taille du fichier envoyé, en octets (413 <c>FICHIER_TROP_GROS</c> au-delà de <c>maxPhotoBytes</c>).</summary>
    public long? SizeBytes { get; set; }

    /// <summary>Empreinte SHA-256 du fichier envoyé (64 caractères hexadécimaux) : rend l'envoi du fichier idempotent et vérifie son intégrité.</summary>
    [StringLength(64, ErrorMessage = "L'empreinte doit comporter 64 caractères.")]
    public string? Sha256 { get; set; }

    public CreatePhotoDto ToDto() => new(ClientId, ClientCreatedAt, TakenAt, ContentType, SizeBytes, Sha256);
}

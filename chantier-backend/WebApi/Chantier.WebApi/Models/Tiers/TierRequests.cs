using System.ComponentModel.DataAnnotations;
using Chantier.Core.DTOs.Tiers;
using Chantier.Core.Entities.Tiers;

namespace Chantier.WebApi.Models.Tiers;

/// <summary>Saisie d'un métier.</summary>
public abstract class TradeRequestBase
{
    /// <summary>Nom en français (obligatoire, unique sans tenir compte de la casse, des accents ni des espaces superflus).</summary>
    /// <example>Maçon</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(Trade.NameMaxLength, ErrorMessage = "Trop long (80 caractères au maximum).")]
    public string? NameFr { get; set; }

    /// <summary>Nom en arabe (facultatif).</summary>
    /// <example>بنّاء</example>
    [StringLength(Trade.NameMaxLength, ErrorMessage = "Trop long (80 caractères au maximum).")]
    public string? NameAr { get; set; }

    protected TradeInput ToInput() => new(NameFr, NameAr);
}

public sealed class CreateTradeRequest : TradeRequestBase
{
    public TradeInput ToDto() => ToInput();
}

public sealed class UpdateTradeRequest : TradeRequestBase
{
    /// <summary>Version lue avec le métier ; une version périmée donne 409 <c>CONFLIT_VERSION</c>.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(30, ErrorMessage = "La version est invalide.")]
    public string? Version { get; set; }

    public UpdateTradeDto ToDto() => new(Version!, ToInput());
}

/// <summary>Saisie d'une personne. Le téléphone est ignoré sans la permission <c>TierPhone.View</c>.</summary>
public abstract class TierRequestBase
{
    /// <summary>Nom complet.</summary>
    /// <example>Ouvrier Fictif</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(Tier.NameMaxLength, ErrorMessage = "Trop long (150 caractères au maximum).")]
    public string? FullName { get; set; }

    /// <summary>Téléphone au format algérien (facultatif).</summary>
    /// <example>0550 00 00 41</example>
    [StringLength(30, ErrorMessage = "Trop long (30 caractères au maximum).")]
    public string? Phone { get; set; }

    /// <summary>Wilaya (facultative ; obligatoire si une commune est donnée).</summary>
    /// <example>Blida</example>
    [StringLength(Tier.PlaceMaxLength, ErrorMessage = "Trop long (100 caractères au maximum).")]
    public string? Wilaya { get; set; }

    /// <summary>Commune (facultative).</summary>
    /// <example>Boufarik</example>
    [StringLength(Tier.PlaceMaxLength, ErrorMessage = "Trop long (100 caractères au maximum).")]
    public string? Commune { get; set; }

    /// <summary>Rue, cité ou lieu-dit (facultatif).</summary>
    [StringLength(Tier.AddressMaxLength, ErrorMessage = "Trop long (200 caractères au maximum).")]
    public string? Address { get; set; }

    /// <summary>Remarque (facultative).</summary>
    [StringLength(Tier.NoteMaxLength, ErrorMessage = "Trop long (500 caractères au maximum).")]
    public string? Note { get; set; }

    /// <summary>Métiers de la personne : au moins un.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public List<Guid>? TradeIds { get; set; }

    protected TierInput ToInput() => new(FullName, Phone, Address, Note, TradeIds, Wilaya, Commune);
}

public sealed class CreateTierRequest : TierRequestBase
{
    /// <summary>Identifiant généré par le client : le même envoi répété ne crée qu'une personne.</summary>
    public Guid? ClientId { get; set; }

    public CreateTierDto ToDto() => new(ClientId, ToInput());
}

public sealed class UpdateTierRequest : TierRequestBase
{
    /// <summary>Version lue avec la personne ; une version périmée donne 409 <c>CONFLIT_VERSION</c>.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(30, ErrorMessage = "La version est invalide.")]
    public string? Version { get; set; }

    public UpdateTierDto ToDto() => new(Version!, ToInput());
}

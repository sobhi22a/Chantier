using Chantier.Core.DTOs.Tiers;
using Chantier.Core.Entities.Common;
using Chantier.Core.Entities.Materials;
using Chantier.Core.Materials;
using Chantier.Core.Validation;

namespace Chantier.Core.Entities.Tiers;

/// <summary>
/// Tiers : une personne qui travaille sur les chantiers (ouvrier, macon...) sans compte de connexion, commune a tous les
/// chantiers. Elle a un ou plusieurs metiers. Le telephone est une donnee personnelle (<c>TierPhone.View</c>) : jamais
/// journalise. Jamais supprimee : desactivee.
/// Exception : un compte paye a sa fiche liee (<see cref="UserId"/>), visible dans la paie seulement.
/// </summary>
public class Tier : BasicEntity
{
    public const int NameMaxLength = 150;
    public const int AddressMaxLength = 200;
    public const int NoteMaxLength = 500;
    public const int PlaceMaxLength = 100;
    public const int MaxTrades = 20;

    // EF Core
    private Tier()
    {
    }

    public string FullName { get; private set; } = string.Empty;

    public string NormalizedName { get; private set; } = string.Empty;

    /// <summary>Format algerien <c>0[5-7]x xx xx xx</c> ; donnee personnelle.</summary>
    public string? Phone { get; private set; }

    /// <summary>Rue, cite ou lieu-dit ; donnee personnelle.</summary>
    public string? Address { get; private set; }

    public string? Wilaya { get; private set; }

    public string? Commune { get; private set; }

    public string? Note { get; private set; }

    /// <summary>Identifiant fourni par le client : deux appuis sur « Creer » ne creent qu'une personne.</summary>
    public Guid? ClientId { get; private set; }

    public List<TierTrade> Trades { get; private set; } = [];

    /// <summary>Compte paye par cette fiche : meme identifiant, sans metier ni coordonnees, jamais affectee a un chantier.</summary>
    public Guid? UserId { get; private set; }

    public bool IsActive { get; private set; } = true;

    public DateTimeOffset? DeactivatedAt { get; private set; }

    public static Tier Create(TierInput input, Guid? clientId = null)
    {
        var tier = new Tier { ClientId = clientId };
        tier.Apply(input, applyPhone: true);
        return tier;
    }

    /// <summary>Fiche de paie d'un compte.</summary>
    public static Tier ForUser(Guid userId, string fullName)
    {
        var tier = new Tier { Id = userId, UserId = userId };
        tier.Rename(fullName);
        return tier;
    }

    /// <summary>Le nom d'une fiche liee suit celui du compte.</summary>
    public void Rename(string fullName)
    {
        var name = fullName.Trim();
        FullName = name.Length > NameMaxLength ? name[..NameMaxLength] : name;
        NormalizedName = NameNormalizer.Normalize(FullName);
    }

    /// <param name="input">Nouvelles valeurs.</param>
    /// <param name="applyPhone"><c>false</c> : l'auteur ne voit pas le telephone, la valeur enregistree est conservee.</param>
    public void Update(TierInput input, bool applyPhone) => Apply(input, applyPhone);

    public void Deactivate(DateTimeOffset at)
    {
        if (IsActive)
        {
            IsActive = false;
            DeactivatedAt = at;
        }
    }

    public void Activate()
    {
        IsActive = true;
        DeactivatedAt = null;
    }

    private void Apply(TierInput input, bool applyPhone)
    {
        var errors = new ErrorCollector();

        var name = Trimmed(input.FullName);
        if (name is null)
        {
            errors.Add("fullName", "Le nom est obligatoire.");
        }
        else if (name.Length > NameMaxLength)
        {
            errors.Add("fullName", $"Trop long ({NameMaxLength} caractères au maximum).");
        }

        string? phone = null;
        if (applyPhone && !string.IsNullOrWhiteSpace(input.Phone))
        {
            phone = Supplier.NormalizePhone(input.Phone);
            if (phone is null)
            {
                // Aucune valeur saisie dans le message (donnee personnelle).
                errors.Add("phone", "Le téléphone doit être un numéro algérien (05, 06 ou 07 suivi de 8 chiffres).");
            }
        }

        var address = Trimmed(input.Address);
        if (address?.Length > AddressMaxLength)
        {
            errors.Add("address", $"Trop long ({AddressMaxLength} caractères au maximum).");
        }

        var note = Trimmed(input.Note);
        if (note?.Length > NoteMaxLength)
        {
            errors.Add("note", $"Trop long ({NoteMaxLength} caractères au maximum).");
        }

        var wilaya = Trimmed(input.Wilaya);
        if (wilaya?.Length > PlaceMaxLength)
        {
            errors.Add("wilaya", $"Trop long ({PlaceMaxLength} caractères au maximum).");
        }

        var commune = Trimmed(input.Commune);
        if (commune?.Length > PlaceMaxLength)
        {
            errors.Add("commune", $"Trop long ({PlaceMaxLength} caractères au maximum).");
        }
        else if (commune is not null && wilaya is null)
        {
            errors.Add("wilaya", "Choisissez la wilaya de la commune.");
        }

        var tradeIds = (input.TradeIds ?? []).Distinct().ToList();
        if (tradeIds.Count == 0)
        {
            errors.Add("tradeIds", "Choisissez au moins un métier.");
        }
        else if (tradeIds.Count > MaxTrades)
        {
            errors.Add("tradeIds", $"{MaxTrades} métiers au maximum.");
        }

        errors.ThrowIfAny();

        FullName = name!;
        NormalizedName = NameNormalizer.Normalize(name);
        Address = address;
        Wilaya = wilaya;
        Commune = commune;
        Note = note;
        if (applyPhone)
        {
            Phone = phone;
        }

        Trades.RemoveAll(link => !tradeIds.Contains(link.TradeId));
        Trades.AddRange(tradeIds
            .Where(tradeId => Trades.All(link => link.TradeId != tradeId))
            .ToList()
            .Select(tradeId => new TierTrade(Id, tradeId)));
    }

    private static string? Trimmed(string? value) => string.IsNullOrWhiteSpace(value) ? null : value.Trim();
}

/// <summary>Un metier d'une personne (table de liaison).</summary>
public class TierTrade
{
    // EF Core
    private TierTrade()
    {
    }

    public TierTrade(Guid tierId, Guid tradeId)
    {
        TierId = tierId;
        TradeId = tradeId;
    }

    public Guid TierId { get; private set; }

    public Guid TradeId { get; private set; }
}

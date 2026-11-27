using Chantier.Core.Entities.Common;
using Chantier.Core.Exceptions;
using Chantier.Core.Materials;
using Chantier.Core.Validation;

namespace Chantier.Core.Entities.Sites;

/// <summary>Noms saisis d'un type d'ouvrage.</summary>
public sealed record SiteTypeInput(string? NameFr, string? NameAr);

/// <summary>
/// Type d'ouvrage (ecole, logements...), commun a tous les chantiers. Les chantiers en gardent le <see cref="Code"/> :
/// renommer un type ne touche pas aux chantiers. Les types de depart ne se suppriment pas ; les autres se suppriment tant
/// qu'aucun chantier ne les utilise.
/// </summary>
public class SiteTypeDefinition : BasicEntity
{
    /// <summary>Un nom sert de code a un nouveau type : meme longueur maximale.</summary>
    public const int NameMaxLength = SiteType.CodeMaxLength;

    // EF Core
    private SiteTypeDefinition()
    {
    }

    public string Code { get; private set; } = string.Empty;

    public string NameFr { get; private set; } = string.Empty;

    public string? NameAr { get; private set; }

    public string NormalizedNameFr { get; private set; } = string.Empty;

    /// <summary>Type de depart, connu de toutes les versions des applications.</summary>
    public bool IsSystem { get; private set; }

    public bool IsActive { get; private set; } = true;

    public DateTimeOffset? DeactivatedAt { get; private set; }

    /// <summary>Nouveau type : son code reprend son premier nom, pour rester lisible partout.</summary>
    public static SiteTypeDefinition Create(SiteTypeInput input)
    {
        var type = new SiteTypeDefinition();
        type.Apply(input);
        type.Code = type.NameFr;
        return type;
    }

    public static SiteTypeDefinition CreateSystem(string code, SiteTypeInput input)
    {
        var type = Create(input);
        type.Code = code;
        type.IsSystem = true;
        return type;
    }

    /// <summary>Le code est deja pris par un autre type (renomme depuis) : un numero le distingue.</summary>
    public void UseCodeVariant(int number)
    {
        var suffix = $" {number}";
        Code = NameFr[..Math.Min(NameFr.Length, SiteType.CodeMaxLength - suffix.Length)] + suffix;
    }

    public void Update(SiteTypeInput input) => Apply(input);

    public void Deactivate(DateTimeOffset at)
    {
        if (Code == SiteType.Other)
        {
            throw new DomainRuleException(ErrorCodes.TypeOuvrageUtilise, "Le type « Autre » reste toujours disponible.");
        }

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

    public void EnsureDeletable(bool usedBySites)
    {
        if (IsSystem)
        {
            throw new DomainRuleException(ErrorCodes.TypeOuvrageUtilise, "Un type de départ ne se supprime pas : désactivez-le.");
        }

        if (usedBySites)
        {
            throw new DomainRuleException(ErrorCodes.TypeOuvrageUtilise, "Des chantiers utilisent ce type : désactivez-le.");
        }
    }

    private void Apply(SiteTypeInput input)
    {
        var errors = new ErrorCollector();

        var nameFr = string.IsNullOrWhiteSpace(input.NameFr) ? null : input.NameFr.Trim();
        if (nameFr is null)
        {
            errors.Add("nameFr", "Le nom est obligatoire.");
        }
        else if (nameFr.Length > NameMaxLength)
        {
            errors.Add("nameFr", $"Trop long ({NameMaxLength} caractères au maximum).");
        }

        var nameAr = string.IsNullOrWhiteSpace(input.NameAr) ? null : input.NameAr.Trim();
        if (nameAr?.Length > NameMaxLength)
        {
            errors.Add("nameAr", $"Trop long ({NameMaxLength} caractères au maximum).");
        }

        errors.ThrowIfAny();

        NameFr = nameFr!;
        NameAr = nameAr;
        NormalizedNameFr = NameNormalizer.Normalize(nameFr);
    }
}

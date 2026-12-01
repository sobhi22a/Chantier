using Chantier.Core.DTOs.Tiers;
using Chantier.Core.Entities.Common;
using Chantier.Core.Materials;
using Chantier.Core.Validation;

namespace Chantier.Core.Entities.Tiers;

/// <summary>
/// Metier (tache qu'une personne sait faire : macon, ferrailleur, peintre...), commun a tous les chantiers.
/// Une personne peut en avoir plusieurs. Jamais supprime : desactive.
/// </summary>
public class Trade : BasicEntity
{
    public const int NameMaxLength = 80;

    // EF Core
    private Trade()
    {
    }

    public string NameFr { get; private set; } = string.Empty;

    public string? NameAr { get; private set; }

    public string NormalizedNameFr { get; private set; } = string.Empty;

    public bool IsActive { get; private set; } = true;

    public DateTimeOffset? DeactivatedAt { get; private set; }

    public static Trade Create(TradeInput input)
    {
        var trade = new Trade();
        trade.Apply(input);
        return trade;
    }

    public void Update(TradeInput input) => Apply(input);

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

    private void Apply(TradeInput input)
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

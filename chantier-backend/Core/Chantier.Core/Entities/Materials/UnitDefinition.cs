using Chantier.Core.Entities.Common;
using Chantier.Core.Exceptions;
using Chantier.Core.Materials;
using Chantier.Core.Validation;

namespace Chantier.Core.Entities.Materials;

/// <summary>Noms et symboles saisis d'une unite.</summary>
public sealed record UnitInput(string? NameFr, string? NameAr, string? SymbolFr, string? SymbolAr);

/// <summary>
/// Libelles d'une unite de mesure (Metre carre, Tonne...). Le <see cref="Code"/> est celui de <see cref="MeasureUnit"/> : il ne
/// change jamais et porte les conversions (sac, kg, T) ; seuls les noms et symboles affiches se modifient. Une unite se
/// desactive (elle n'est plus proposee a la saisie) mais ne se supprime pas : des quantites existantes la portent.
/// </summary>
public class UnitDefinition : BasicEntity
{
    public const int NameMaxLength = 50;
    public const int SymbolMaxLength = 12;

    // EF Core
    private UnitDefinition()
    {
    }

    /// <summary>Code stable du contrat (<c>m2</c>, <c>t</c>, <c>sac</c>...).</summary>
    public string Code { get; private set; } = string.Empty;

    public string NameFr { get; private set; } = string.Empty;

    public string? NameAr { get; private set; }

    /// <summary>Symbole affiche a cote d'une quantite : <c>m²</c>, <c>T</c>.</summary>
    public string SymbolFr { get; private set; } = string.Empty;

    public string? SymbolAr { get; private set; }

    public string NormalizedNameFr { get; private set; } = string.Empty;

    public bool IsActive { get; private set; } = true;

    public DateTimeOffset? DeactivatedAt { get; private set; }

    public static UnitDefinition CreateSystem(string code, UnitInput input)
    {
        var unit = new UnitDefinition { Code = code };
        unit.Apply(input);
        return unit;
    }

    public void Update(UnitInput input) => Apply(input);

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

    private void Apply(UnitInput input)
    {
        var errors = new ErrorCollector();

        var nameFr = Clean(input.NameFr);
        if (nameFr is null)
        {
            errors.Add("nameFr", "Le nom est obligatoire.");
        }
        else if (nameFr.Length > NameMaxLength)
        {
            errors.Add("nameFr", $"Trop long ({NameMaxLength} caractères au maximum).");
        }

        var nameAr = Clean(input.NameAr);
        if (nameAr?.Length > NameMaxLength)
        {
            errors.Add("nameAr", $"Trop long ({NameMaxLength} caractères au maximum).");
        }

        var symbolFr = Clean(input.SymbolFr);
        if (symbolFr is null)
        {
            errors.Add("symbolFr", "Le symbole est obligatoire.");
        }
        else if (symbolFr.Length > SymbolMaxLength)
        {
            errors.Add("symbolFr", $"Trop long ({SymbolMaxLength} caractères au maximum).");
        }

        var symbolAr = Clean(input.SymbolAr);
        if (symbolAr?.Length > SymbolMaxLength)
        {
            errors.Add("symbolAr", $"Trop long ({SymbolMaxLength} caractères au maximum).");
        }

        errors.ThrowIfAny();

        NameFr = nameFr!;
        NameAr = nameAr;
        SymbolFr = symbolFr!;
        SymbolAr = symbolAr;
        NormalizedNameFr = NameNormalizer.Normalize(nameFr);
    }

    private static string? Clean(string? value) => string.IsNullOrWhiteSpace(value) ? null : value.Trim();
}

/// <summary>Unites de depart : une ligne par <see cref="MeasureUnit"/>, avec les libelles historiques de l'application.</summary>
public static class UnitDefaults
{
    public static IReadOnlyList<(string Code, UnitInput Input)> All { get; } =
    [
        ("u", new UnitInput("Pièce", "قطعة", "u", "قطعة")),
        ("ml", new UnitInput("Mètre linéaire", "متر طولي", "ml", "م.ط")),
        ("m2", new UnitInput("Mètre carré", "متر مربع", "m²", "م²")),
        ("m3", new UnitInput("Mètre cube", "متر مكعب", "m³", "م³")),
        ("kg", new UnitInput("Kilogramme", "كيلوغرام", "kg", "كغ")),
        ("t", new UnitInput("Tonne", "طن", "T", "طن")),
        ("sac", new UnitInput("Sac", "كيس", "sac", "كيس")),
        ("l", new UnitInput("Litre", "لتر", "L", "لتر")),
        ("h", new UnitInput("Heure", "ساعة", "h", "ساعة")),
        ("j", new UnitInput("Jour", "يوم", "j", "يوم")),
        ("pj", new UnitInput("Personne-jour", "يوم عمل", "pers·j", "يوم عمل")),
        ("ft", new UnitInput("Forfait", "جزافي", "forfait", "جزافي")),
    ];
}

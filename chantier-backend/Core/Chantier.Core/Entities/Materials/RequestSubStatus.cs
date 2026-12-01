using Chantier.Core.Entities.Common;
using Chantier.Core.Exceptions;
using Chantier.Core.Materials;
using Chantier.Core.Validation;

namespace Chantier.Core.Entities.Materials;

/// <summary>Couleurs proposees pour un statut : les memes noms sur le web et le mobile.</summary>
public static class StatusColors
{
    public const int MaxLength = 20;

    public static readonly IReadOnlyList<string> All = ["gray", "blue", "cyan", "teal", "green", "yellow", "orange", "red", "grape", "violet"];
}

/// <summary>Saisie d'un sous-statut : nom francais obligatoire, nom arabe, couleur de <see cref="StatusColors"/>, ordre d'affichage.</summary>
public sealed record SubStatusInput(string? NameFr, string? NameAr, string? Color, int? SortOrder);

/// <summary>
/// Sous-statut libre d'une demande (« Devis demandé », « Camion en route »), global, rattache a un statut systeme (ADR 0020).
/// Pose a la main sur une ligne et efface des que son statut change : <b>aucun effet sur les regles</b>.
/// </summary>
public class RequestSubStatus : BasicEntity
{
    public const int NameMaxLength = 50;

    public const int SortOrderMax = 999;

    // EF Core
    private RequestSubStatus()
    {
    }

    /// <summary>Statut systeme auquel il se rattache ; il ne change plus apres la creation.</summary>
    public RequestStatus ParentStatus { get; private set; }

    public string NameFr { get; private set; } = string.Empty;

    public string? NameAr { get; private set; }

    public string NormalizedNameFr { get; private set; } = string.Empty;

    public string Color { get; private set; } = string.Empty;

    public int SortOrder { get; private set; }

    public bool IsActive { get; private set; } = true;

    public static RequestSubStatus Create(RequestStatus parent, SubStatusInput input)
    {
        if (!Enum.IsDefined(parent))
        {
            throw new Exceptions.ValidationException("parentStatus", "Le statut est inconnu.");
        }

        var created = new RequestSubStatus { ParentStatus = parent };
        created.Apply(input);
        return created;
    }

    public void Update(SubStatusInput input) => Apply(input);

    public void Activate() => IsActive = true;

    public void Deactivate() => IsActive = false;

    private void Apply(SubStatusInput input)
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

        if (input.Color is null || !StatusColors.All.Contains(input.Color))
        {
            errors.Add("color", "Choisissez une couleur de la liste.");
        }

        var sortOrder = input.SortOrder ?? 0;
        if (sortOrder is < 0 or > SortOrderMax)
        {
            errors.Add("sortOrder", $"L'ordre est compris entre 0 et {SortOrderMax}.");
        }

        errors.ThrowIfAny();

        NameFr = nameFr!;
        NameAr = nameAr;
        NormalizedNameFr = NameNormalizer.Normalize(nameFr);
        Color = input.Color!;
        SortOrder = sortOrder;
    }
}

/// <summary>
/// Libelle et couleur choisis par l'administrateur pour un statut systeme (ADR 0020) ; une valeur absente garde l'origine.
/// Le code du statut, ses transitions et ses droits ne changent jamais.
/// </summary>
public class RequestStatusSetting : BasicEntity
{
    public const int LabelMaxLength = 30;

    // EF Core
    private RequestStatusSetting()
    {
    }

    public RequestStatus Status { get; private set; }

    public string? LabelFr { get; private set; }

    public string? LabelAr { get; private set; }

    public string? Color { get; private set; }

    public static RequestStatusSetting Create(RequestStatus status) => new() { Status = status };

    public void Apply(string? labelFr, string? labelAr, string? color)
    {
        var errors = new ErrorCollector();
        var fr = Clean(labelFr);
        var ar = Clean(labelAr);
        var chosen = Clean(color);

        if (fr?.Length > LabelMaxLength)
        {
            errors.Add("labelFr", $"Trop long ({LabelMaxLength} caractères au maximum).");
        }

        if (ar?.Length > LabelMaxLength)
        {
            errors.Add("labelAr", $"Trop long ({LabelMaxLength} caractères au maximum).");
        }

        if (chosen is not null && !StatusColors.All.Contains(chosen))
        {
            errors.Add("color", "Choisissez une couleur de la liste.");
        }

        errors.ThrowIfAny();

        LabelFr = fr;
        LabelAr = ar;
        Color = chosen;
    }

    private static string? Clean(string? value) => string.IsNullOrWhiteSpace(value) ? null : value.Trim();
}

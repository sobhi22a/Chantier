using Chantier.Core.Cash;
using Chantier.Core.Entities.Common;
using Chantier.Core.Exceptions;
using Chantier.Core.Materials;
using Chantier.Core.Validation;

namespace Chantier.Core.Entities.Cash;

/// <summary>
/// Categorie de depense, commune a tous les chantiers. Dix categories de depart, puis celles que l'on ajoute ; jamais supprimee (des depenses
/// la referencent) : on la desactive, elle n'est alors plus proposee.
/// </summary>
public class CashCategory : BasicEntity
{
    public const int NameMaxLength = 100;
    public const int SystemCodeMaxLength = 50;

    /// <summary>Code systeme de l'« Avance ouvrier » (bouton direct sur la caisse).</summary>
    public const string WorkerAdvance = "WorkerAdvance";

    // EF Core
    private CashCategory()
    {
    }

    public string NameFr { get; private set; } = string.Empty;

    public string? NameAr { get; private set; }

    public string NormalizedName { get; private set; } = string.Empty;

    /// <summary>La personne payee se choisit dans la liste des personnes du chantier (obligatoire).</summary>
    public bool RequiresPerson { get; private set; }

    public bool RequiresNote { get; private set; }

    public string? SystemCode { get; private set; }

    public int SortOrder { get; private set; }

    public bool IsActive { get; private set; } = true;

    /// <summary>Nouvelle categorie saisie par un utilisateur (jamais une categorie systeme).</summary>
    public static CashCategory Create(CashCategoryInput input, int sortOrder)
    {
        var category = new CashCategory { SortOrder = sortOrder };
        category.Apply(input);
        return category;
    }

    public void Update(CashCategoryInput input)
    {
        // « Avance ouvrier » alimente la liste des avances : la personne reste obligatoire.
        if (SystemCode is not null && !input.RequiresPerson)
        {
            throw new DomainRuleException(ErrorCodes.CategorieSysteme, "Cette catégorie du système exige toujours une personne.");
        }

        Apply(input);
        if (input.SortOrder is { } order)
        {
            SortOrder = order;
        }
    }

    public void Deactivate()
    {
        if (SystemCode is not null)
        {
            throw new DomainRuleException(ErrorCodes.CategorieSysteme, "Une catégorie du système ne se désactive pas.");
        }

        IsActive = false;
    }

    public void Activate() => IsActive = true;

    private void Apply(CashCategoryInput input)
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
        NormalizedName = NameNormalizer.Normalize(nameFr);
        RequiresPerson = input.RequiresPerson;
        RequiresNote = input.RequiresNote;
    }

    public static CashCategory Create(string nameFr, string? nameAr, int sortOrder, bool requiresPerson = false, bool requiresNote = false, string? systemCode = null)
        => new()
        {
            NameFr = nameFr,
            NameAr = nameAr,
            NormalizedName = NameNormalizer.Normalize(nameFr),
            RequiresPerson = requiresPerson,
            RequiresNote = requiresNote,
            SystemCode = systemCode,
            SortOrder = sortOrder,
        };
}

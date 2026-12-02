using Chantier.Core.Entities.Common;
using Chantier.Core.Materials;

namespace Chantier.Core.Entities.Cash;

/// <summary>
/// Categorie de depense, commune a tous les chantiers. Dix categories de depart ; jamais supprimee (la gestion par la direction arrive au lot 3).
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

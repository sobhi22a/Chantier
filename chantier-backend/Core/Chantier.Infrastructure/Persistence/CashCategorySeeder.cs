using Chantier.Core.Entities.Cash;
using Microsoft.EntityFrameworkCore;

namespace Chantier.Infrastructure.Persistence;

/// <summary>
/// Les dix categories de depense de depart (US-CAI, tableau « Categories »), ecrites <b>seulement quand la table est vide</b> : une categorie
/// renommee ou desactivee ensuite n'est jamais reecrite au demarrage. Traductions arabes a faire relire (Q-CAI-12).
/// </summary>
public sealed class CashCategorySeeder(ApplicationDbContext db)
{
    public sealed record Default(string NameFr, string NameAr, bool RequiresPerson = false, bool RequiresNote = false, string? SystemCode = null);

    public static readonly IReadOnlyList<Default> Defaults =
    [
        new("Matériaux", "مواد"),
        new("Outillage et consommables", "أدوات ومستهلكات"),
        new("Transport et déchargement", "النقل والتفريغ"),
        new("Carburant", "الوقود"),
        new("Location et réparation", "الكراء والتصليح"),
        new("Restauration", "الإطعام"),
        new("Journalier occasionnel", "عامل مياوم"),
        new("Avance ouvrier", "تسبيق للعامل", RequiresPerson: true, SystemCode: CashCategory.WorkerAdvance),
        new("Paiement ouvrier ou sous-traitant", "دفع لعامل أو مقاول ثانوي", RequiresPerson: true),
        new("Divers", "متنوعات", RequiresNote: true),
    ];

    public async Task SeedAsync(CancellationToken cancellationToken = default)
    {
        if (await db.CashCategories.IgnoreQueryFilters().AnyAsync(cancellationToken))
        {
            return;
        }

        db.CashCategories.AddRange(Defaults.Select((category, index) => CashCategory.Create(
            category.NameFr, category.NameAr, index + 1, category.RequiresPerson, category.RequiresNote, category.SystemCode)));
        await db.SaveChangesAsync(cancellationToken);
    }
}

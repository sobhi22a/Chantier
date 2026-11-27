using Chantier.Core.DTOs.Tiers;
using Chantier.Core.Entities.Tiers;
using Microsoft.EntityFrameworkCore;

namespace Chantier.Infrastructure.Persistence;

/// <summary>
/// Metiers de depart, ecrits <b>seulement quand la table est vide</b> : ensuite l'entreprise tient la liste elle-meme
/// (renommer ou desactiver un metier n'est jamais annule au demarrage). Traductions arabes a faire relire (H-19).
/// </summary>
public sealed class TradeSeeder(ApplicationDbContext db)
{
    public static readonly IReadOnlyList<(string NameFr, string NameAr)> Defaults =
    [
        ("Ouvrier (manœuvre)", "عامل"),
        ("Maçon", "بنّاء"),
        ("Ferrailleur", "حداد تسليح"),
        ("Coffreur", "نجار قوالب"),
        ("Carreleur", "مبلّط"),
        ("Plâtrier", "جبّاس"),
        ("Peintre", "دهّان"),
        ("Plombier", "سبّاك"),
        ("Électricien", "كهربائي"),
        ("Menuisier", "نجار"),
        ("Soudeur", "لحّام"),
        ("Étanchéiste", "عامل عزل"),
        ("Conducteur d'engins", "سائق آلات"),
        ("Chauffeur", "سائق"),
        ("Gardien", "حارس"),
    ];

    public async Task SeedAsync(CancellationToken cancellationToken = default)
    {
        if (await db.Trades.IgnoreQueryFilters().AnyAsync(cancellationToken))
        {
            return;
        }

        db.Trades.AddRange(Defaults.Select(trade => Trade.Create(new TradeInput(trade.NameFr, trade.NameAr))));
        await db.SaveChangesAsync(cancellationToken);
    }
}

using Chantier.Core.Entities.Cash;
using Chantier.Core.Exceptions;
using Chantier.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace Chantier.Infrastructure.Services.Cash;

/// <summary>
/// Tant qu'une caisse est ouverte (A-9) : refus de retirer son titulaire du chantier, de changer son role et d'archiver le chantier
/// (<c>CAISSE_OUVERTE_SUR_CHANTIER</c>). La desactivation du compte reste possible. A appeler dans la transaction de l'action, sous le verrou
/// que l'ouverture prend aussi (<see cref="CashLocks"/>), sinon une caisse pourrait s'ouvrir entre le controle et l'ecriture.
/// </summary>
public static class CashOpenBoxes
{
    public const string ErrorField = "cashBoxes";

    /// <summary>Refuse s'il existe une caisse ouverte sur ce chantier et/ou de ce titulaire ; <c>errors.cashBoxes</c> les liste.</summary>
    public static async Task EnsureNoneAsync(ApplicationDbContext db, Guid? siteId, Guid? holderUserId, CancellationToken cancellationToken = default)
    {
        var open = await db.CashBoxes.AsNoTracking()
            .Where(box => box.Status == CashBoxStatus.Open
                && (siteId == null || box.SiteId == siteId)
                && (holderUserId == null || box.HolderUserId == holderUserId))
            .Join(db.Sites, box => box.SiteId, site => site.Id, (box, site) => new { site.Code, box.Number })
            .ToListAsync(cancellationToken);
        if (open.Count == 0)
        {
            return;
        }

        var labels = open.Select(box => $"{box.Code} / {box.Number}").Order(StringComparer.Ordinal).ToArray();
        throw new DomainRuleException(ErrorCodes.CaisseOuverteSurChantier, "Clôturez d'abord la caisse ouverte sur ce chantier.")
        {
            Errors = new Dictionary<string, string[]> { [ErrorField] = labels },
        };
    }
}

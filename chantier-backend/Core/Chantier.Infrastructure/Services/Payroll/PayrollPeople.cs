using Chantier.Core.Entities.Tiers;
using Chantier.Core.Exceptions;
using Chantier.Core.Payroll;
using Chantier.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace Chantier.Infrastructure.Services.Payroll;

/// <summary>Les personnes de la paie et du pointage : ouvriers (tiers) et comptes de l'application.</summary>
internal static class PayrollPeople
{
    internal sealed record Person(Guid Id, string FullName, bool IsActive, PayrollPersonKind Kind);

    /// <summary>Ouvriers et comptes. Un compte pas encore regle porte son propre identifiant.</summary>
    public static async Task<List<Person>> ListAsync(ApplicationDbContext db, CancellationToken cancellationToken)
    {
        var tiers = await db.Tiers.AsNoTracking()
            .Select(tier => new { tier.Id, tier.FullName, tier.IsActive, tier.UserId })
            .ToListAsync(cancellationToken);
        var linked = tiers.Where(tier => tier.UserId is not null).ToDictionary(tier => tier.UserId!.Value, tier => tier.Id);
        var users = await db.Users.AsNoTracking()
            .Select(user => new { user.Id, user.FullName, user.IsActive })
            .ToListAsync(cancellationToken);

        return tiers.Where(tier => tier.UserId is null)
            .Select(tier => new Person(tier.Id, tier.FullName, tier.IsActive, PayrollPersonKind.Worker))
            .Concat(users.Select(user => new Person(
                linked.GetValueOrDefault(user.Id, user.Id), user.FullName, user.IsActive, PayrollPersonKind.User)))
            .ToList();
    }

    /// <summary>La personne, pour ecriture (sous le verrou de la paie) : cree ou renomme la fiche liee a un compte.</summary>
    public static async Task<Tier> EnsureTierAsync(ApplicationDbContext db, Guid tierId, CancellationToken cancellationToken)
    {
        var tier = await db.Tiers.FirstOrDefaultAsync(candidate => candidate.Id == tierId, cancellationToken);
        var userId = tier is null ? tierId : tier.UserId;
        if (userId is not { } id)
        {
            return tier!;
        }

        var name = await db.Users.AsNoTracking().Where(user => user.Id == id).Select(user => user.FullName)
            .FirstOrDefaultAsync(cancellationToken)
            ?? throw new NotFoundException();
        if (tier is null)
        {
            tier = Tier.ForUser(id, name);
            db.Tiers.Add(tier);
        }
        else
        {
            tier.Rename(name);
        }

        return tier;
    }
}

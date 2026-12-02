using Chantier.Core.Abstractions;
using Chantier.Core.Entities.Cash;
using Chantier.Core.Exceptions;
using Chantier.Core.Identity;
using Chantier.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace Chantier.Infrastructure.Services.Cash;

/// <summary>
/// <b>Seule regle de visibilite et de droit de la caisse</b> (ADR 0024), pour l'API REST comme pour la synchronisation : jamais <c>[SiteScoped]</c> ni
/// <c>ISiteAccess</c> (la direction gere des caisses de chantiers ou elle n'est pas affectee).
/// Une caisse est visible avec <c>CashBoxes.ViewAll</c> ; sinon sur un chantier affecte, pour son titulaire ou avec <c>CashExpenses.Control</c>.
/// Invisible ou inexistante : meme 404. Droit manquant : 403.
/// </summary>
public sealed class CashAccess(ApplicationDbContext db, ICurrentUser currentUser, IUserPermissions permissions)
{
    public Guid UserId => currentUser.Id ?? throw new NotFoundException();

    public async Task RequireAsync(string permission, CancellationToken cancellationToken = default)
    {
        if (!await permissions.HasAsync(permission, cancellationToken))
        {
            throw new ForbiddenException();
        }
    }

    public Task<bool> HasAsync(string permission, CancellationToken cancellationToken = default)
        => permissions.HasAsync(permission, cancellationToken);

    /// <summary>Les caisses que l'utilisateur peut voir (suivies si elles sont chargees pour une ecriture).</summary>
    public async Task<IQueryable<CashBox>> VisibleBoxesAsync(CancellationToken cancellationToken = default)
    {
        var granted = await permissions.GetAsync(cancellationToken);
        if (granted.Contains(Permissions.CashBoxesViewAll))
        {
            return db.CashBoxes;
        }

        var userId = UserId;
        var control = granted.Contains(Permissions.CashExpensesControl);

        // L'affectation est relue a chaque requete : un retrait coupe l'acces aussitot.
        return db.CashBoxes.Where(box => (box.HolderUserId == userId || control)
            && db.SiteMembers.Any(member => member.SiteId == box.SiteId && member.UserId == userId));
    }

    /// <summary>La caisse si elle est visible, sinon 404.</summary>
    public async Task<CashBox> VisibleBoxAsync(Guid boxId, CancellationToken cancellationToken = default)
        => await (await VisibleBoxesAsync(cancellationToken)).FirstOrDefaultAsync(box => box.Id == boxId, cancellationToken)
            ?? throw new NotFoundException();

    /// <summary>Action du titulaire : <c>CashBoxes.Use</c> (403) sur <b>sa</b> caisse visible (la caisse d'un autre est introuvable).</summary>
    public async Task<CashBox> HolderBoxAsync(Guid boxId, CancellationToken cancellationToken = default)
    {
        await RequireAsync(Permissions.CashBoxesUse, cancellationToken);
        var box = await VisibleBoxAsync(boxId, cancellationToken);
        return box.HolderUserId == UserId ? box : throw new NotFoundException();
    }

    /// <summary>Action de gestion : <c>CashBoxes.Manage</c> (403) sur une caisse visible.</summary>
    public async Task<CashBox> ManagedBoxAsync(Guid boxId, CancellationToken cancellationToken = default)
    {
        await RequireAsync(Permissions.CashBoxesManage, cancellationToken);
        return await VisibleBoxAsync(boxId, cancellationToken);
    }

    /// <summary>
    /// Controle d'une depense : <c>CashExpenses.Control</c> (403) sur une caisse visible. Personne ne controle sa propre caisse, meme avec tous les droits
    /// (<c>AUTO_CONTROLE_INTERDIT</c>).
    /// </summary>
    public async Task<CashBox> ControlledBoxAsync(Guid boxId, CancellationToken cancellationToken = default)
    {
        await RequireAsync(Permissions.CashExpensesControl, cancellationToken);
        var box = await VisibleBoxAsync(boxId, cancellationToken);
        return box.HolderUserId == UserId
            ? throw new DomainRuleException(ErrorCodes.AutoControleInterdit, "Vous ne pouvez pas contrôler votre propre caisse.")
            : box;
    }

    /// <summary>Une caisse qui n'existe pas encore (ouverture) serait-elle visible de l'utilisateur sur ce chantier ?</summary>
    public async Task<bool> CanSeeNewBoxAsync(Guid siteId, CancellationToken cancellationToken = default)
    {
        var granted = await permissions.GetAsync(cancellationToken);
        if (granted.Contains(Permissions.CashBoxesViewAll))
        {
            return true;
        }

        var userId = UserId;
        return granted.Contains(Permissions.CashExpensesControl)
            && await db.SiteMembers.AnyAsync(member => member.SiteId == siteId && member.UserId == userId, cancellationToken);
    }
}

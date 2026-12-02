using Chantier.Infrastructure.Sync;

namespace Chantier.Infrastructure.Services.Cash;

/// <summary>
/// Noms des verrous applicatifs de la caisse (<c>AppLocks</c>) et ordre dans lequel les prendre (A-5) : affectations du chantier, puis titulaire, puis
/// caisse(s) par identifiant croissant, puis compteur de numerotation. <b>Tous avant la premiere lecture qui sert a decider et la premiere
/// ecriture</b>. Le retrait d'affectation et l'archivage prennent le premier, le changement de role le deuxieme : aucune caisse ne s'ouvre
/// pendant qu'on retire son titulaire. Toute ecriture sur une caisse prend le troisieme : deux depenses simultanees se mettent en file, sinon
/// (lecture instantanee, <c>READ_COMMITTED_SNAPSHOT</c>) elles liraient le meme ancien solde.
/// </summary>
internal static class CashLocks
{
    public static string Site(Guid siteId) => SyncTouch.AssignmentLock(siteId);

    public static string Holder(Guid userId) => $"cash-holder:{userId:N}";

    public static string Box(Guid boxId) => $"cash-box:{boxId:N}";
}

using Chantier.Core.Entities.Identity;

namespace Chantier.Infrastructure.SeedData.Demo;

/// <summary>
/// Comptes de demonstration (<c>*.dev</c>). Aucun chantier, zone, affectation, demande ni commande n'est amorce : ils se saisissent dans l'application.
/// Tout est <b>fictif</b> (noms, telephones) : aucune donnee reelle (CA-017.5).
/// </summary>
public static class DemoData
{
    public const string AdminUser = "admin.dev";
    public const string DirectionUser = "direction.dev";
    public const string SiteManagerUser = "conducteur.dev";
    public const string PurchasingUser = "achats.dev";
    public const string ForemanUser = "chef.dev";
    public const string CrewLeaderUser = "equipe.dev";
    public const string UnassignedUser = "nonaffecte.dev";

    /// <summary>Second chef de chantier : titulaire de deux caisses dans les exemples de la caisse.</summary>
    public const string SecondForemanUser = "chef2.dev";

    public sealed record DemoAccount(string UserName, string FullName, string Role, string Phone);

    public static IReadOnlyList<DemoAccount> Accounts { get; } =
    [
        new(AdminUser, "Farid L.", RoleNames.Admin, "0550 00 00 11"),
        new(DirectionUser, "Meriem S.", RoleNames.Direction, "0550 00 00 12"),
        new(SiteManagerUser, "Slimane H.", RoleNames.ConducteurTravaux, "0550 00 00 13"),
        new(PurchasingUser, "Amel R.", RoleNames.Achats, "0550 00 00 14"),
        new(ForemanUser, "Mourad B.", RoleNames.ChefChantier, "0550 00 00 15"),
        new(CrewLeaderUser, "Toufik G.", RoleNames.ChefEquipe, "0550 00 00 16"),
        new(UnassignedUser, "Nadia Z.", RoleNames.ChefChantier, "0550 00 00 17"),
        new(SecondForemanUser, "Karim Z.", RoleNames.ChefChantier, "0550 00 00 18"),
    ];
}

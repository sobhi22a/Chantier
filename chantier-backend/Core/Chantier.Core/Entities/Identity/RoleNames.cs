namespace Chantier.Core.Entities.Identity;

/// <summary>
/// Les six roles fixes, amorces par le code. L'administrateur peut en creer d'autres ; un utilisateur
/// n'a toujours qu'un seul role (H-01).
/// </summary>
public static class RoleNames
{
    public const string Admin = "Admin";
    public const string Direction = "Direction";
    public const string ConducteurTravaux = "ConducteurTravaux";
    public const string Achats = "Achats";
    public const string ChefChantier = "ChefChantier";
    public const string ChefEquipe = "ChefEquipe";

    public static readonly IReadOnlyList<string> All =
    [
        Admin, Direction, ConducteurTravaux, Achats, ChefChantier, ChefEquipe,
    ];
}

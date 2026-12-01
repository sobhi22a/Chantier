using System.ComponentModel.DataAnnotations;
using Chantier.Core.Identity;

namespace Chantier.WebApi.Models.Administration;

/// <summary>Création d'un compte. Aucun mot de passe : le serveur en génère un provisoire.</summary>
public sealed class CreateUserRequest
{
    /// <summary>Identifiant de connexion (unique, 3 à 64 caractères sans accent).</summary>
    /// <example>fictif.chef</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(64, ErrorMessage = "Trop long (64 caractères au maximum).")]
    public string? UserName { get; set; }

    /// <summary>Nom complet affiché.</summary>
    /// <example>Nom Fictif</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(150, ErrorMessage = "Trop long (150 caractères au maximum).")]
    public string? FullName { get; set; }

    /// <summary>Nom du rôle ; aucune valeur par défaut.</summary>
    /// <example>ChefChantier</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(50, ErrorMessage = "Trop long (50 caractères au maximum).")]
    public string? RoleName { get; set; }

    /// <summary><c>fr</c> ou <c>ar</c>.</summary>
    /// <example>fr</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(2, ErrorMessage = "La langue doit être « fr » ou « ar ».")]
    public string? Language { get; set; }

    /// <summary>Téléphone au format algérien (facultatif).</summary>
    /// <example>0550 00 00 31</example>
    [StringLength(30, ErrorMessage = "Trop long (30 caractères au maximum).")]
    public string? Phone { get; set; }

    public CreateUserDto ToDto() => new(UserName, FullName, RoleName, Language, Phone);
}

/// <summary>Modification d'un compte ; l'identifiant de connexion ne change pas.</summary>
public sealed class UpdateUserRequest
{
    /// <summary>Version lue avec le compte ; une version périmée donne 409 <c>CONFLIT_VERSION</c>.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(100, ErrorMessage = "La version est invalide.")]
    public string? Version { get; set; }

    /// <summary>Nom complet affiché.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(150, ErrorMessage = "Trop long (150 caractères au maximum).")]
    public string? FullName { get; set; }

    /// <summary>Nom du rôle.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(50, ErrorMessage = "Trop long (50 caractères au maximum).")]
    public string? RoleName { get; set; }

    /// <summary><c>fr</c> ou <c>ar</c>.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(2, ErrorMessage = "La langue doit être « fr » ou « ar ».")]
    public string? Language { get; set; }

    /// <summary>Téléphone ; ignoré sans la permission <c>UserPhone.View</c>.</summary>
    [StringLength(30, ErrorMessage = "Trop long (30 caractères au maximum).")]
    public string? Phone { get; set; }

    public UpdateUserDto ToDto() => new(Version!, FullName, RoleName, Language, Phone);
}

/// <summary>Création d'un rôle.</summary>
public sealed class CreateRoleRequest
{
    /// <summary>Nom unique ; il ne pourra plus être changé.</summary>
    /// <example>Magasinier</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(50, ErrorMessage = "Trop long (50 caractères au maximum).")]
    public string? Name { get; set; }

    /// <summary>Description facultative.</summary>
    [StringLength(200, ErrorMessage = "Trop long (200 caractères au maximum).")]
    public string? Description { get; set; }

    /// <summary>Permissions <c>Ressource.Action</c> données au rôle.</summary>
    /// <example>["Sites.View", "Zones.View"]</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public List<string>? Permissions { get; set; }

    public CreateRoleDto ToDto() => new(Name, Description, Permissions);
}

/// <summary>Modification d'un rôle : description et liste complète des permissions.</summary>
public sealed class UpdateRoleRequest
{
    /// <summary>Version lue avec le rôle ; une version périmée donne 409 <c>CONFLIT_VERSION</c>.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(100, ErrorMessage = "La version est invalide.")]
    public string? Version { get; set; }

    /// <summary>Description facultative.</summary>
    [StringLength(200, ErrorMessage = "Trop long (200 caractères au maximum).")]
    public string? Description { get; set; }

    /// <summary>Liste complète des permissions du rôle.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public List<string>? Permissions { get; set; }

    public UpdateRoleDto ToDto() => new(Version!, Description, Permissions);
}

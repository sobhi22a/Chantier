using System.ComponentModel.DataAnnotations;
using Chantier.Core.Entities.Sites;
using Chantier.Core.Sites;

namespace Chantier.WebApi.Models.Sites;

/// <summary>Noms d'un type de local.</summary>
public abstract class RoomTypeRequestBase
{
    /// <summary>Nom en français.</summary>
    /// <example>Laboratoire</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(RoomTypeDefinition.NameMaxLength, ErrorMessage = "Trop long (50 caractères au maximum).")]
    public string? NameFr { get; set; }

    /// <summary>Nom en arabe (facultatif).</summary>
    /// <example>مخبر</example>
    [StringLength(RoomTypeDefinition.NameMaxLength, ErrorMessage = "Trop long (50 caractères au maximum).")]
    public string? NameAr { get; set; }

    protected RoomTypeInput ToInput() => new(NameFr, NameAr);
}

/// <summary>Nouveau type de local.</summary>
public sealed class CreateRoomTypeRequest : RoomTypeRequestBase
{
    public RoomTypeInput ToDto() => ToInput();
}

/// <summary>Renommer un type de local.</summary>
public sealed class UpdateRoomTypeRequest : RoomTypeRequestBase
{
    /// <summary>Version lue avec le type ; une version périmée donne 409 <c>CONFLIT_VERSION</c>.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(30, ErrorMessage = "La version est invalide.")]
    public string? Version { get; set; }

    public UpdateRoomTypeDto ToDto() => new(Version!, ToInput());
}

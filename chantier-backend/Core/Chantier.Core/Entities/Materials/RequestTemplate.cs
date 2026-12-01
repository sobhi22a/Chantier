using Chantier.Core.Entities.Common;
using Chantier.Core.Materials;

namespace Chantier.Core.Entities.Materials;

/// <summary>Ligne d'un modele : un produit du catalogue <b>ou</b> un nom libre, une quantite et son unite.</summary>
public sealed record RequestTemplateLine(Guid? ProductId, string? FreeProductName, decimal Quantity, MeasureUnit Unit);

/// <summary>
/// Modele de demande (« Coulage de dalle »), commun a tous les chantiers (ADR 0021) : des produits et leurs quantites, repris a la saisie d'une demande.
/// Il ne porte ni chantier, ni zone, ni date, ni prix. Il ne se modifie pas : on le supprime et on l'enregistre de nouveau.
/// </summary>
public class RequestTemplate : BasicEntity
{
    public const int NameMaxLength = 80;

    // EF Core
    private RequestTemplate()
    {
    }

    public string Name { get; private set; } = string.Empty;

    public string NormalizedName { get; private set; } = string.Empty;

    public IReadOnlyList<RequestTemplateLine> Lines { get; private set; } = [];

    /// <summary>Nom deja nettoye et lignes deja validees par l'appelant.</summary>
    public static RequestTemplate Create(string name, IReadOnlyList<RequestTemplateLine> lines)
        => new() { Name = name, NormalizedName = NameNormalizer.Normalize(name), Lines = [.. lines] };
}

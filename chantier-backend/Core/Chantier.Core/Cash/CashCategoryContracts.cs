namespace Chantier.Core.Cash;

/// <summary>Saisie d'une catégorie de dépense.</summary>
/// <param name="NameFr">Nom en français (obligatoire, unique sans tenir compte de la casse ni des accents).</param>
/// <param name="NameAr">Nom en arabe (facultatif).</param>
/// <param name="RequiresPerson">La personne payée se choisit dans la liste des personnes du chantier.</param>
/// <param name="RequiresNote">Une remarque est obligatoire.</param>
/// <param name="SortOrder">Rang d'affichage ; absent : à la suite des autres (création) ou inchangé (modification).</param>
public sealed record CashCategoryInput(string? NameFr, string? NameAr, bool RequiresPerson, bool RequiresNote, int? SortOrder);

public sealed record UpdateCashCategoryDto(string Version, CashCategoryInput Data);

/// <summary>Gestion des catégories de dépense (<c>CashCategories.Update</c>). Une catégorie ne se supprime pas : on la désactive.</summary>
public interface ICashCategoryService
{
    /// <summary><c>CATEGORIE_EXISTANTE</c> si le nom est déjà pris.</summary>
    Task<CashCategoryResponse> CreateAsync(CashCategoryInput input, CancellationToken cancellationToken = default);

    /// <summary><c>CONFLIT_VERSION</c> si la catégorie a changé ; <c>CATEGORIE_EXISTANTE</c> ; <c>CATEGORIE_SYSTEME</c>.</summary>
    Task<CashCategoryResponse> UpdateAsync(Guid categoryId, UpdateCashCategoryDto dto, CancellationToken cancellationToken = default);

    /// <summary>Idempotent. <c>CATEGORIE_SYSTEME</c> pour « Avance ouvrier ».</summary>
    Task<CashCategoryResponse> SetActiveAsync(Guid categoryId, bool active, CancellationToken cancellationToken = default);
}

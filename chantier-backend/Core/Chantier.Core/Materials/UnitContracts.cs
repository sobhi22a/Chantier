using Chantier.Core.Entities.Materials;

namespace Chantier.Core.Materials;

public sealed record UpdateUnitDto(string Version, UnitInput Data);

/// <summary>Unite de mesure : code stable, noms et symboles affiches.</summary>
/// <param name="Code">Code du contrat (<c>m2</c>, <c>t</c>...) ; ne change jamais.</param>
/// <param name="SymbolFr">Symbole à côté d'une quantité (<c>m²</c>, <c>T</c>).</param>
public sealed record UnitResponse(
    Guid Id,
    string Code,
    string NameFr,
    string? NameAr,
    string SymbolFr,
    string? SymbolAr,
    bool IsActive,
    string Version)
{
    public static UnitResponse From(UnitDefinition unit)
        => new(unit.Id, unit.Code, unit.NameFr, unit.NameAr, unit.SymbolFr, unit.SymbolAr, unit.IsActive, unit.Version);
}

public interface IUnitService
{
    /// <summary>Petite liste bornée : sans pagination, dans l'ordre des unités du contrat.</summary>
    Task<IReadOnlyList<UnitResponse>> ListAsync(bool includeInactive, CancellationToken cancellationToken = default);

    Task<UnitResponse> UpdateAsync(Guid unitId, UpdateUnitDto dto, CancellationToken cancellationToken = default);

    Task<UnitResponse> SetActiveAsync(Guid unitId, bool active, CancellationToken cancellationToken = default);
}

using Chantier.Core.Materials;

namespace Chantier.Core.Payroll;

/// <summary>Prix par défaut d'une unité, en DZD.</summary>
public sealed record UnitRateResponse(Guid Id, MeasureUnit Unit, decimal UnitPrice, string Version);

public interface IUnitRateService
{
    /// <summary>Un prix au plus par unité : liste courte, sans pagination, dans l'ordre des unités.</summary>
    Task<IReadOnlyList<UnitRateResponse>> ListAsync(CancellationToken cancellationToken = default);

    /// <summary><c>PRIX_UNITE_EXISTANT</c> si l'unité a déjà un prix.</summary>
    Task<UnitRateResponse> CreateAsync(MeasureUnit? unit, decimal? unitPrice, CancellationToken cancellationToken = default);

    Task<UnitRateResponse> UpdateAsync(Guid unitRateId, string version, decimal? unitPrice, CancellationToken cancellationToken = default);

    /// <summary>Idempotent.</summary>
    Task DeleteAsync(Guid unitRateId, CancellationToken cancellationToken = default);
}

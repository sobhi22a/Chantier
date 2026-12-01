using Chantier.Core.DTOs.Tiers;
using Chantier.Core.Paging;

namespace Chantier.Core.Tiers;

public interface ITradeService
{
    /// <summary>Petite liste bornée : sans pagination, triée par nom.</summary>
    Task<IReadOnlyList<TradeResponse>> ListAsync(bool includeInactive, CancellationToken cancellationToken = default);

    /// <summary><c>METIER_EXISTANT</c> si le nom (sans casse, accents ni espaces superflus) est déjà pris.</summary>
    Task<TradeResponse> CreateAsync(TradeInput input, CancellationToken cancellationToken = default);

    Task<TradeResponse> UpdateAsync(Guid tradeId, UpdateTradeDto dto, CancellationToken cancellationToken = default);

    Task<TradeResponse> SetActiveAsync(Guid tradeId, bool active, CancellationToken cancellationToken = default);
}

public interface ITierService
{
    Task<PagedResult<TierResponse>> ListAsync(TierListQuery query, CancellationToken cancellationToken = default);

    Task<TierResponse> GetAsync(Guid tierId, CancellationToken cancellationToken = default);

    /// <summary>Création idempotente par <c>clientId</c> ; <c>METIER_INACTIF</c> pour un métier désactivé.</summary>
    Task<TierResponse> CreateAsync(CreateTierDto dto, CancellationToken cancellationToken = default);

    Task<TierResponse> UpdateAsync(Guid tierId, UpdateTierDto dto, CancellationToken cancellationToken = default);

    Task<TierResponse> SetActiveAsync(Guid tierId, bool active, CancellationToken cancellationToken = default);
}

public interface ISiteTierService
{
    Task<IReadOnlyList<SiteTierResponse>> ListAsync(Guid siteId, CancellationToken cancellationToken = default);

    /// <summary><c>TIERS_INACTIF</c> pour une personne désactivée, <c>CHANTIER_ARCHIVE</c> sur un chantier archivé.</summary>
    Task<SiteTierAssignmentResult> AssignAsync(Guid siteId, Guid tierId, CancellationToken cancellationToken = default);

    /// <summary>Retire une affectation (suppression logique tracée) ; sans effet si la personne n'est pas affectée.</summary>
    Task RemoveAsync(Guid siteId, Guid tierId, CancellationToken cancellationToken = default);
}

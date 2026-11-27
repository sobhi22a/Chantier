namespace Chantier.Core.DTOs.Tiers;

public sealed record TradeInput(string? NameFr, string? NameAr);

public sealed record UpdateTradeDto(string Version, TradeInput Data);

public sealed record TierInput(
    string? FullName,
    string? Phone,
    string? Address,
    string? Note,
    IReadOnlyList<Guid>? TradeIds,
    string? Wilaya = null,
    string? Commune = null);

public sealed record CreateTierDto(Guid? ClientId, TierInput Data);

public sealed record UpdateTierDto(string Version, TierInput Data);

/// <summary>Filtres de la liste des personnes (back-office : pagination par page avec total).</summary>
public sealed record TierListQuery(string? Search, Guid? TradeId, bool? IsActive, string? Sort, int Page, int PageSize);

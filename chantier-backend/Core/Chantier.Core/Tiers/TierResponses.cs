using System.Text.Json.Serialization;
using Chantier.Core.Entities.Tiers;

namespace Chantier.Core.Tiers;

/// <summary>Métier (tâche) proposé aux personnes.</summary>
public sealed record TradeResponse(
    Guid Id,
    string NameFr,
    string? NameAr,
    bool IsActive,
    string Version)
{
    public static TradeResponse From(Trade trade) => new(trade.Id, trade.NameFr, trade.NameAr, trade.IsActive, trade.Version);
}

/// <summary>Métier d'une personne.</summary>
public sealed record TierTradeResponse(Guid TradeId, string NameFr, string? NameAr);

/// <summary>
/// Personne travaillant sur les chantiers. <c>phone</c> est <b>absent</b> (clé non écrite) sans la permission <c>TierPhone.View</c>.
/// </summary>
/// <param name="Phone">Téléphone au format algérien ; donnée personnelle.</param>
/// <param name="Trades">Métiers de la personne (au moins un).</param>
public sealed record TierResponse(
    Guid Id,
    string FullName,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] string? Phone,
    string? Address,
    string? Wilaya,
    string? Commune,
    string? Note,
    IReadOnlyList<TierTradeResponse> Trades,
    bool IsActive,
    DateTimeOffset? DeactivatedAt,
    string Version,
    DateTimeOffset CreatedAt,
    string? CreatedByName,
    DateTimeOffset? UpdatedAt,
    string? UpdatedByName);

/// <summary>Personne affectée à un chantier. Le téléphone suit la même règle que la fiche (<c>TierPhone.View</c>).</summary>
public sealed record SiteTierResponse(
    Guid TierId,
    string FullName,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] string? Phone,
    IReadOnlyList<TierTradeResponse> Trades,
    bool IsActive,
    DateTimeOffset AssignedAt);

public sealed record SiteTierAssignmentResult(SiteTierResponse Tier, bool Created);

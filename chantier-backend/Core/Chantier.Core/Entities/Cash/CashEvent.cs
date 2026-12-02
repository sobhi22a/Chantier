using Chantier.Core.Entities.Common;
using Chantier.Core.Materials;

namespace Chantier.Core.Entities.Cash;

/// <summary>
/// Historique d'une caisse, d'un transfert ou d'une depense (A-8) : <b>immuable</b>, ecrit dans la transaction de l'action (qui, quand, ancien et
/// nouveau statut, motif, anciennes valeurs). L'auteur et l'heure du serveur sont ceux de l'audit. Jamais synchronise.
/// </summary>
public class CashEvent : BasicEntity
{
    public const int StatusMaxLength = 50;

    // EF Core
    private CashEvent()
    {
    }

    public Guid CashBoxId { get; private set; }

    public CashSubjectType SubjectType { get; private set; }

    public Guid SubjectId { get; private set; }

    public CashEventType Type { get; private set; }

    public string? FromStatus { get; private set; }

    public string? ToStatus { get; private set; }

    public string? ReasonCode { get; private set; }

    public string? ReasonNote { get; private set; }

    public IReadOnlyList<FieldChange>? Changes { get; private set; }

    public CashEventSource Source { get; private set; }

    /// <summary>« Saisi le » de l'appareil : information seulement.</summary>
    public DateTimeOffset? ClientCreatedAt { get; private set; }

    public static CashEvent Create(
        Guid cashBoxId,
        CashSubjectType subjectType,
        Guid subjectId,
        CashEventType type,
        CashEventSource source,
        DateTimeOffset? clientCreatedAt,
        string? fromStatus = null,
        string? toStatus = null,
        string? reasonCode = null,
        string? reasonNote = null,
        IReadOnlyList<FieldChange>? changes = null)
        => new()
        {
            // Identifiant croissant : l'historique se relit dans l'ordre d'ecriture.
            Id = MonotonicGuid.Next(),
            CashBoxId = cashBoxId,
            SubjectType = subjectType,
            SubjectId = subjectId,
            Type = type,
            Source = source,
            ClientCreatedAt = clientCreatedAt,
            FromStatus = fromStatus,
            ToStatus = toStatus,
            ReasonCode = reasonCode,
            ReasonNote = reasonNote,
            Changes = changes is { Count: > 0 } ? changes : null,
        };
}

using Chantier.Core.Entities.Sites;
using Chantier.Core.Entities.Works;
using Chantier.Core.Materials;
using Chantier.Core.Paging;

namespace Chantier.Core.Works;

/// <summary>Filtres des tâches d'un chantier.</summary>
/// <param name="Month">Mois de fin réelle (<c>AAAA-MM</c>).</param>
public sealed record WorkTaskListQuery(Guid? ZoneId, Guid? TierId, WorkTaskStatus? Status, string? Month, int Page, int PageSize);

/// <summary>Une zone et sa quantité, dans une création de tâches.</summary>
public sealed record WorkTaskLine(Guid? ClientId, Guid ZoneId, decimal? Quantity);

/// <summary>La même personne, le même métier, sur une ou plusieurs zones : une tâche par zone.</summary>
public sealed record CreateWorkTasksDto(
    Guid TierId,
    Guid TradeId,
    MeasureUnit? Unit,
    DateOnly? PlannedDate,
    DateOnly? CompletedOn,
    string? Note,
    IReadOnlyList<WorkTaskLine> Lines);

public sealed record UpdateWorkTaskDto(
    string Version,
    Guid ZoneId,
    Guid TierId,
    Guid TradeId,
    decimal? Quantity,
    MeasureUnit? Unit,
    DateOnly? PlannedDate,
    DateOnly? CompletedOn,
    string? Note);

/// <summary>Zone d'une tâche, de quoi composer son libellé.</summary>
/// <param name="Area">Superficie de la zone en m².</param>
public sealed record WorkTaskZone(
    Guid ZoneId,
    string Block,
    decimal? Elevation,
    string? RoomType,
    int? RoomNumber,
    string? RoomLabel,
    decimal? Area);

/// <summary>Un changement de statut ou d'avancement.</summary>
public sealed record WorkTaskHistory(
    WorkTaskStatus? FromStatus, WorkTaskStatus ToStatus, int? Progress, string? Reason, string? ByName, DateTimeOffset At);

/// <summary>Tâche d'un chantier.</summary>
/// <param name="Number">Numéro du chantier (<c>T-001</c>).</param>
/// <param name="Quantity">Quantité à réaliser ou réalisée, avec son unité.</param>
/// <param name="CompletedOn">Date de fin réelle.</param>
/// <param name="Progress">Avancement en % (0 à 100).</param>
/// <param name="InPayslip">La tâche est sur une fiche de paie : elle ne se modifie ni ne s'annule.</param>
/// <param name="PaidPercent">Part déjà payée, en % ; 100 : la tâche est payée.</param>
public sealed record WorkTaskResponse(
    Guid Id,
    Guid SiteId,
    Guid? ClientId,
    string Number,
    WorkTaskZone Zone,
    Guid TierId,
    string WorkerName,
    Guid TradeId,
    string TradeNameFr,
    string? TradeNameAr,
    Quantity Quantity,
    DateOnly PlannedDate,
    DateOnly? CompletedOn,
    WorkTaskStatus Status,
    int Progress,
    bool InPayslip,
    int PaidPercent,
    string? Note,
    string? CancelReason,
    IReadOnlyList<WorkTaskHistory> History,
    string Version,
    DateTimeOffset CreatedAt,
    string? CreatedByName,
    DateTimeOffset? UpdatedAt,
    string? UpdatedByName);

/// <summary>Travail d'une personne dans un métier et une unité.</summary>
/// <param name="Quantity">Terminé, réception comprise.</param>
/// <param name="AcceptedQuantity">Dont réceptionné.</param>
public sealed record WorkReportLine(
    Guid TradeId,
    string TradeNameFr,
    string? TradeNameAr,
    Quantity Quantity,
    Quantity AcceptedQuantity,
    int TaskCount,
    int ZoneCount);

/// <summary>Travail d'une personne : détail par métier et totaux par unité (des unités différentes ne s'additionnent jamais).</summary>
public sealed record WorkReportWorker(
    Guid TierId,
    string FullName,
    int TaskCount,
    int ZoneCount,
    IReadOnlyList<WorkReportLine> Lines,
    IReadOnlyList<Quantity> Totals);

/// <summary>Récapitulatif du travail réalisé sur un chantier, pour un mois ou depuis son début.</summary>
/// <param name="Month">Mois demandé (<c>AAAA-MM</c>) ; <c>null</c> = tout le chantier.</param>
public sealed record WorkReportResponse(
    Guid SiteId,
    string? Month,
    IReadOnlyList<WorkReportWorker> Workers,
    IReadOnlyList<Quantity> Totals);

/// <summary>Qui travaille sur une zone : une ligne par tâche non annulée.</summary>
public sealed record ZoneWorkerResponse(
    Guid ZoneId,
    Guid TaskId,
    string TaskNumber,
    Guid TierId,
    string WorkerName,
    Guid TradeId,
    string TradeNameFr,
    string? TradeNameAr,
    Quantity Quantity,
    WorkTaskStatus Status,
    int Progress);

public interface IWorkTaskService
{
    Task<PagedResult<WorkTaskResponse>> ListAsync(Guid siteId, WorkTaskListQuery query, CancellationToken cancellationToken = default);

    /// <summary>Création atomique et idempotente par <c>clientId</c> de chaque ligne.</summary>
    Task<IReadOnlyList<WorkTaskResponse>> CreateAsync(Guid siteId, CreateWorkTasksDto dto, CancellationToken cancellationToken = default);

    Task<WorkTaskResponse> UpdateAsync(Guid siteId, Guid taskId, UpdateWorkTaskDto dto, CancellationToken cancellationToken = default);

    Task<WorkTaskResponse> StartAsync(Guid siteId, Guid taskId, CancellationToken cancellationToken = default);

    Task<WorkTaskResponse> CompleteAsync(Guid siteId, Guid taskId, DateOnly? completedOn, CancellationToken cancellationToken = default);

    /// <summary>Avancement en % ; 100 termine la tâche à la date du jour.</summary>
    Task<WorkTaskResponse> SetProgressAsync(Guid siteId, Guid taskId, int progress, CancellationToken cancellationToken = default);

    Task<WorkTaskResponse> AcceptAsync(Guid siteId, Guid taskId, CancellationToken cancellationToken = default);

    Task<WorkTaskResponse> CancelAsync(Guid siteId, Guid taskId, string? reason, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<ZoneWorkerResponse>> ZoneWorkersAsync(Guid siteId, CancellationToken cancellationToken = default);

    Task<WorkReportResponse> ReportAsync(Guid siteId, string? month, CancellationToken cancellationToken = default);
}

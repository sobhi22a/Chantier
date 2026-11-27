using Chantier.Core.Entities.Works;
using Chantier.Core.Identity;
using Chantier.Core.Paging;
using Chantier.Core.Works;
using Chantier.WebApi.Authorization;
using Chantier.WebApi.Filters;
using Chantier.WebApi.Models.Works;
using Microsoft.AspNetCore.Mvc;

namespace Chantier.WebApi.Controllers.Works;

/// <summary>Tâches d'un chantier : qui fait quoi, sur quelle zone, et combien.</summary>
[ApiController]
[SiteScoped]
[Route("api/v1/sites/{siteId:guid}")]
[Produces("application/json")]
public sealed class WorkTasksController(IWorkTaskService tasks) : ControllerBase
{
    /// <summary>Tâches, les plus récentes d'abord.</summary>
    /// <param name="siteId">Chantier.</param>
    /// <param name="zoneId">Limiter à une zone.</param>
    /// <param name="tierId">Limiter à une personne.</param>
    /// <param name="taskStatus">Limiter à un statut.</param>
    /// <param name="month">Limiter aux tâches terminées dans un mois (<c>AAAA-MM</c>).</param>
    /// <param name="page">Numéro de page, à partir de 1.</param>
    /// <param name="pageSize">Taille de page (1 à 200).</param>
    /// <param name="cancellationToken">Annulation.</param>
    [HttpGet("tasks")]
    [HasPermission(PermissionResources.Tasks, PermissionActions.View)]
    [ProducesResponseType<PagedResult<WorkTaskResponse>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<PagedResult<WorkTaskResponse>>> List(
        Guid siteId,
        [FromQuery] Guid? zoneId,
        [FromQuery] Guid? tierId,
        [FromQuery] WorkTaskStatus? taskStatus,
        [FromQuery] string? month,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = PagingRules.DefaultPageSize,
        CancellationToken cancellationToken = default)
        => Ok(await tasks.ListAsync(siteId, new WorkTaskListQuery(zoneId, tierId, taskStatus, month, page, pageSize), cancellationToken));

    /// <summary>
    /// Créer une tâche par zone. Renvoyer les mêmes <c>clientId</c> rend les mêmes tâches. Une personne pas encore affectée au chantier
    /// l'est d'office (droit <c>SiteTiers.Update</c>), sinon 422 <c>OUVRIER_NON_AFFECTE</c>.
    /// </summary>
    [HttpPost("tasks")]
    [HasPermission(PermissionResources.Tasks, PermissionActions.Create)]
    [ProducesResponseType<ItemsResponse<WorkTaskResponse>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<ItemsResponse<WorkTaskResponse>>> Create(
        Guid siteId, [FromBody] CreateWorkTasksRequest request, CancellationToken cancellationToken)
        => Ok(new ItemsResponse<WorkTaskResponse>(await tasks.CreateAsync(siteId, request.ToDto(), cancellationToken)));

    /// <summary>Modifier une tâche. 422 <c>TACHE_VERROUILLEE</c>.</summary>
    [HttpPut("tasks/{taskId:guid}")]
    [HasPermission(PermissionResources.Tasks, PermissionActions.Update)]
    [ProducesResponseType<WorkTaskResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<WorkTaskResponse>> Update(
        Guid siteId, Guid taskId, [FromBody] UpdateWorkTaskRequest request, CancellationToken cancellationToken)
        => Ok(await tasks.UpdateAsync(siteId, taskId, request.ToDto(), cancellationToken));

    /// <summary>Démarrer une tâche à venir.</summary>
    [HttpPost("tasks/{taskId:guid}/start")]
    [HasPermission(PermissionResources.Tasks, PermissionActions.Update)]
    [ProducesResponseType<WorkTaskResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<WorkTaskResponse>> Start(Guid siteId, Guid taskId, CancellationToken cancellationToken)
        => Ok(await tasks.StartAsync(siteId, taskId, cancellationToken));

    /// <summary>Terminer une tâche : elle compte alors dans le travail réalisé.</summary>
    [HttpPost("tasks/{taskId:guid}/complete")]
    [HasPermission(PermissionResources.Tasks, PermissionActions.Update)]
    [ProducesResponseType<WorkTaskResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<WorkTaskResponse>> Complete(
        Guid siteId, Guid taskId, [FromBody] CompleteTaskBody body, CancellationToken cancellationToken)
        => Ok(await tasks.CompleteAsync(siteId, taskId, body.CompletedOn, cancellationToken));

    /// <summary>Saisir l'avancement en %. Au-dessus de 0 la tâche est en cours ; 100 la termine à la date du jour.</summary>
    [HttpPost("tasks/{taskId:guid}/progress")]
    [HasPermission(PermissionResources.Tasks, PermissionActions.Update)]
    [ProducesResponseType<WorkTaskResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<WorkTaskResponse>> Progress(
        Guid siteId, Guid taskId, [FromBody] TaskProgressBody body, CancellationToken cancellationToken)
        => Ok(await tasks.SetProgressAsync(siteId, taskId, body.Progress!.Value, cancellationToken));

    /// <summary>Réceptionner une tâche terminée (conducteur de travaux).</summary>
    [HttpPost("tasks/{taskId:guid}/accept")]
    [HasPermission(PermissionResources.Tasks, PermissionActions.Approve)]
    [ProducesResponseType<WorkTaskResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<WorkTaskResponse>> Accept(Guid siteId, Guid taskId, CancellationToken cancellationToken)
        => Ok(await tasks.AcceptAsync(siteId, taskId, cancellationToken));

    /// <summary>Annuler une tâche (motif obligatoire) : elle reste visible et ne compte plus.</summary>
    [HttpPost("tasks/{taskId:guid}/cancel")]
    [HasPermission(PermissionResources.Tasks, PermissionActions.Update)]
    [ProducesResponseType<WorkTaskResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<WorkTaskResponse>> Cancel(
        Guid siteId, Guid taskId, [FromBody] CancelTaskBody body, CancellationToken cancellationToken)
        => Ok(await tasks.CancelAsync(siteId, taskId, body.Reason, cancellationToken));

    /// <summary>Qui travaille sur chaque zone (tâches non annulées).</summary>
    [HttpGet("zone-workers")]
    [HasPermission(PermissionResources.Tasks, PermissionActions.View)]
    [ProducesResponseType<ItemsResponse<ZoneWorkerResponse>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<ItemsResponse<ZoneWorkerResponse>>> ZoneWorkers(Guid siteId, CancellationToken cancellationToken)
        => Ok(new ItemsResponse<ZoneWorkerResponse>(await tasks.ZoneWorkersAsync(siteId, cancellationToken)));

    /// <summary>Travail réalisé par personne, pour un mois ou pour tout le chantier.</summary>
    /// <param name="siteId">Chantier.</param>
    /// <param name="month">Mois (<c>AAAA-MM</c>) ; absent : tout le chantier.</param>
    /// <param name="cancellationToken">Annulation.</param>
    [HttpGet("work-report")]
    [HasPermission(PermissionResources.Tasks, PermissionActions.View)]
    [ProducesResponseType<WorkReportResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<WorkReportResponse>> Report(
        Guid siteId, [FromQuery] string? month, CancellationToken cancellationToken)
        => Ok(await tasks.ReportAsync(siteId, month, cancellationToken));
}

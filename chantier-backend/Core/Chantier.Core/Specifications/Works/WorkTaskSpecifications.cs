using Ardalis.Specification;
using Chantier.Core.Entities.Works;

namespace Chantier.Core.Specifications.Works;

/// <summary>
/// Tâches d'un chantier, les plus récentes d'abord. Tri et pagination ne servent que pour <c>ListAsync</c> :
/// <c>CountAsync</c> n'évalue que les critères.
/// </summary>
public sealed class WorkTasksSearchSpecification : Specification<WorkTask>
{
    public WorkTasksSearchSpecification(
        Guid siteId,
        Guid? zoneId,
        Guid? tierId,
        WorkTaskStatus? status,
        DateOnly? completedFrom,
        DateOnly? completedTo,
        int page,
        int pageSize)
    {
        Query.Where(task => task.SiteId == siteId);

        if (zoneId is { } zone)
        {
            Query.Where(task => task.ZoneId == zone);
        }

        if (tierId is { } tier)
        {
            Query.Where(task => task.TierId == tier);
        }

        if (status is { } wanted)
        {
            Query.Where(task => task.Status == wanted);
        }

        if (completedFrom is { } from && completedTo is { } to)
        {
            Query.Where(task => task.CompletedOn >= from && task.CompletedOn <= to);
        }

        Query.Include(task => task.Events);
        Query.OrderByDescending(task => task.CreatedAt).ThenByDescending(task => task.Number.Length).ThenByDescending(task => task.Number);
        Query.Skip((page - 1) * pageSize).Take(pageSize);
    }
}

public sealed class WorkTaskByIdSpecification : Specification<WorkTask>, ISingleResultSpecification<WorkTask>
{
    public WorkTaskByIdSpecification(Guid siteId, Guid taskId)
    {
        Query.Where(task => task.SiteId == siteId && task.Id == taskId).Include(task => task.Events);
    }
}

public sealed class WorkTasksByClientIdsSpecification : Specification<WorkTask>
{
    public WorkTasksByClientIdsSpecification(Guid siteId, IReadOnlyCollection<Guid> clientIds)
    {
        Query.Where(task => task.SiteId == siteId && task.ClientId != null && clientIds.Contains(task.ClientId.Value))
            .Include(task => task.Events);
    }
}

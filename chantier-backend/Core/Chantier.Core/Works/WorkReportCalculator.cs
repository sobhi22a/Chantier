using Chantier.Core.Entities.Works;
using Chantier.Core.Materials;

namespace Chantier.Core.Works;

/// <summary>Ce qu'il faut d'une tâche pour le récapitulatif.</summary>
public sealed record WorkEntry(Guid TierId, Guid TradeId, Guid ZoneId, decimal Quantity, MeasureUnit Unit, WorkTaskStatus Status);

/// <summary>
/// Récapitulatif par personne, calculé par le serveur en <c>decimal</c> (règle 3). Seules les tâches terminées ou réceptionnées
/// comptent ; les quantités ne s'additionnent qu'à unité égale (règle 1).
/// </summary>
public static class WorkReportCalculator
{
    public static (IReadOnlyList<WorkReportWorker> Workers, IReadOnlyList<Quantity> Totals) Build(
        IReadOnlyCollection<WorkEntry> entries,
        IReadOnlyDictionary<Guid, string> workerNames,
        IReadOnlyDictionary<Guid, (string NameFr, string? NameAr)> trades)
    {
        var done = entries.Where(entry => entry.Status is WorkTaskStatus.Done or WorkTaskStatus.Accepted).ToList();

        var workers = done
            .GroupBy(entry => entry.TierId)
            .Select(worker => new WorkReportWorker(
                worker.Key,
                workerNames.GetValueOrDefault(worker.Key, string.Empty),
                worker.Count(),
                worker.Select(entry => entry.ZoneId).Distinct().Count(),
                worker
                    .GroupBy(entry => (entry.TradeId, entry.Unit))
                    .Select(line =>
                    {
                        var (nameFr, nameAr) = trades.GetValueOrDefault(line.Key.TradeId, (string.Empty, null));
                        return new WorkReportLine(
                            line.Key.TradeId,
                            nameFr,
                            nameAr,
                            Quantity.Of(line.Sum(entry => entry.Quantity), line.Key.Unit),
                            Quantity.Of(line.Where(entry => entry.Status == WorkTaskStatus.Accepted).Sum(entry => entry.Quantity), line.Key.Unit),
                            line.Count(),
                            line.Select(entry => entry.ZoneId).Distinct().Count());
                    })
                    .OrderBy(line => line.TradeNameFr, StringComparer.Ordinal)
                    .ThenBy(line => line.Quantity.Unit)
                    .ToList(),
                TotalsByUnit(worker)))
            .OrderBy(worker => worker.FullName, StringComparer.Ordinal)
            .ThenBy(worker => worker.TierId)
            .ToList();

        return (workers, TotalsByUnit(done));
    }

    private static List<Quantity> TotalsByUnit(IEnumerable<WorkEntry> entries)
        => entries
            .GroupBy(entry => entry.Unit)
            .OrderBy(unit => unit.Key)
            .Select(unit => Quantity.Of(unit.Sum(entry => entry.Quantity), unit.Key))
            .ToList();
}

using Chantier.Core.Entities.Payroll;
using Chantier.Core.Exports;
using Chantier.Core.Materials;

namespace Chantier.Core.Payroll;

/// <summary>Fichier a telecharger.</summary>
public sealed record PayrollExport(string FileName, byte[] Content);

/// <summary>
/// Paie d'un mois pour Excel : une ligne par personne et le total des fiches, puis le detail des taches payees. Libelles en
/// francais ; les montants viennent des fiches, rien n'est recalcule autrement.
/// </summary>
public static class PayrollWorkbook
{
    public static PayrollExport Build(PayrollMonthResponse month)
    {
        var people = new List<IReadOnlyList<object?>>
        {
            Titles("Nom", "Type", "Paiement", "Salaire de base", "Jours d'absence", "Retenue d'absence", "Tâches", "Prime",
                "Autre retenue", "Net (DA)", "État", "Payée le", "Remarque"),
        };
        var tasks = new List<IReadOnlyList<object?>>
        {
            Titles("Nom", "Chantier", "Tâche", "Métier", "Terminée le", "Quantité", "Unité", "Prix unitaire", "Avancement %",
                "Part payée %", "Montant (DA)"),
        };

        foreach (var row in month.Rows)
        {
            var slip = row.Payslip;
            var kind = row.Kind == PayrollPersonKind.User ? "Utilisateur" : "Ouvrier";
            var mode = (slip?.Mode ?? row.Mode) switch
            {
                PayMode.Monthly => "Au mois",
                PayMode.PerTask => "À la tâche",
                _ => "Non réglé",
            };
            if (slip is null)
            {
                people.Add([row.FullName, kind, mode, null, null, null, null, null, null, null, "Pas de fiche"]);
                continue;
            }

            people.Add(
            [
                row.FullName,
                kind,
                mode,
                new XlsxAmount(slip.BaseSalary),
                slip.AbsenceDays,
                new XlsxAmount(slip.AbsenceAmount),
                new XlsxAmount(slip.TaskAmount),
                new XlsxAmount(slip.Bonus),
                new XlsxAmount(slip.Deduction),
                new XlsxAmount(slip.NetAmount),
                slip.IsPaid ? "Payée" : "À payer",
                slip.PaidOn,
                slip.Note,
            ]);
            tasks.AddRange(slip.Lines.Select(line => (IReadOnlyList<object?>)
            [
                row.FullName,
                line.SiteName,
                line.TaskNumber,
                line.TradeNameFr,
                line.CompletedOn,
                new XlsxQuantity(line.Quantity.Value),
                UnitText(line.Quantity.Unit),
                new XlsxAmount(line.UnitPrice),
                line.Progress,
                line.Percent,
                new XlsxAmount(line.Amount),
            ]));
        }

        var slips = month.Rows.Select(row => row.Payslip).OfType<PayslipResponse>().ToList();
        XlsxAmount Sum(Func<PayslipResponse, decimal> amount) => new(slips.Sum(amount), Bold: true);
        people.Add(
        [
            new XlsxTitle("Total"),
            null,
            null,
            Sum(slip => slip.BaseSalary),
            null,
            Sum(slip => slip.AbsenceAmount),
            Sum(slip => slip.TaskAmount),
            Sum(slip => slip.Bonus),
            Sum(slip => slip.Deduction),
            Sum(slip => slip.NetAmount),
        ]);

        var content = XlsxWorkbook.Write(
        [
            new XlsxSheet("Paie", [28, 13, 12, 16, 15, 17, 14, 12, 14, 16, 13, 12, 30], people),
            new XlsxSheet("Tâches", [28, 24, 9, 18, 13, 11, 8, 14, 13, 13, 14], tasks),
        ]);
        return new PayrollExport($"paie-{month.Month}.xlsx", content);
    }

    private static IReadOnlyList<object?> Titles(params string[] titles) => [.. titles.Select(title => new XlsxTitle(title))];

    private static string UnitText(MeasureUnit unit) => unit switch
    {
        MeasureUnit.SquareMeter => "m²",
        MeasureUnit.CubicMeter => "m³",
        MeasureUnit.Tonne => "T",
        MeasureUnit.Liter => "L",
        MeasureUnit.ManDay => "pers·j",
        _ => MeasureUnits.Code(unit),
    };
}

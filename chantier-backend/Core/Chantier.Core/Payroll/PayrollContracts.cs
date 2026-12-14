using Chantier.Core.Entities.Payroll;
using Chantier.Core.Entities.Works;
using Chantier.Core.Materials;
using Chantier.Core.Works;

namespace Chantier.Core.Payroll;

public sealed record PayRateInput(Guid TradeId, MeasureUnit? Unit, decimal? UnitPrice);

/// <summary>Une tache choisie : son prix, son avancement (<c>null</c> : inchange) et la part payee.</summary>
public sealed record TaskPaymentInput(Guid TaskId, decimal? UnitPrice, int? Progress, int? Percent);

/// <summary>Taches de la fiche d'un mois ; la liste remplace les taches deja sur la fiche.</summary>
public sealed record TaskPaymentDto(string? Month, string? SlipVersion, IReadOnlyList<TaskPaymentInput> Tasks);

public sealed record SetTierPayDto(
    string? Version,
    PayMode? Mode,
    decimal? MonthlySalary,
    DateOnly? TaskPayFrom,
    IReadOnlyList<PayRateInput> Rates,
    TaskPaymentDto? Payment);

public sealed record CreatePayslipDto(Guid TierId, string? Month, decimal AbsenceDays, decimal Bonus, decimal Deduction, string? Note);

public sealed record UpdatePayslipDto(string Version, decimal AbsenceDays, decimal Bonus, decimal Deduction, string? Note);

/// <summary>Prix unitaire d'un métier, en DZD.</summary>
public sealed record PayRateResponse(Guid TradeId, string TradeNameFr, string? TradeNameAr, MeasureUnit Unit, decimal UnitPrice);

/// <summary>Métier et unité d'un travail à payer qui n'a pas encore de prix.</summary>
public sealed record MissingRateResponse(Guid TradeId, string TradeNameFr, string? TradeNameAr, MeasureUnit Unit);

/// <summary>Réglage de paie d'une personne.</summary>
/// <param name="Mode"><c>null</c> : pas encore réglé.</param>
/// <param name="MonthlySalary">Salaire mensuel (paiement au mois).</param>
/// <param name="TaskPayFrom">Paiement à la tâche : tâches terminées à partir de cette date.</param>
/// <param name="MissingRates">Travaux de la personne, non payés, sans prix unitaire.</param>
/// <param name="Version">Absente tant que rien n'est réglé.</param>
public sealed record TierPayResponse(
    Guid TierId,
    string FullName,
    PayMode? Mode,
    decimal? MonthlySalary,
    DateOnly? TaskPayFrom,
    IReadOnlyList<PayRateResponse> Rates,
    IReadOnlyList<MissingRateResponse> MissingRates,
    string? Version);

/// <summary>Une part de tâche payée.</summary>
/// <param name="Progress">Avancement de la tâche à la saisie, en %.</param>
/// <param name="Percent">Part du salaire de la tâche sur cette fiche, en %.</param>
public sealed record PayslipLineResponse(
    Guid TaskId,
    string TaskNumber,
    Guid SiteId,
    string SiteName,
    string TradeNameFr,
    string? TradeNameAr,
    Quantity Quantity,
    decimal UnitPrice,
    int Progress,
    int Percent,
    decimal Amount,
    DateOnly? CompletedOn);

/// <summary>Un paiement (ou un paiement prévu) d'une part de tâche.</summary>
/// <param name="PaidOn"><c>null</c> : la fiche n'est pas encore payée.</param>
public sealed record TaskPaymentHistory(
    Guid PayslipId, string Month, int Progress, int Percent, decimal UnitPrice, decimal Amount, DateOnly? PaidOn, string? PaidByName);

/// <summary>La tâche sur la fiche du mois demandé.</summary>
public sealed record TaskOnPayslip(int Percent, decimal UnitPrice, decimal Amount);

/// <summary>Une tâche d'une personne vue par la paie.</summary>
/// <param name="PaidPercent">Part payée (fiches payées), en %.</param>
/// <param name="OtherPercent">Part portée par les autres fiches, payées ou non : elle ne peut plus être choisie.</param>
/// <param name="SuggestedUnitPrice">Prix de la fiche du mois, sinon du dernier paiement, sinon du réglage.</param>
/// <param name="OnPayslip">La tâche est déjà sur la fiche du mois.</param>
/// <param name="History">Paiements, du plus ancien au plus récent.</param>
public sealed record PayrollTaskResponse(
    Guid TaskId,
    string TaskNumber,
    Guid SiteId,
    string SiteName,
    WorkTaskZone Zone,
    Guid TradeId,
    string TradeNameFr,
    string? TradeNameAr,
    Quantity Quantity,
    WorkTaskStatus Status,
    int Progress,
    DateOnly? CompletedOn,
    int PaidPercent,
    bool IsPaid,
    int OtherPercent,
    decimal? SuggestedUnitPrice,
    TaskOnPayslip? OnPayslip,
    IReadOnlyList<TaskPaymentHistory> History);

/// <summary>Tâches d'une personne pour préparer la fiche d'un mois.</summary>
/// <param name="SlipVersion">Version de la fiche du mois ; absente s'il n'y en a pas.</param>
/// <param name="SlipIsPaid">La fiche du mois est payée : ses tâches ne changent plus.</param>
public sealed record PayrollTasksResponse(
    Guid TierId, string Month, string? SlipVersion, bool SlipIsPaid, IReadOnlyList<PayrollTaskResponse> Items);

/// <summary>Fiche de paie d'un mois.</summary>
/// <param name="Month">Mois payé (<c>AAAA-MM</c>).</param>
public sealed record PayslipResponse(
    Guid Id,
    Guid TierId,
    string FullName,
    string Month,
    PayMode Mode,
    decimal BaseSalary,
    decimal AbsenceDays,
    decimal AbsenceAmount,
    decimal TaskAmount,
    decimal Bonus,
    decimal Deduction,
    decimal NetAmount,
    string? Note,
    bool IsPaid,
    DateOnly? PaidOn,
    string? PaidByName,
    IReadOnlyList<PayslipLineResponse> Lines,
    string Version,
    DateTimeOffset CreatedAt,
    string? CreatedByName,
    DateTimeOffset? UpdatedAt,
    string? UpdatedByName);

/// <summary>Ouvrier (sans compte) ou utilisateur de l'application.</summary>
public enum PayrollPersonKind
{
    Worker,
    User,
}

/// <summary>Une personne dans la paie d'un mois.</summary>
/// <param name="PendingTaskCount">Tâches terminées jusqu'à la fin du mois et sur aucune fiche (paiement à la tâche).</param>
/// <param name="PendingAmount">Leur montant, pour celles qui ont un prix.</param>
/// <param name="MissingRateCount">Tâches en attente sans prix unitaire.</param>
/// <param name="AttendanceAbsenceDays">Jours d'absence pointés ce mois-ci (26 au plus) : ceux que reprend une nouvelle fiche au mois.</param>
/// <param name="CashAdvanceAmount">Avances payées par les caisses ce mois-ci (date de la dépense ; ni rejetées ni annulées). Lecture seule : rien n'est retenu sur la fiche.</param>
public sealed record PayrollRow(
    Guid TierId,
    PayrollPersonKind Kind,
    string FullName,
    bool IsActive,
    PayMode? Mode,
    decimal? MonthlySalary,
    int PendingTaskCount,
    decimal PendingAmount,
    int MissingRateCount,
    decimal CashAdvanceAmount,
    decimal AttendanceAbsenceDays,
    PayslipResponse? Payslip);

/// <summary>Paie d'un mois : totaux des fiches des personnes listées, en DZD.</summary>
/// <param name="UnpaidCount">Fiches non payées du mois, toutes personnes confondues (celles qu'une prime touche).</param>
public sealed record PayrollMonthResponse(
    string Month, decimal Total, decimal Paid, decimal Remaining, int UnpaidCount, IReadOnlyList<PayrollRow> Rows);

/// <summary>Pourquoi une personne n'a pas eu de fiche à la génération.</summary>
public enum PayrollSkipReason
{
    NoTask,
    MissingRate,
}

public sealed record PayrollSkipped(Guid TierId, string FullName, PayrollSkipReason Reason);

/// <summary>Résultat de « fiches pour tous ».</summary>
public sealed record PayrollGenerationResponse(int CreatedCount, IReadOnlyList<PayrollSkipped> Skipped);

/// <summary>Résultat de « prime pour tous ».</summary>
public sealed record PayrollBonusResponse(int UpdatedCount);

public interface IPayrollService
{
    /// <param name="month">Mois (<c>AAAA-MM</c>).</param>
    /// <param name="kind">Ouvriers ou utilisateurs seulement ; absent : tout le monde.</param>
    /// <param name="cancellationToken">Annulation.</param>
    Task<PayrollMonthResponse> MonthAsync(string? month, PayrollPersonKind? kind = null, CancellationToken cancellationToken = default);

    /// <summary>La paie d'un mois dans un classeur Excel.</summary>
    Task<PayrollExport> ExportAsync(string? month, PayrollPersonKind? kind = null, CancellationToken cancellationToken = default);

    Task<TierPayResponse> GetSettingsAsync(Guid tierId, CancellationToken cancellationToken = default);

    /// <summary>Tâches non annulées de la personne : toutes celles à payer, et les dernières payées.</summary>
    Task<PayrollTasksResponse> TasksAsync(Guid tierId, string? month, CancellationToken cancellationToken = default);

    Task<TierPayResponse> SetSettingsAsync(Guid tierId, SetTierPayDto dto, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<PayslipResponse>> HistoryAsync(Guid tierId, CancellationToken cancellationToken = default);

    Task<PayslipResponse> GetAsync(Guid payslipId, CancellationToken cancellationToken = default);

    /// <summary>Une fiche par personne et par mois : si elle existe, elle est renvoyée telle quelle.</summary>
    Task<PayslipResponse> CreateAsync(CreatePayslipDto dto, CancellationToken cancellationToken = default);

    /// <summary>Les tâches de la fiche ne changent pas.</summary>
    Task<PayslipResponse> UpdateAsync(Guid payslipId, UpdatePayslipDto dto, CancellationToken cancellationToken = default);

    Task<PayslipResponse> PayAsync(Guid payslipId, string version, DateOnly? paidOn, CancellationToken cancellationToken = default);

    /// <summary>Supprime une fiche non payée : ses tâches redeviennent à payer. Idempotent.</summary>
    Task DeleteAsync(Guid payslipId, CancellationToken cancellationToken = default);

    Task<PayrollGenerationResponse> GenerateAsync(string? month, CancellationToken cancellationToken = default);

    /// <summary>Prime ajoutée à toutes les fiches non payées du mois, une seule fois par <paramref name="operationId"/>.</summary>
    Task<PayrollBonusResponse> AddBonusAsync(string? month, decimal amount, Guid operationId, CancellationToken cancellationToken = default);
}

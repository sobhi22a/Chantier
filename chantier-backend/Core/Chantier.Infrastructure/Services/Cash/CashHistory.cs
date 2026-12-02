using Chantier.Core.DTOs.Cash;
using Chantier.Core.Entities.Cash;
using Chantier.Core.Materials;
using Chantier.Infrastructure.Persistence;

namespace Chantier.Infrastructure.Services.Cash;

/// <summary>Ajoute les lignes d'historique (A-8) au contexte : elles partent avec le <c>SaveChanges</c> de l'action, dans sa transaction.</summary>
internal static class CashHistory
{
    public static void Box(ApplicationDbContext db, CashBox box, CashEventType type, CashActionContext context, IReadOnlyList<FieldChange>? changes = null)
        => db.CashEvents.Add(CashEvent.Create(
            box.Id, CashSubjectType.Box, box.Id, type, context.Source, context.DeviceAt,
            toStatus: type is CashEventType.Created or CashEventType.Closed ? box.Status.ToString() : null, changes: changes));

    public static void Transfer(
        ApplicationDbContext db,
        CashTransfer transfer,
        CashEventType type,
        CashActionContext context,
        CashTransferStatus? from = null,
        string? reasonCode = null,
        string? reasonNote = null)
        => db.CashEvents.Add(CashEvent.Create(
            transfer.CashBoxId, CashSubjectType.Transfer, transfer.Id, type, context.Source, context.DeviceAt,
            from?.ToString(), transfer.Status.ToString(), reasonCode, reasonNote));

    public static void Expense(
        ApplicationDbContext db,
        CashExpense expense,
        CashEventType type,
        CashActionContext context,
        CashExpenseStatus? from = null,
        string? reasonCode = null,
        string? reasonNote = null,
        IReadOnlyList<FieldChange>? changes = null)
        => db.CashEvents.Add(CashEvent.Create(
            expense.CashBoxId, CashSubjectType.Expense, expense.Id, type, context.Source, context.DeviceAt,
            from?.ToString(), expense.Status.ToString(), reasonCode, reasonNote, changes));
}

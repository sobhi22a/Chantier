using Chantier.Core.Cash;
using Chantier.Core.DTOs.Cash;
using Chantier.Core.Entities.Cash;
using Chantier.Core.Entities.Common;
using Chantier.Core.Exceptions;
using Chantier.Core.Identity;
using Chantier.Core.Paging;
using Chantier.Core.Validation;
using Chantier.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;

namespace Chantier.Infrastructure.Services.Cash;

/// <summary>
/// Controle des depenses par la direction (US-CAI-009). Jamais sur sa propre caisse (<c>AUTO_CONTROLE_INTERDIT</c>). Chaque action est faite sous le
/// verrou de la caisse : depense, historique et totaux s'ecrivent ensemble, tout ou rien. Un etat deja atteint est un double appui, sans effet (la
/// version n'est alors pas comparee). Un rejet ne retire pas l'argent du solde : le montant y revient, le chef en reste redevable.
/// </summary>
public sealed class CashControlService(
    ApplicationDbContext db,
    CashAccess access,
    CashBoxRecalculator recalculator,
    CashProjector projector,
    IOptions<CashOptions> options,
    TimeProvider time) : ICashControlService
{
    private static readonly string[] Sorts = ["date", "-date", "-amount"];

    public async Task<PagedResult<CashExpenseResponse>> ListAsync(CashControlQuery query, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(Permissions.CashExpensesControl, cancellationToken);

        var errors = new ErrorCollector();
        var status = CashExpenseStatus.Submitted;
        if (!string.IsNullOrWhiteSpace(query.Status) && !Enum.TryParse(query.Status, ignoreCase: true, out status))
        {
            errors.Add("status", "Ce statut n'existe pas.");
        }

        if (query.Page < 1 || query.PageSize is < 1 or > PagingRules.MaxPageSize)
        {
            errors.Add("page", $"La page commence à 1 et la taille est comprise entre 1 et {PagingRules.MaxPageSize}.");
        }

        var sort = string.IsNullOrWhiteSpace(query.Sort) ? "date" : query.Sort;
        if (!Sorts.Contains(sort, StringComparer.Ordinal))
        {
            errors.Add("sort", "Tri inconnu.");
        }

        if (query.From is { } from && query.To is { } to && from > to)
        {
            errors.Add("from", "La date de début est après la date de fin.");
        }

        errors.ThrowIfAny();

        var userId = access.UserId;
        var boxes = (await access.VisibleBoxesAsync(cancellationToken)).Where(box => box.HolderUserId != userId);
        var expenses = db.CashExpenses.AsNoTracking()
            .Where(expense => expense.Status == status && boxes.Any(box => box.Id == expense.CashBoxId));

        if (query.HolderUserId is { } holder)
        {
            expenses = expenses.Where(expense => db.CashBoxes.Any(box => box.Id == expense.CashBoxId && box.HolderUserId == holder));
        }

        if (query.SiteId is { } siteId)
        {
            expenses = expenses.Where(expense => expense.SiteId == siteId);
        }

        if (query.CategoryId is { } categoryId)
        {
            expenses = expenses.Where(expense => expense.CategoryId == categoryId);
        }

        if (query.From is { } since)
        {
            expenses = expenses.Where(expense => expense.Date >= since);
        }

        if (query.To is { } until)
        {
            expenses = expenses.Where(expense => expense.Date <= until);
        }

        var total = await expenses.CountAsync(cancellationToken);
        var ordered = sort switch
        {
            "-date" => expenses.OrderByDescending(expense => expense.Date).ThenByDescending(expense => expense.CreatedAt).ThenBy(expense => expense.Number),
            "-amount" => expenses.OrderByDescending(expense => expense.Amount).ThenBy(expense => expense.Date).ThenBy(expense => expense.Number),
            _ => expenses.OrderBy(expense => expense.Date).ThenBy(expense => expense.CreatedAt).ThenBy(expense => expense.Number),
        };
        var page = await ordered
            .Skip((int)Math.Min((long)(query.Page - 1) * query.PageSize, int.MaxValue))
            .Take(query.PageSize)
            .ToListAsync(cancellationToken);

        return new PagedResult<CashExpenseResponse>(await projector.ExpensesAsync(page, cancellationToken), query.Page, query.PageSize, total);
    }

    public async Task<CashExpenseResult> ApproveAsync(
        Guid boxId, Guid expenseId, string? version, CashActionContext? context = null, CancellationToken cancellationToken = default)
    {
        context ??= CashActionContext.Api;
        await access.RequireAsync(Permissions.CashExpensesControl, cancellationToken);
        var parsed = ParseVersion(version);

        await ReviewAsync(
            boxId, expenseId, parsed, CashExpenseStatus.Approved, CashEventType.Approved, reasonCode: null, reasonNote: null, context,
            (expense, at) => expense.Approve(access.UserId, at), cancellationToken);
        return await ResultAsync(boxId, expenseId, cancellationToken);
    }

    public async Task<CashExpenseResult> RequestInfoAsync(
        Guid boxId, Guid expenseId, CashReviewDto dto, CashActionContext? context = null, CancellationToken cancellationToken = default)
    {
        context ??= CashActionContext.Api;
        await access.RequireAsync(Permissions.CashExpensesControl, cancellationToken);

        var errors = new ErrorCollector();
        var parsed = ParseVersion(dto.Version);
        var note = CashRules.CheckRequiredText(dto.ReasonNote, CashRules.NoteMaxLength, "reasonNote", errors);
        errors.ThrowIfAny();

        await ReviewAsync(
            boxId, expenseId, parsed, CashExpenseStatus.NeedsInfo, CashEventType.InfoRequested, reasonCode: null, note, context,
            (expense, at) => expense.RequestInfo(note, access.UserId, at), cancellationToken);
        return await ResultAsync(boxId, expenseId, cancellationToken);
    }

    public async Task<CashExpenseResult> RejectAsync(
        Guid boxId, Guid expenseId, CashReviewDto dto, CashActionContext? context = null, CancellationToken cancellationToken = default)
    {
        context ??= CashActionContext.Api;
        await access.RequireAsync(Permissions.CashExpensesControl, cancellationToken);

        var errors = new ErrorCollector();
        var parsed = ParseVersion(dto.Version);
        var note = CashRules.CheckText(dto.ReasonNote, CashRules.NoteMaxLength, "reasonNote", errors);
        var reason = CashRules.CheckReason(dto.ReasonCode, options.Value.Reasons.ExpenseRejection, note, "reasonCode", "reasonNote", errors);
        errors.ThrowIfAny();

        await ReviewAsync(
            boxId, expenseId, parsed, CashExpenseStatus.Rejected, CashEventType.Rejected, reason, note, context,
            (expense, at) => expense.Reject(reason, note, access.UserId, at), cancellationToken);
        return await ResultAsync(boxId, expenseId, cancellationToken);
    }

    public async Task<CashExpenseResult> UndoReviewAsync(
        Guid boxId, Guid expenseId, CashReviewDto dto, CashActionContext? context = null, CancellationToken cancellationToken = default)
    {
        context ??= CashActionContext.Api;
        await access.RequireAsync(Permissions.CashExpensesControl, cancellationToken);

        var errors = new ErrorCollector();
        var parsed = ParseVersion(dto.Version);
        var note = CashRules.CheckRequiredText(dto.ReasonNote, CashRules.NoteMaxLength, "reasonNote", errors);
        errors.ThrowIfAny();

        await ReviewAsync(
            boxId, expenseId, parsed, CashExpenseStatus.Submitted, CashEventType.ReviewUndone, reasonCode: null, note, context,
            (expense, _) => expense.UndoReview(), cancellationToken);
        return await ResultAsync(boxId, expenseId, cancellationToken);
    }

    public async Task<CashBatchResponse> ApproveBatchAsync(
        IReadOnlyList<CashBatchItemDto> items, CashActionContext? context = null, CancellationToken cancellationToken = default)
    {
        context ??= CashActionContext.Api;
        await access.RequireAsync(Permissions.CashExpensesControl, cancellationToken);

        var errors = new ErrorCollector();
        if (items.Count is < 1 or > 50)
        {
            errors.Add("items", "Un lot compte de 1 à 50 dépenses.");
        }

        if (items.Any(item => item.ExpenseId is null || item.ExpenseId == Guid.Empty))
        {
            errors.Add("items", "Chaque dépense du lot doit être identifiée.");
        }

        errors.ThrowIfAny();

        // Une transaction par depense : le refus de l'une (version perimee, caisse propre...) n'empeche pas les autres.
        var results = new List<CashBatchItemResult>();
        foreach (var item in items.DistinctBy(item => item.ExpenseId))
        {
            var expenseId = item.ExpenseId!.Value;
            try
            {
                var parsed = ParseVersion(item.Version);
                var boxId = await db.CashExpenses.AsNoTracking()
                    .Where(expense => expense.Id == expenseId)
                    .Select(expense => (Guid?)expense.CashBoxId)
                    .FirstOrDefaultAsync(cancellationToken) ?? throw new NotFoundException();
                var changed = await ReviewAsync(
                    boxId, expenseId, parsed, CashExpenseStatus.Approved, CashEventType.Approved, reasonCode: null, reasonNote: null, context,
                    (expense, at) => expense.Approve(access.UserId, at), cancellationToken);
                results.Add(new CashBatchItemResult(expenseId, changed ? "applied" : "duplicate", null));
            }
            catch (DomainException exception)
            {
                results.Add(new CashBatchItemResult(expenseId, "rejected", exception.Code));
            }
        }

        return new CashBatchResponse(results);
    }

    /// <summary>
    /// Transition de controle sous le verrou de la caisse. Renvoie <c>false</c> si l'etat vise etait deja atteint (double appui : ni version ni etat
    /// ne sont alors compares). Ordre des controles : droit et caisse, etat vise, caisse ouverte, version, puis transition (<c>TRANSITION_INTERDITE</c>).
    /// </summary>
    private async Task<bool> ReviewAsync(
        Guid boxId,
        Guid expenseId,
        ulong version,
        CashExpenseStatus target,
        CashEventType eventType,
        string? reasonCode,
        string? reasonNote,
        CashActionContext context,
        Func<CashExpense, DateTimeOffset, bool> transition,
        CancellationToken cancellationToken)
        => await CashWrites.RunAsync(db, async () =>
        {
            await AppLocks.AcquireAsync(db, CashLocks.Box(boxId), cancellationToken);
            var box = await access.ControlledBoxAsync(boxId, cancellationToken);
            var expense = await db.CashExpenses.FirstOrDefaultAsync(
                    candidate => candidate.Id == expenseId && candidate.CashBoxId == boxId, cancellationToken)
                ?? throw new NotFoundException();

            if (expense.Status == target)
            {
                return false;
            }

            box.EnsureOpen();
            if (expense.RowVersion != version)
            {
                throw new ConflictException(await projector.ExpenseDetailAsync(expense, cancellationToken));
            }

            var from = expense.Status;
            transition(expense, time.GetUtcNow());
            CashHistory.Expense(db, expense, eventType, context, from, reasonCode, reasonNote);
            await db.SaveChangesAsync(cancellationToken);

            await recalculator.RecomputeAsync(box, cancellationToken);
            await db.SaveChangesAsync(cancellationToken);
            return true;
        }, cancellationToken);

    private static ulong ParseVersion(string? version)
        => BasicEntity.TryParseVersion(version, out var parsed) ? parsed : throw new Core.Exceptions.ValidationException("version", "La version est invalide.");

    private async Task<CashExpenseResult> ResultAsync(Guid boxId, Guid expenseId, CancellationToken cancellationToken)
    {
        var expense = await db.CashExpenses.AsNoTracking().FirstAsync(candidate => candidate.Id == expenseId, cancellationToken);
        var box = await db.CashBoxes.AsNoTracking().FirstAsync(candidate => candidate.Id == boxId, cancellationToken);
        return new CashExpenseResult(
            await projector.ExpenseDetailAsync(expense, cancellationToken), [await projector.BoxAsync(box, cancellationToken)]);
    }
}

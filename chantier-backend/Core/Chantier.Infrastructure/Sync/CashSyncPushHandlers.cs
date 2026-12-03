using System.Globalization;
using System.Text.Json;
using Chantier.Core.Abstractions;
using Chantier.Core.Cash;
using Chantier.Core.DTOs.Cash;
using Chantier.Core.Entities.Cash;
using Chantier.Core.Entities.Sync;
using Chantier.Core.Exceptions;
using Chantier.Core.Identity;
using Chantier.Core.Sync;
using Chantier.Core.Validation;
using Chantier.Infrastructure.Persistence;
using Chantier.Infrastructure.Services.Cash;
using Chantier.Infrastructure.Services.Materials;
using Microsoft.EntityFrameworkCore;

namespace Chantier.Infrastructure.Sync;

/// <summary>Outils communs aux handlers de push de la caisse (ADR 0026) : lecture du chantier d'une caisse, formes reduites pour la direction.</summary>
internal static class CashSyncPush
{
    /// <summary>Chantier d'une caisse, ou <c>null</c> si elle n'existe pas : sert a verifier que <c>operation.SiteId</c> correspond bien à elle.</summary>
    public static Task<Guid?> SiteOfBoxAsync(ApplicationDbContext db, Guid boxId, CancellationToken cancellationToken)
        => db.CashBoxes.AsNoTracking().Where(box => box.Id == boxId).Select(box => (Guid?)box.SiteId).FirstOrDefaultAsync(cancellationToken);

    /// <summary><c>operation.SiteId</c> doit etre le chantier de la caisse visee : sinon, meme refus qu'une caisse inconnue (aucune fuite).</summary>
    public static async Task<Guid> RequireMatchingSiteAsync(ApplicationDbContext db, SyncOperation operation, Guid boxId, CancellationToken cancellationToken)
    {
        var siteId = operation.SiteId is { } id && id != Guid.Empty ? id : throw new Core.Exceptions.ValidationException("siteId", "Le chantier est obligatoire.");
        if (await SiteOfBoxAsync(db, boxId, cancellationToken) != siteId)
        {
            throw new NotFoundException();
        }

        return siteId;
    }

    public static Guid RequireCashBoxId(JsonElement payload)
        => payload.TryGetProperty("cashBoxId", out var value) && value.ValueKind == JsonValueKind.String && Guid.TryParse(value.GetString(), out var id)
            ? id
            : throw new Core.Exceptions.ValidationException("cashBoxId", "La caisse visée est obligatoire.");

    /// <summary>Forme reduite d'une caisse pour la direction (aucun montant) : jamais de nouvel appel a la base, on repart de la reponse pleine.</summary>
    public static CashBoxOverviewSyncData Overview(CashBoxResponse box) => new(
        box.Id, box.Number, box.SiteId, box.SiteCode, box.SiteName, box.SiteNameAr, box.HolderUserId, box.HolderName, box.Status, box.Version);

    public static IReadOnlyList<object> BoxesFor(IReadOnlyList<CashBoxResponse> boxes, bool asDirection)
        => asDirection ? boxes.Select(Overview).ToList() : boxes;

    /// <summary>Forme de synchronisation d'une depense (contrat §7) : sans la marque « Doublon possible » (le detail herite ne garde que les champs de base, STJ serialise selon le type declare).</summary>
    public static CashExpenseResponse SyncShape(CashExpenseResponse expense)
        => expense.Marks.Contains(CashExpenseMark.PossibleDuplicate)
            ? expense with { Marks = expense.Marks.Where(mark => mark != CashExpenseMark.PossibleDuplicate).ToList() }
            : expense;

    public static DateTimeOffset? ReadClientCreatedAt(JsonElement payload)
        => payload.TryGetProperty("clientCreatedAt", out var value) && value.ValueKind == JsonValueKind.String && value.TryGetDateTimeOffset(out var at) ? at : null;

    public static DateOnly? ParseDate(string? text, string field, ErrorCollector errors, bool required = false)
    {
        if (text is null)
        {
            if (required)
            {
                errors.AddInvalidDate(field, "La date est incomplète ou impossible.");
            }

            return null;
        }

        if (DateOnly.TryParseExact(text, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out var date))
        {
            return date;
        }

        errors.AddInvalidDate(field, "La date est incomplète ou impossible.");
        return null;
    }

    public static Core.Exceptions.ValidationException InvalidPayload() => new("payload", "Le contenu de l'opération est invalide.");

    public static CashActionContext SyncContext(DateTimeOffset? clientCreatedAt) => new(CashEventSource.Sync, clientCreatedAt);

    public static T ReadPayload<T>(SyncOperation operation)
        where T : class
    {
        try
        {
            return operation.Payload?.Deserialize<T>(SyncJson.Options) ?? throw InvalidPayload();
        }
        catch (JsonException)
        {
            // Pas d'echo de la valeur recue.
            throw InvalidPayload();
        }
    }
}

/// <summary>
/// Operations <c>cashExpense</c> du telephone (titulaire seulement, ADR 0026) : <c>create</c> (idempotente par <c>clientId</c>, via le service),
/// <c>update</c> (comparaison a trois valeurs, tout ou rien, ADR 0011) et <c>transition</c> (<c>cancel</c>, <c>resubmit</c>, <c>move</c>). Aucune regle
/// n'est ecrite ici : tout passe par <see cref="ICashExpenseService"/> (droits par <see cref="CashAccess"/>, verrou, recalcul, historique).
/// </summary>
public sealed class CashExpenseSyncPushHandler(
    ICurrentUser currentUser,
    ICashExpenseService expenses,
    CashProjector projector,
    SyncOperationLogService journal,
    ApplicationDbContext db) : ISyncPushHandler
{
    private static readonly string[] StateConflictCodes = [ErrorCodes.TransitionInterdite, ErrorCodes.CaisseCloturee];

    public string Entity => SyncEntities.CashExpense;

    public Task<SyncPushResult> HandleAsync(SyncOperation operation, CancellationToken cancellationToken = default) => operation.Operation switch
    {
        SyncOperations.Create => CreateAsync(operation, cancellationToken),
        SyncOperations.Update => LoggedAsync(operation, (boxId, scope) => UpdateAsync(operation, boxId, scope, cancellationToken), cancellationToken),
        SyncOperations.Transition => LoggedAsync(operation, (boxId, scope) => TransitionAsync(operation, boxId, scope, cancellationToken), cancellationToken),
        _ => Task.FromResult(SyncPushResult.Rejected(operation.ClientId, ErrorCodes.EntiteNonSynchronisable)),
    };

    // --- create ---

    private async Task<SyncPushResult> CreateAsync(SyncOperation operation, CancellationToken cancellationToken)
    {
        var payload = operation.Payload is { ValueKind: JsonValueKind.Object } element ? element : throw CashSyncPush.InvalidPayload();
        var boxId = CashSyncPush.RequireCashBoxId(payload);
        await CashSyncPush.RequireMatchingSiteAsync(db, operation, boxId, cancellationToken);

        var body = CashSyncPush.ReadPayload<CreatePayload>(operation);
        var errors = new ErrorCollector();
        var date = CashSyncPush.ParseDate(body.Date, "date", errors, required: true);
        errors.ThrowIfAny();
        var fields = new CashExpenseFields(body.Amount, date, body.CategoryId, body.TierId, body.BeneficiaryName, body.Note, body.NoProofReasonCode, body.WithPhoto);

        try
        {
            var created = await expenses.CreateAsync(boxId, new CreateCashExpenseDto(operation.ClientId, body.ClientCreatedAt, fields), CashSyncPush.SyncContext(body.ClientCreatedAt), cancellationToken);
            var data = ToResource(created.Result, asDirection: false);
            return created.Created ? SyncPushResult.Applied(operation.ClientId, data) : SyncPushResult.Duplicate(operation.ClientId, data);
        }
        catch (DomainException exception)
        {
            db.ChangeTracker.Clear();
            return SyncPushResult.Rejected(operation.ClientId, exception.Code, (exception as Core.Exceptions.ValidationException)?.Errors);
        }
    }

    // --- update et transition : journal d'operations (ADR 0011, meme modele que les demandes et livraisons) ---

    private sealed record OperationOutcome(SyncPushResult Result, Guid? ExpenseId);

    private sealed class OperationScope
    {
        public Guid? ExpenseId { get; set; }

        public Guid BoxId { get; set; }
    }

    private async Task<SyncPushResult> LoggedAsync(SyncOperation operation, Func<Guid, OperationScope, Task<OperationOutcome>> action, CancellationToken cancellationToken)
    {
        if (await journal.FindAsync(operation.ClientId, cancellationToken) is { } known)
        {
            return await ReplayAsync(known, operation, cancellationToken);
        }

        var payload = operation.Payload is { ValueKind: JsonValueKind.Object } element ? element : throw CashSyncPush.InvalidPayload();
        var boxId = CashSyncPush.RequireCashBoxId(payload);
        var siteId = await CashSyncPush.RequireMatchingSiteAsync(db, operation, boxId, cancellationToken);

        try
        {
            return await DbTransactions.RunAsync(db, async () =>
            {
                var scope = new OperationScope { BoxId = boxId };
                var outcome = await ExecuteAsync(operation, boxId, scope, action, cancellationToken);

                var result = outcome.Result;
                var stored = result.Status == SyncStatuses.Duplicate ? SyncOperationLog.OutcomeApplied : result.Status;
                journal.Add(operation with { SiteId = siteId }, stored, result.Code, outcome.ExpenseId, result.ConflictFields);
                await db.SaveChangesAsync(cancellationToken);
                return result;
            }, cancellationToken);
        }
        catch (DbUpdateException exception) when (exception.IsUniqueViolation())
        {
            db.ChangeTracker.Clear();
            if (await journal.FindAsync(operation.ClientId, cancellationToken) is { } winner)
            {
                return await ReplayAsync(winner, operation, cancellationToken);
            }

            throw;
        }
    }

    private async Task<OperationOutcome> ExecuteAsync(
        SyncOperation operation, Guid boxId, OperationScope scope, Func<Guid, OperationScope, Task<OperationOutcome>> action, CancellationToken cancellationToken)
    {
        try
        {
            return await action(boxId, scope);
        }
        catch (ConflictException exception)
        {
            db.ChangeTracker.Clear();
            var current = exception.Current as CashSyncResource;
            return new OperationOutcome(SyncPushResult.Conflict(operation.ClientId, current, exception.Code, exception.Fields), scope.ExpenseId);
        }
        catch (DomainRuleException exception) when (StateConflictCodes.Contains(exception.Code))
        {
            db.ChangeTracker.Clear();
            var current = scope.ExpenseId is { } expenseId ? await CurrentResourceAsync(boxId, expenseId, cancellationToken) : null;
            return new OperationOutcome(SyncPushResult.Conflict(operation.ClientId, current, exception.Code), scope.ExpenseId);
        }
        catch (DomainException exception)
        {
            db.ChangeTracker.Clear();
            return new OperationOutcome(
                SyncPushResult.Rejected(operation.ClientId, exception.Code, (exception as Core.Exceptions.ValidationException)?.Errors), scope.ExpenseId);
        }
    }

    private async Task<SyncPushResult> ReplayAsync(SyncOperationLog log, SyncOperation operation, CancellationToken cancellationToken)
    {
        if (log.UserId != currentUser.Id)
        {
            return SyncPushResult.Rejected(operation.ClientId, ErrorCodes.Validation, new Dictionary<string, string[]> { ["clientId"] = ["L'identifiant client est déjà utilisé."] });
        }

        if (log.Outcome == SyncOperationLog.OutcomeRejected || log.SiteId is null || log.ResourceId is not { } expenseId)
        {
            return SyncPushResult.Rejected(operation.ClientId, log.Code ?? ErrorCodes.Validation);
        }

        var boxId = CashSyncPush.RequireCashBoxId(operation.Payload is { ValueKind: JsonValueKind.Object } element ? element : throw CashSyncPush.InvalidPayload());
        var data = await CurrentResourceAsync(boxId, expenseId, cancellationToken);

        return log.Outcome == SyncOperationLog.OutcomeConflict
            ? SyncPushResult.Conflict(operation.ClientId, data, log.Code, log.ConflictFields?.Split(',', StringSplitOptions.RemoveEmptyEntries))
            : SyncPushResult.Duplicate(operation.ClientId, data);
    }

    // --- update ---

    private async Task<OperationOutcome> UpdateAsync(SyncOperation operation, Guid boxId, OperationScope scope, CancellationToken cancellationToken)
    {
        var payload = operation.Payload is { ValueKind: JsonValueKind.Object } element ? element : throw CashSyncPush.InvalidPayload();
        var expenseId = await ResolveExpenseAsync(boxId, payload, cancellationToken);
        scope.ExpenseId = expenseId;

        if (!payload.TryGetProperty("changes", out var changesElement) || !payload.TryGetProperty("base", out var baseElement))
        {
            throw new Core.Exceptions.ValidationException("changes", "Les modifications et leurs valeurs de départ sont obligatoires.");
        }

        var changes = ParseChanges(changesElement, "changes");
        var baseValues = ParseChanges(baseElement, "base");

        var current = await db.CashExpenses.AsNoTracking().FirstOrDefaultAsync(expense => expense.Id == expenseId && expense.CashBoxId == boxId, cancellationToken)
            ?? throw new NotFoundException();

        var merge = Core.Sync.FieldMergeEvaluator.Evaluate(CashExpenseCanonical.Of(current), CashExpenseCanonical.Of(baseValues), CashExpenseCanonical.Of(changes));
        if (merge.HasConflict)
        {
            throw new ConflictException(await CurrentResourceAsync(boxId, expenseId, cancellationToken), ErrorCodes.ConflitVersion) { Fields = merge.Conflicts };
        }

        var merged = changes.ApplyTo(current);
        var result = await expenses.UpdateAsync(
            boxId, expenseId, new UpdateCashExpenseDto(current.Version, merged), CashSyncPush.SyncContext(CashSyncPush.ReadClientCreatedAt(payload)), cancellationToken);
        return new OperationOutcome(SyncPushResult.Applied(operation.ClientId, ToResource(result, asDirection: false)), expenseId);
    }

    private static CashExpenseChanges ParseChanges(JsonElement element, string section)
    {
        if (element.ValueKind != JsonValueKind.Object)
        {
            throw new Core.Exceptions.ValidationException(section, "Un objet est attendu.");
        }

        var errors = new ErrorCollector();
        decimal? amount = null;
        DateOnly? date = null;
        Guid? categoryId = null;
        Guid? tierId = null;
        var clearTier = false;
        string? beneficiary = null;
        var clearBeneficiary = false;
        string? note = null;
        var clearNote = false;
        string? reason = null;
        var clearReason = false;

        foreach (var property in element.EnumerateObject())
        {
            var path = $"{section}.{property.Name}";
            var value = property.Value;
            switch (property.Name)
            {
                case CashExpenseFieldNames.Amount when value.ValueKind == JsonValueKind.Number && value.TryGetDecimal(out var parsedAmount):
                    amount = parsedAmount;
                    break;

                case CashExpenseFieldNames.Date:
                    date = CashSyncPush.ParseDate(value.ValueKind == JsonValueKind.String ? value.GetString() : null, path, errors, required: true);
                    break;

                case CashExpenseFieldNames.CategoryId when value.ValueKind == JsonValueKind.String && Guid.TryParse(value.GetString(), out var parsedCategory):
                    categoryId = parsedCategory;
                    break;

                case CashExpenseFieldNames.TierId when value.ValueKind == JsonValueKind.Null:
                    clearTier = true;
                    break;

                case CashExpenseFieldNames.TierId when value.ValueKind == JsonValueKind.String && Guid.TryParse(value.GetString(), out var parsedTier):
                    tierId = parsedTier;
                    break;

                case CashExpenseFieldNames.BeneficiaryName when value.ValueKind == JsonValueKind.Null:
                    clearBeneficiary = true;
                    break;

                case CashExpenseFieldNames.BeneficiaryName when value.ValueKind == JsonValueKind.String:
                    beneficiary = value.GetString();
                    break;

                case CashExpenseFieldNames.Note when value.ValueKind == JsonValueKind.Null:
                    clearNote = true;
                    break;

                case CashExpenseFieldNames.Note when value.ValueKind == JsonValueKind.String:
                    note = value.GetString();
                    break;

                case CashExpenseFieldNames.NoProofReasonCode when value.ValueKind == JsonValueKind.Null:
                    clearReason = true;
                    break;

                case CashExpenseFieldNames.NoProofReasonCode when value.ValueKind == JsonValueKind.String:
                    reason = value.GetString();
                    break;

                case "withPhoto":
                    break;

                default:
                    errors.Add(path, "Ce champ ne se modifie pas.");
                    break;
            }
        }

        errors.ThrowIfAny();
        var withPhoto = element.TryGetProperty("withPhoto", out var photoFlag) && photoFlag.ValueKind == JsonValueKind.True ? true
            : element.TryGetProperty("withPhoto", out var photoFlagFalse) && photoFlagFalse.ValueKind == JsonValueKind.False ? false : (bool?)null;

        return new CashExpenseChanges(amount, date, categoryId, tierId, clearTier, beneficiary, clearBeneficiary, note, clearNote, reason, clearReason, withPhoto);
    }

    // --- transition ---

    private async Task<OperationOutcome> TransitionAsync(SyncOperation operation, Guid boxId, OperationScope scope, CancellationToken cancellationToken)
    {
        var payload = operation.Payload is { ValueKind: JsonValueKind.Object } element ? element : throw CashSyncPush.InvalidPayload();
        var body = CashSyncPush.ReadPayload<TransitionPayload>(operation);
        var expenseId = await ResolveExpenseAsync(boxId, payload, cancellationToken);
        scope.ExpenseId = expenseId;
        var context = CashSyncPush.SyncContext(body.ClientCreatedAt);

        switch (body.Action)
        {
            case "cancel":
                var cancelled = await expenses.CancelAsync(boxId, expenseId, new CancelCashExpenseDto(body.ReasonCode, body.ReasonNote), context, cancellationToken);
                return new OperationOutcome(SyncPushResult.Applied(operation.ClientId, ToResource(cancelled, asDirection: false)), expenseId);

            case "resubmit":
                var resubmitted = await expenses.ResubmitAsync(boxId, expenseId, body.Reply, context, cancellationToken);
                return new OperationOutcome(SyncPushResult.Applied(operation.ClientId, ToResource(resubmitted, asDirection: false)), expenseId);

            case "move":
                if (body.TargetCashBoxId is null || body.NewExpenseClientId is null)
                {
                    throw new Core.Exceptions.ValidationException("targetCashBoxId", "La caisse de destination et l'identifiant de la nouvelle dépense sont obligatoires.");
                }

                var moved = await expenses.MoveAsync(
                    boxId, expenseId, new MoveCashExpenseDto(body.TargetCashBoxId, body.NewExpenseClientId, body.TierId), context, cancellationToken);
                var original = await expenses.GetAsync(boxId, expenseId, cancellationToken);
                var data = ToResource(moved.Result, asDirection: false, original);
                return new OperationOutcome(
                    moved.Created ? SyncPushResult.Applied(operation.ClientId, data) : SyncPushResult.Duplicate(operation.ClientId, data), expenseId);

            default:
                throw new Core.Exceptions.ValidationException("action", "L'action est inconnue (cancel, resubmit ou move).");
        }
    }

    // --- outils ---

    private async Task<Guid> ResolveExpenseAsync(Guid boxId, JsonElement payload, CancellationToken cancellationToken)
    {
        if (payload.TryGetProperty("expenseId", out var id) && id.ValueKind == JsonValueKind.String && Guid.TryParse(id.GetString(), out var expenseId))
        {
            return expenseId;
        }

        if (payload.TryGetProperty("expenseClientId", out var clientId) && clientId.ValueKind == JsonValueKind.String && Guid.TryParse(clientId.GetString(), out var expenseClientId))
        {
            return await db.CashExpenses.AsNoTracking()
                    .Where(expense => expense.CashBoxId == boxId && expense.ClientId == expenseClientId)
                    .Select(expense => (Guid?)expense.Id)
                    .FirstOrDefaultAsync(cancellationToken)
                ?? throw new NotFoundException();
        }

        throw new Core.Exceptions.ValidationException("expenseId", "La dépense visée est obligatoire (expenseId ou expenseClientId).");
    }

    /// <summary>
    /// Etat courant d'une depense, pour un renvoi ou un conflit. Un deplacement passe (<c>move</c>) n'est pas rejoue : <c>expense</c> redevient la
    /// nouvelle depense et <c>previousExpense</c> l'originale (cancelled), comme a la premiere execution.
    /// </summary>
    private async Task<CashSyncResource> CurrentResourceAsync(Guid boxId, Guid expenseId, CancellationToken cancellationToken)
    {
        var original = await expenses.GetAsync(boxId, expenseId, cancellationToken);
        if (original.MovedTo is not { } to)
        {
            return ToResource(new CashExpenseResult(original, [await BoxAsync(boxId, cancellationToken)]), asDirection: false);
        }

        var created = await expenses.GetAsync(to.CashBoxId, to.ExpenseId, cancellationToken);
        var boxes = new[] { await BoxAsync(boxId, cancellationToken), await BoxAsync(to.CashBoxId, cancellationToken) };
        return new CashSyncResource(CashSyncPush.SyncShape(created), CashSyncPush.SyncShape(original), null, CashSyncPush.BoxesFor(boxes, asDirection: false));
    }

    private async Task<CashBoxResponse> BoxAsync(Guid boxId, CancellationToken cancellationToken)
        => await projector.BoxAsync(await db.CashBoxes.AsNoTracking().FirstAsync(box => box.Id == boxId, cancellationToken), cancellationToken);

    private static CashSyncResource ToResource(CashExpenseResult result, bool asDirection, CashExpenseResponse? previous = null) => new(
        CashSyncPush.SyncShape(result.Expense), previous is null ? null : CashSyncPush.SyncShape(previous), null, CashSyncPush.BoxesFor(result.CashBoxes, asDirection));

    private sealed record CreatePayload(
        DateTimeOffset? ClientCreatedAt, decimal? Amount, string? Date, Guid? CategoryId, Guid? TierId, string? BeneficiaryName, string? Note,
        string? NoProofReasonCode, bool WithPhoto);

    private sealed record TransitionPayload(
        DateTimeOffset? ClientCreatedAt, string? Action, string? ReasonCode, string? ReasonNote, string? Reply, Guid? TargetCashBoxId, Guid? NewExpenseClientId, Guid? TierId);
}

/// <summary>
/// Operations <c>cashTransfer</c> du telephone (ADR 0026) : <c>create</c> (<c>Funding</c> par la direction, <c>Return</c> par le titulaire) et
/// <c>transition</c> (confirmation ou contestation d'une alimentation par le titulaire ; annulation d'une restitution par le titulaire). Toute
/// autre combinaison est refusee. Tout passe par <see cref="ICashFundingService"/> et <see cref="ICashReturnService"/>.
/// </summary>
public sealed class CashTransferSyncPushHandler(
    ICurrentUser currentUser,
    ICashFundingService fundings,
    ICashReturnService returns,
    CashProjector projector,
    SyncOperationLogService journal,
    ApplicationDbContext db) : ISyncPushHandler
{
    public string Entity => SyncEntities.CashTransfer;

    public Task<SyncPushResult> HandleAsync(SyncOperation operation, CancellationToken cancellationToken = default) => operation.Operation switch
    {
        SyncOperations.Create => CreateAsync(operation, cancellationToken),
        SyncOperations.Transition => LoggedAsync(operation, cancellationToken),
        _ => Task.FromResult(SyncPushResult.Rejected(operation.ClientId, ErrorCodes.EntiteNonSynchronisable)),
    };

    // --- create ---

    private async Task<SyncPushResult> CreateAsync(SyncOperation operation, CancellationToken cancellationToken)
    {
        var payload = operation.Payload is { ValueKind: JsonValueKind.Object } element ? element : throw CashSyncPush.InvalidPayload();
        var boxId = CashSyncPush.RequireCashBoxId(payload);
        await CashSyncPush.RequireMatchingSiteAsync(db, operation, boxId, cancellationToken);

        var body = CashSyncPush.ReadPayload<CreatePayload>(operation);
        var errors = new ErrorCollector();
        var date = CashSyncPush.ParseDate(body.Date, "date", errors, required: true);
        errors.ThrowIfAny();

        var fields = new CashTransferFields(body.Amount, date, body.PaymentMode, body.Reference, body.Note);

        try
        {
            if (body.Kind == CashTransferKind.Funding)
            {
                var created = await fundings.AddAsync(boxId, new CreateCashFundingDto(operation.ClientId, body.ClientCreatedAt, fields), CashSyncPush.SyncContext(body.ClientCreatedAt), cancellationToken);
                var data = ToResource(created.Result, asDirection: true);
                return created.Created ? SyncPushResult.Applied(operation.ClientId, data) : SyncPushResult.Duplicate(operation.ClientId, data);
            }

            if (body.Kind == CashTransferKind.Return)
            {
                var created = await returns.AddAsync(boxId, new CreateCashReturnDto(operation.ClientId, body.ClientCreatedAt, fields), CashSyncPush.SyncContext(body.ClientCreatedAt), cancellationToken);
                var data = ToResource(created.Result, asDirection: false);
                return created.Created ? SyncPushResult.Applied(operation.ClientId, data) : SyncPushResult.Duplicate(operation.ClientId, data);
            }

            return SyncPushResult.Rejected(operation.ClientId, ErrorCodes.Validation, new Dictionary<string, string[]> { ["kind"] = ["Le sens de la remise est obligatoire (Funding ou Return)."] });
        }
        catch (DomainException exception)
        {
            db.ChangeTracker.Clear();
            return SyncPushResult.Rejected(operation.ClientId, exception.Code, (exception as Core.Exceptions.ValidationException)?.Errors);
        }
    }

    // --- transition : journal d'operations ---

    private sealed record OperationOutcome(SyncPushResult Result, Guid? TransferId, bool AsDirection);

    private async Task<SyncPushResult> LoggedAsync(SyncOperation operation, CancellationToken cancellationToken)
    {
        if (await journal.FindAsync(operation.ClientId, cancellationToken) is { } known)
        {
            return await ReplayAsync(known, operation, cancellationToken);
        }

        var payload = operation.Payload is { ValueKind: JsonValueKind.Object } element ? element : throw CashSyncPush.InvalidPayload();
        var boxId = CashSyncPush.RequireCashBoxId(payload);
        var siteId = await CashSyncPush.RequireMatchingSiteAsync(db, operation, boxId, cancellationToken);

        try
        {
            return await DbTransactions.RunAsync(db, async () =>
            {
                var outcome = await ExecuteAsync(operation, boxId, payload, cancellationToken);
                var result = outcome.Result;
                var stored = result.Status == SyncStatuses.Duplicate ? SyncOperationLog.OutcomeApplied : result.Status;
                journal.Add(operation with { SiteId = siteId }, stored, result.Code, outcome.TransferId, result.ConflictFields);
                await db.SaveChangesAsync(cancellationToken);
                return result;
            }, cancellationToken);
        }
        catch (DbUpdateException exception) when (exception.IsUniqueViolation())
        {
            db.ChangeTracker.Clear();
            if (await journal.FindAsync(operation.ClientId, cancellationToken) is { } winner)
            {
                return await ReplayAsync(winner, operation, cancellationToken);
            }

            throw;
        }
    }

    private async Task<OperationOutcome> ExecuteAsync(SyncOperation operation, Guid boxId, JsonElement payload, CancellationToken cancellationToken)
    {
        var body = CashSyncPush.ReadPayload<TransitionPayload>(operation);
        var transferId = await ResolveTransferAsync(boxId, payload, cancellationToken);
        var kind = await db.CashTransfers.AsNoTracking().Where(transfer => transfer.Id == transferId).Select(transfer => transfer.Kind).FirstAsync(cancellationToken);
        var context = CashSyncPush.SyncContext(body.ClientCreatedAt);

        try
        {
            if (kind == CashTransferKind.Funding && body.Action == "confirm")
            {
                var result = await fundings.ConfirmAsync(boxId, transferId, context, cancellationToken);
                return new OperationOutcome(SyncPushResult.Applied(operation.ClientId, ToResource(result, asDirection: false)), transferId, false);
            }

            if (kind == CashTransferKind.Funding && body.Action == "dispute")
            {
                var dispute = new DisputeCashFundingDto(body.ReasonCode, body.ReasonNote, body.ReceivedAmount);
                var result = await fundings.DisputeAsync(boxId, transferId, dispute, context, cancellationToken);
                return new OperationOutcome(SyncPushResult.Applied(operation.ClientId, ToResource(result, asDirection: false)), transferId, false);
            }

            if (kind == CashTransferKind.Return && body.Action == "cancel")
            {
                var reason = body.ReasonNote ?? throw new Core.Exceptions.ValidationException("reasonNote", "Le motif est obligatoire.");
                var result = await returns.CancelAsync(boxId, transferId, reason, context, cancellationToken);
                return new OperationOutcome(SyncPushResult.Applied(operation.ClientId, ToResource(result, asDirection: false)), transferId, false);
            }

            return new OperationOutcome(SyncPushResult.Rejected(operation.ClientId, ErrorCodes.EntiteNonSynchronisable), transferId, false);
        }
        catch (ConflictException exception)
        {
            db.ChangeTracker.Clear();
            var current = exception.Current is CashTransferResult result ? ToResource(result, asDirection: false) : null;
            return new OperationOutcome(SyncPushResult.Conflict(operation.ClientId, current, exception.Code, exception.Fields), transferId, false);
        }
        catch (DomainRuleException exception) when (exception.Code is ErrorCodes.TransitionInterdite or ErrorCodes.CaisseCloturee)
        {
            db.ChangeTracker.Clear();
            return new OperationOutcome(SyncPushResult.Conflict(operation.ClientId, await CurrentResourceAsync(boxId, transferId, cancellationToken), exception.Code), transferId, false);
        }
        catch (DomainException exception)
        {
            db.ChangeTracker.Clear();
            return new OperationOutcome(SyncPushResult.Rejected(operation.ClientId, exception.Code, (exception as Core.Exceptions.ValidationException)?.Errors), transferId, false);
        }
    }

    private async Task<SyncPushResult> ReplayAsync(SyncOperationLog log, SyncOperation operation, CancellationToken cancellationToken)
    {
        if (log.UserId != currentUser.Id)
        {
            return SyncPushResult.Rejected(operation.ClientId, ErrorCodes.Validation, new Dictionary<string, string[]> { ["clientId"] = ["L'identifiant client est déjà utilisé."] });
        }

        if (log.Outcome == SyncOperationLog.OutcomeRejected || log.SiteId is null || log.ResourceId is not { } transferId)
        {
            return SyncPushResult.Rejected(operation.ClientId, log.Code ?? ErrorCodes.Validation);
        }

        var payload = operation.Payload is { ValueKind: JsonValueKind.Object } element ? element : throw CashSyncPush.InvalidPayload();
        var boxId = CashSyncPush.RequireCashBoxId(payload);
        var data = await CurrentResourceAsync(boxId, transferId, cancellationToken);

        return log.Outcome == SyncOperationLog.OutcomeConflict
            ? SyncPushResult.Conflict(operation.ClientId, data, log.Code, log.ConflictFields?.Split(',', StringSplitOptions.RemoveEmptyEntries))
            : SyncPushResult.Duplicate(operation.ClientId, data);
    }

    private async Task<Guid> ResolveTransferAsync(Guid boxId, JsonElement payload, CancellationToken cancellationToken)
    {
        if (payload.TryGetProperty("transferId", out var id) && id.ValueKind == JsonValueKind.String && Guid.TryParse(id.GetString(), out var transferId))
        {
            return transferId;
        }

        if (payload.TryGetProperty("transferClientId", out var clientId) && clientId.ValueKind == JsonValueKind.String && Guid.TryParse(clientId.GetString(), out var transferClientId))
        {
            return await db.CashTransfers.AsNoTracking()
                    .Where(transfer => transfer.CashBoxId == boxId && transfer.ClientId == transferClientId)
                    .Select(transfer => (Guid?)transfer.Id)
                    .FirstOrDefaultAsync(cancellationToken)
                ?? throw new NotFoundException();
        }

        throw new Core.Exceptions.ValidationException("transferId", "La remise visée est obligatoire (transferId ou transferClientId).");
    }

    private async Task<CashSyncResource> CurrentResourceAsync(Guid boxId, Guid transferId, CancellationToken cancellationToken)
    {
        var transfer = await db.CashTransfers.AsNoTracking().FirstOrDefaultAsync(candidate => candidate.Id == transferId, cancellationToken) ?? throw new NotFoundException();
        var box = await db.CashBoxes.AsNoTracking().FirstAsync(candidate => candidate.Id == boxId, cancellationToken);
        var result = new CashTransferResult(await projector.TransferAsync(transfer, cancellationToken), await projector.BoxAsync(box, cancellationToken));
        return ToResource(result, asDirection: false);
    }

    private static CashSyncResource ToResource(CashTransferResult result, bool asDirection) => new(null, null, result.Transfer, CashSyncPush.BoxesFor([result.CashBox], asDirection));

    private sealed record CreatePayload(DateTimeOffset? ClientCreatedAt, CashTransferKind? Kind, decimal? Amount, string? Date, PaymentMode? PaymentMode, string? Reference, string? Note);

    private sealed record TransitionPayload(DateTimeOffset? ClientCreatedAt, string? Action, string? ReasonCode, string? ReasonNote, decimal? ReceivedAmount);
}

/// <summary>
/// Operations <c>cashPhoto</c> du telephone (titulaire seulement, ADR 0025) : metadonnees <c>create</c> (idempotentes, le fichier suit par <c>PUT</c>
/// direct hors synchronisation) et <c>transition</c> <c>remove</c> (retrait d'une photo non controlee). Tout passe par <see cref="ICashPhotoService"/>.
/// </summary>
public sealed class CashPhotoSyncPushHandler(
    ICurrentUser currentUser,
    ICashPhotoService photos,
    SyncOperationLogService journal,
    ApplicationDbContext db) : ISyncPushHandler
{
    public string Entity => SyncEntities.CashPhoto;

    public Task<SyncPushResult> HandleAsync(SyncOperation operation, CancellationToken cancellationToken = default) => operation.Operation switch
    {
        SyncOperations.Create => CreateAsync(operation, cancellationToken),
        SyncOperations.Transition => LoggedAsync(operation, cancellationToken),
        _ => Task.FromResult(SyncPushResult.Rejected(operation.ClientId, ErrorCodes.EntiteNonSynchronisable)),
    };

    private async Task<SyncPushResult> CreateAsync(SyncOperation operation, CancellationToken cancellationToken)
    {
        var payload = operation.Payload is { ValueKind: JsonValueKind.Object } element ? element : throw CashSyncPush.InvalidPayload();
        var boxId = CashSyncPush.RequireCashBoxId(payload);
        await CashSyncPush.RequireMatchingSiteAsync(db, operation, boxId, cancellationToken);

        var body = CashSyncPush.ReadPayload<CreatePayload>(operation);
        var expenseId = await ResolveExpenseAsync(boxId, payload, cancellationToken);

        try
        {
            var created = await photos.CreateAsync(
                boxId, expenseId,
                new Core.DTOs.Materials.CreatePhotoDto(operation.ClientId, body.ClientCreatedAt, body.TakenAt, body.ContentType, body.SizeBytes, body.Sha256),
                new CashActionContext(CashEventSource.Sync, body.ClientCreatedAt), cancellationToken);
            return created.Created
                ? SyncPushResult.Applied(operation.ClientId, created.Photo)
                : SyncPushResult.Duplicate(operation.ClientId, created.Photo);
        }
        catch (DomainException exception)
        {
            db.ChangeTracker.Clear();
            return SyncPushResult.Rejected(operation.ClientId, exception.Code, (exception as Core.Exceptions.ValidationException)?.Errors);
        }
    }

    private async Task<SyncPushResult> LoggedAsync(SyncOperation operation, CancellationToken cancellationToken)
    {
        if (await journal.FindAsync(operation.ClientId, cancellationToken) is { } known)
        {
            return await ReplayAsync(known, operation, cancellationToken);
        }

        var payload = operation.Payload is { ValueKind: JsonValueKind.Object } element ? element : throw CashSyncPush.InvalidPayload();
        var boxId = CashSyncPush.RequireCashBoxId(payload);
        var siteId = await CashSyncPush.RequireMatchingSiteAsync(db, operation, boxId, cancellationToken);
        var body = CashSyncPush.ReadPayload<TransitionPayload>(operation);

        if (body.Action != "remove")
        {
            return SyncPushResult.Rejected(operation.ClientId, ErrorCodes.EntiteNonSynchronisable);
        }

        try
        {
            return await DbTransactions.RunAsync(db, async () =>
            {
                var (photoId, expenseId) = await ResolvePhotoAsync(boxId, payload, cancellationToken);
                SyncPushResult result;
                try
                {
                    await photos.RemoveAsync(boxId, expenseId, photoId, new CashActionContext(CashEventSource.Sync, body.ClientCreatedAt), cancellationToken);
                    result = SyncPushResult.Applied(operation.ClientId, await CurrentPhotoAsync(photoId, cancellationToken));
                }
                catch (DomainException exception)
                {
                    db.ChangeTracker.Clear();
                    result = SyncPushResult.Rejected(operation.ClientId, exception.Code, (exception as Core.Exceptions.ValidationException)?.Errors);
                }

                var stored = result.Status == SyncStatuses.Duplicate ? SyncOperationLog.OutcomeApplied : result.Status;
                journal.Add(operation with { SiteId = siteId }, stored, result.Code, photoId, result.ConflictFields);
                await db.SaveChangesAsync(cancellationToken);
                return result;
            }, cancellationToken);
        }
        catch (DbUpdateException exception) when (exception.IsUniqueViolation())
        {
            db.ChangeTracker.Clear();
            if (await journal.FindAsync(operation.ClientId, cancellationToken) is { } winner)
            {
                return await ReplayAsync(winner, operation, cancellationToken);
            }

            throw;
        }
    }

    private async Task<SyncPushResult> ReplayAsync(SyncOperationLog log, SyncOperation operation, CancellationToken cancellationToken)
    {
        if (log.UserId != currentUser.Id)
        {
            return SyncPushResult.Rejected(operation.ClientId, ErrorCodes.Validation, new Dictionary<string, string[]> { ["clientId"] = ["L'identifiant client est déjà utilisé."] });
        }

        if (log.Outcome == SyncOperationLog.OutcomeRejected || log.ResourceId is not { } photoId)
        {
            return SyncPushResult.Rejected(operation.ClientId, log.Code ?? ErrorCodes.Validation);
        }

        return SyncPushResult.Duplicate(operation.ClientId, await CurrentPhotoAsync(photoId, cancellationToken));
    }

    private async Task<Guid> ResolveExpenseAsync(Guid boxId, JsonElement payload, CancellationToken cancellationToken)
    {
        if (payload.TryGetProperty("expenseId", out var id) && id.ValueKind == JsonValueKind.String && Guid.TryParse(id.GetString(), out var expenseId))
        {
            return expenseId;
        }

        if (payload.TryGetProperty("expenseClientId", out var clientId) && clientId.ValueKind == JsonValueKind.String && Guid.TryParse(clientId.GetString(), out var expenseClientId))
        {
            return await db.CashExpenses.AsNoTracking()
                    .Where(expense => expense.CashBoxId == boxId && expense.ClientId == expenseClientId)
                    .Select(expense => (Guid?)expense.Id)
                    .FirstOrDefaultAsync(cancellationToken)
                ?? throw new NotFoundException();
        }

        throw new Core.Exceptions.ValidationException("expenseId", "La dépense visée est obligatoire (expenseId ou expenseClientId).");
    }

    private async Task<(Guid PhotoId, Guid ExpenseId)> ResolvePhotoAsync(Guid boxId, JsonElement payload, CancellationToken cancellationToken)
    {
        if (payload.TryGetProperty("photoId", out var id) && id.ValueKind == JsonValueKind.String && Guid.TryParse(id.GetString(), out var photoId))
        {
            var expenseId = await db.Photos.AsNoTracking().IgnoreQueryFilters([QueryFilterNames.SoftDelete])
                    .Where(photo => photo.Id == photoId && photo.CashExpenseId != null)
                    .Select(photo => (Guid?)photo.CashExpenseId)
                    .FirstOrDefaultAsync(cancellationToken)
                ?? throw new NotFoundException();
            return (photoId, expenseId);
        }

        if (payload.TryGetProperty("photoClientId", out var clientId) && clientId.ValueKind == JsonValueKind.String && Guid.TryParse(clientId.GetString(), out var photoClientId))
        {
            var row = await db.Photos.AsNoTracking().IgnoreQueryFilters([QueryFilterNames.SoftDelete])
                    .Where(photo => photo.ClientId == photoClientId && photo.CashExpenseId != null)
                    .Select(photo => new { photo.Id, photo.CashExpenseId })
                    .FirstOrDefaultAsync(cancellationToken)
                ?? throw new NotFoundException();
            return (row.Id, row.CashExpenseId!.Value);
        }

        throw new Core.Exceptions.ValidationException("photoId", "La photo visée est obligatoire (photoId ou photoClientId).");
    }

    private async Task<CashPhotoResponse> CurrentPhotoAsync(Guid photoId, CancellationToken cancellationToken)
    {
        var row = await db.Photos.AsNoTracking().IgnoreQueryFilters([QueryFilterNames.SoftDelete])
                .Where(photo => photo.Id == photoId)
                .Join(db.CashExpenses.AsNoTracking(), photo => photo.CashExpenseId, expense => expense.Id, (photo, expense) => new { Photo = photo, expense.CashBoxId })
                .FirstOrDefaultAsync(cancellationToken)
            ?? throw new NotFoundException();

        return new CashPhotoResponse(
            row.Photo.Id, row.Photo.ClientId, row.Photo.CashExpenseId!.Value, row.CashBoxId, row.Photo.SiteId, row.Photo.TakenAt, row.Photo.ContentType,
            row.Photo.SizeBytes, row.Photo.ContentStatus, row.Photo.Version, row.Photo.CreatedAt);
    }

    private sealed record CreatePayload(DateTimeOffset? ClientCreatedAt, DateTimeOffset? TakenAt, string? ContentType, long? SizeBytes, string? Sha256);

    private sealed record TransitionPayload(DateTimeOffset? ClientCreatedAt, string? Action);
}

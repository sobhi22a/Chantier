using Chantier.Core.Cash;
using Chantier.Core.DTOs.Cash;
using Chantier.Core.Entities.Cash;
using Chantier.Core.Entities.Common;
using Chantier.Core.Exceptions;
using Chantier.Core.Identity;
using Chantier.Core.Materials;
using Chantier.Core.Sites;
using Chantier.Core.Validation;
using Chantier.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;

namespace Chantier.Infrastructure.Services.Cash;

/// <summary>
/// Depenses du titulaire (US-CAI-003 a 006). Un depassement du solde n'est <b>jamais</b> un refus : le fait a eu lieu, il est signale (H-CAI-03).
/// Montants, beneficiaires et remarques ne sont jamais journalises (A-11).
/// </summary>
public sealed class CashExpenseService(
    ApplicationDbContext db,
    CashAccess access,
    CashBoxRecalculator recalculator,
    CashProjector projector,
    ISiteNumbering numbering,
    IOptions<CashOptions> options,
    TimeProvider time) : ICashExpenseService
{
    public async Task<CashExpenseDetailResponse> GetAsync(Guid boxId, Guid expenseId, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(Permissions.CashBoxesView, cancellationToken);
        await access.VisibleBoxAsync(boxId, cancellationToken);
        return await projector.ExpenseDetailAsync(await LoadAsync(boxId, expenseId, cancellationToken), cancellationToken);
    }

    public async Task<CashExpenseCreationResult> CreateAsync(
        Guid boxId, CreateCashExpenseDto dto, CashActionContext? context = null, CancellationToken cancellationToken = default)
    {
        context = (context ?? CashActionContext.Api).WithDevice(dto.ClientCreatedAt);
        await access.RequireAsync(Permissions.CashBoxesUse, cancellationToken);

        var errors = new ErrorCollector();
        var clientId = CashTransferInput.CheckClientId(dto.ClientId, errors);
        var input = CheckShape(dto.Fields, errors);
        errors.ThrowIfAny();

        var created = await CashWrites.RunAsync(db, async () =>
        {
            await AppLocks.AcquireAsync(db, CashLocks.Box(boxId), cancellationToken);
            var box = await access.HolderBoxAsync(boxId, cancellationToken);

            // Renvoi : la depense existante, avant tout controle d'etat (meme si la caisse a ete cloturee depuis).
            if (await db.CashExpenses.FirstOrDefaultAsync(expense => expense.ClientId == clientId, cancellationToken) is { } known)
            {
                return known.CashBoxId == boxId ? (known.Id, Created: false) : throw CashTransferInput.ClientIdAlreadyUsed();
            }

            box.EnsureOpen();
            var fields = await ResolveAsync(box, input, context, current: null, cancellationToken);
            EnsureJustified(fields.NoProofReasonCode, input.WithPhoto, photos: 0);

            var expense = CashExpense.Create(
                box, await numbering.NextAsync(box.SiteId, NumberPrefixes.CashExpense, cancellationToken), fields, clientId, dto.ClientCreatedAt);
            db.CashExpenses.Add(expense);
            CashHistory.Expense(db, expense, CashEventType.Created, context);
            box.RecordHolderOperation(time.GetUtcNow());
            await db.SaveChangesAsync(cancellationToken);

            await recalculator.RecomputeAsync(box, cancellationToken, expense);
            await db.SaveChangesAsync(cancellationToken);
            return (expense.Id, Created: true);
        }, cancellationToken);

        return new CashExpenseCreationResult(await ResultAsync(boxId, created.Id, cancellationToken), created.Created);
    }

    public async Task<CashExpenseResult> UpdateAsync(
        Guid boxId, Guid expenseId, UpdateCashExpenseDto dto, CashActionContext? context = null, CancellationToken cancellationToken = default)
    {
        context ??= CashActionContext.Api;
        await access.RequireAsync(Permissions.CashBoxesUse, cancellationToken);

        var errors = new ErrorCollector();
        if (!BasicEntity.TryParseVersion(dto.Version, out var version))
        {
            errors.Add("version", "La version est invalide.");
        }

        var input = CheckShape(dto.Fields, errors);
        errors.ThrowIfAny();

        await CashWrites.RunAsync(db, async () =>
        {
            await AppLocks.AcquireAsync(db, CashLocks.Box(boxId), cancellationToken);
            var box = await access.HolderBoxAsync(boxId, cancellationToken);
            var expense = await LoadAsync(boxId, expenseId, cancellationToken);

            // Ordre : cloture, statut, version, puis contenu.
            box.EnsureOpen();
            expense.EnsureEditable();
            if (expense.RowVersion != version)
            {
                throw new ConflictException(await projector.ExpenseDetailAsync(expense, cancellationToken));
            }

            var fields = await ResolveAsync(box, input, context, expense, cancellationToken);
            EnsureJustified(fields.NoProofReasonCode, input.WithPhoto, expense.PhotoCount + expense.PendingPhotoCount);

            var changes = expense.Correct(fields);
            if (changes.Count == 0)
            {
                return false;
            }

            CashHistory.Expense(db, expense, CashEventType.Updated, context, expense.Status, changes: changes);
            box.RecordHolderOperation(time.GetUtcNow());
            await db.SaveChangesAsync(cancellationToken);

            await recalculator.RecomputeAsync(box, cancellationToken, expense);
            await db.SaveChangesAsync(cancellationToken);
            return true;
        }, cancellationToken);

        return await ResultAsync(boxId, expenseId, cancellationToken);
    }

    public async Task<CashExpenseResult> CancelAsync(
        Guid boxId, Guid expenseId, CancelCashExpenseDto dto, CashActionContext? context = null, CancellationToken cancellationToken = default)
    {
        context ??= CashActionContext.Api;
        await access.RequireAsync(Permissions.CashBoxesUse, cancellationToken);

        var errors = new ErrorCollector();
        var note = CashRules.CheckText(dto.ReasonNote, CashRules.NoteMaxLength, "reasonNote", errors);
        var reason = CashRules.CheckReason(dto.ReasonCode, options.Value.Reasons.ExpenseCancellation, note, "reasonCode", "reasonNote", errors);
        errors.ThrowIfAny();

        await CashWrites.RunAsync(db, async () =>
        {
            await AppLocks.AcquireAsync(db, CashLocks.Box(boxId), cancellationToken);
            var box = await access.HolderBoxAsync(boxId, cancellationToken);
            var expense = await LoadAsync(boxId, expenseId, cancellationToken);

            // Double appui : deja annulee, rien a faire (le solde n'est retabli qu'une fois).
            if (expense.Status == CashExpenseStatus.Cancelled)
            {
                return false;
            }

            box.EnsureOpen();
            var from = expense.Status;
            expense.Cancel(reason, note, access.UserId, time.GetUtcNow());
            CashHistory.Expense(db, expense, CashEventType.Cancelled, context, from, reason, note);
            box.RecordHolderOperation(time.GetUtcNow());
            await db.SaveChangesAsync(cancellationToken);

            await recalculator.RecomputeAsync(box, cancellationToken);
            await db.SaveChangesAsync(cancellationToken);
            return true;
        }, cancellationToken);

        return await ResultAsync(boxId, expenseId, cancellationToken);
    }

    public async Task<CashExpenseCreationResult> MoveAsync(
        Guid boxId, Guid expenseId, MoveCashExpenseDto dto, CashActionContext? context = null, CancellationToken cancellationToken = default)
    {
        context ??= CashActionContext.Api;
        await access.RequireAsync(Permissions.CashBoxesUse, cancellationToken);

        var errors = new ErrorCollector();
        var newClientId = CashTransferInput.CheckClientId(dto.NewClientId, errors);
        if (dto.TargetCashBoxId is null || dto.TargetCashBoxId == Guid.Empty)
        {
            errors.Add("targetCashBoxId", "La caisse de destination est obligatoire.");
        }
        else if (dto.TargetCashBoxId == boxId)
        {
            errors.Add("targetCashBoxId", "Choisissez une autre caisse.");
        }

        errors.ThrowIfAny();
        var targetId = dto.TargetCashBoxId!.Value;

        var moved = await CashWrites.RunAsync(db, async () =>
        {
            // Ordre des verrous (A-5) : les caisses par identifiant croissant, avant toute lecture qui sert a decider.
            foreach (var id in new[] { boxId, targetId }.Order())
            {
                await AppLocks.AcquireAsync(db, CashLocks.Box(id), cancellationToken);
            }

            var source = await access.HolderBoxAsync(boxId, cancellationToken);
            var target = await access.HolderBoxAsync(targetId, cancellationToken);

            // Renvoi : la nouvelle depense existante, avant tout controle d'etat.
            if (await db.CashExpenses.FirstOrDefaultAsync(expense => expense.ClientId == newClientId, cancellationToken) is { } known)
            {
                return known.MovedFromExpenseId == expenseId && known.CashBoxId == targetId
                    ? (known.Id, Created: false)
                    : throw CashTransferInput.ClientIdAlreadyUsed();
            }

            var original = await LoadAsync(boxId, expenseId, cancellationToken);
            source.EnsureOpen();
            target.EnsureOpen();
            original.EnsureEditable();

            // La personne payee doit etre affectee au chantier de la nouvelle caisse (OUVRIER_NON_AFFECTE) ; une autre peut la remplacer.
            var input = new CashExpenseFields(
                original.Amount, original.Date, original.CategoryId, dto.TierId ?? original.TierId, original.BeneficiaryName, original.Note,
                original.NoProofReasonCode, original.PhotoCount + original.PendingPhotoCount > 0);
            var fields = await ResolveAsync(target, input, context, original, cancellationToken);

            var created = CashExpense.CreateMoved(
                target, await numbering.NextAsync(target.SiteId, NumberPrefixes.CashExpense, cancellationToken), fields, newClientId, original.Id);
            db.CashExpenses.Add(created);

            var now = time.GetUtcNow();
            var from = original.Status;
            original.Cancel(CashRules.WrongBoxReason, null, access.UserId, now);
            original.MarkMovedTo(created.Id);

            // Les justificatifs suivent la nouvelle depense : rien n'est perdu.
            foreach (var photo in await db.Photos.Where(photo => photo.CashExpenseId == original.Id).ToListAsync(cancellationToken))
            {
                photo.MoveToExpense(created.Id, target.SiteId);
            }

            created.SetPhotoCounts(original.PhotoCount, original.PendingPhotoCount);
            original.SetPhotoCounts(0, 0);

            CashHistory.Expense(db, original, CashEventType.Cancelled, context, from, CashRules.WrongBoxReason, created.Number);
            CashHistory.Expense(db, created, CashEventType.Created, context, reasonNote: original.Number);
            source.RecordHolderOperation(now);
            target.RecordHolderOperation(now);
            await db.SaveChangesAsync(cancellationToken);

            await recalculator.RecomputeAsync(source, cancellationToken);
            await recalculator.RecomputeAsync(target, cancellationToken, created);
            await db.SaveChangesAsync(cancellationToken);
            return (created.Id, Created: true);
        }, cancellationToken);

        var expense = await db.CashExpenses.AsNoTracking().FirstAsync(candidate => candidate.Id == moved.Id, cancellationToken);
        var boxes = (await db.CashBoxes.AsNoTracking().Where(box => box.Id == boxId || box.Id == targetId).ToListAsync(cancellationToken))
            .OrderBy(box => box.Id == boxId ? 0 : 1)
            .ToList();
        return new CashExpenseCreationResult(
            new CashExpenseResult(await projector.ExpenseDetailAsync(expense, cancellationToken), await projector.BoxesAsync(boxes, cancellationToken)),
            moved.Created);
    }

    public async Task<CashExpenseResult> ResubmitAsync(
        Guid boxId, Guid expenseId, string? reply, CashActionContext? context = null, CancellationToken cancellationToken = default)
    {
        context ??= CashActionContext.Api;
        await access.RequireAsync(Permissions.CashBoxesUse, cancellationToken);

        var errors = new ErrorCollector();
        var text = CashRules.CheckText(reply, CashRules.NoteMaxLength, "reply", errors);
        errors.ThrowIfAny();

        await CashWrites.RunAsync(db, async () =>
        {
            await AppLocks.AcquireAsync(db, CashLocks.Box(boxId), cancellationToken);
            var box = await access.HolderBoxAsync(boxId, cancellationToken);
            var expense = await LoadAsync(boxId, expenseId, cancellationToken);

            // Double appui : deja renvoyee, rien a faire.
            if (expense.Status == CashExpenseStatus.Submitted)
            {
                return false;
            }

            box.EnsureOpen();
            var from = expense.Status;
            expense.Resubmit(text);
            CashHistory.Expense(db, expense, CashEventType.Resubmitted, context, from, reasonNote: text);
            box.RecordHolderOperation(time.GetUtcNow());
            await db.SaveChangesAsync(cancellationToken);

            await recalculator.RecomputeAsync(box, cancellationToken);
            await db.SaveChangesAsync(cancellationToken);
            return true;
        }, cancellationToken);

        return await ResultAsync(boxId, expenseId, cancellationToken);
    }

    // --- Regles de saisie ---

    /// <summary>Ce qui se controle sans lire la base : montant, date, longueurs, motif « sans reçu ».</summary>
    private CashExpenseFields CheckShape(CashExpenseFields fields, ErrorCollector errors)
    {
        var amount = CashRules.CheckAmount(fields.Amount, "amount", errors);
        var date = CashRules.CheckDate(fields.Date, AlgeriaDate.Today(time), "date", errors);
        if (fields.CategoryId is null || fields.CategoryId == Guid.Empty)
        {
            errors.Add("categoryId", "La catégorie est obligatoire.");
        }

        var beneficiary = CashRules.CheckText(fields.BeneficiaryName, CashRules.BeneficiaryMaxLength, "beneficiaryName", errors);
        var note = CashRules.CheckText(fields.Note, CashRules.NoteMaxLength, "note", errors);
        var noProof = string.IsNullOrWhiteSpace(fields.NoProofReasonCode)
            ? null
            : CashRules.CheckReason(fields.NoProofReasonCode, options.Value.Reasons.NoProof, note, "noProofReasonCode", "note", errors);

        return new CashExpenseFields(amount, date, fields.CategoryId, fields.TierId, beneficiary, note, noProof, fields.WithPhoto);
    }

    /// <summary>Ce qui depend de la categorie et du chantier de la caisse : remarque et personne payee.</summary>
    private async Task<ValidatedCashExpense> ResolveAsync(
        CashBox box, CashExpenseFields input, CashActionContext context, CashExpense? current, CancellationToken cancellationToken)
    {
        var categoryId = input.CategoryId!.Value;
        var category = await db.CashCategories.AsNoTracking().FirstOrDefaultAsync(candidate => candidate.Id == categoryId, cancellationToken)
            ?? throw new Core.Exceptions.ValidationException("categoryId", "Cette catégorie n'existe pas.");

        // Desactivee entre-temps : acceptee a l'arrivee d'une saisie hors ligne (le fait a eu lieu) et par une correction qui la garde.
        if (!category.IsActive && context.Source == CashEventSource.Api && current?.CategoryId != category.Id)
        {
            throw new Core.Exceptions.ValidationException("categoryId", "Cette catégorie est désactivée.");
        }

        var errors = new ErrorCollector();
        if (category.RequiresNote && input.Note is null)
        {
            errors.Add("note", "Une remarque est obligatoire pour cette catégorie.");
        }

        if (category.RequiresPerson && input.TierId is null)
        {
            errors.Add("tierId", "Choisissez la personne payée dans la liste du chantier.");
        }
        else if (!category.RequiresPerson && input.TierId is not null)
        {
            errors.Add("tierId", "Cette catégorie ne désigne pas de personne.");
        }

        errors.ThrowIfAny();

        var beneficiary = category.RequiresPerson
            ? await AssignedPersonNameAsync(box.SiteId, input.TierId!.Value, input.Date!.Value, cancellationToken)
            : input.BeneficiaryName;

        return new ValidatedCashExpense(
            input.Amount!.Value, input.Date!.Value, category.Id, input.TierId, beneficiary, input.Note, input.NoProofReasonCode);
    }

    /// <summary>
    /// H-ARCH-CAI-06 : la personne doit etre affectee au chantier de la caisse, ou l'avoir ete encore a la date de la depense (retrait posterieur
    /// tolere). Une affectation saisie <b>apres</b> la date est acceptee : c'est ainsi qu'un « journalier occasionnel » se rattache ensuite (CA-CAI-005.10).
    /// </summary>
    private async Task<string> AssignedPersonNameAsync(Guid siteId, Guid tierId, DateOnly date, CancellationToken cancellationToken)
    {
        var removals = await db.SiteTiers.IgnoreQueryFilters([QueryFilterNames.SoftDelete]).AsNoTracking()
            .Where(link => link.SiteId == siteId && link.TierId == tierId)
            .Select(link => link.DeletedAt)
            .ToListAsync(cancellationToken);
        if (!removals.Any(removedAt => removedAt is null || AlgeriaDate.Of(removedAt.Value) >= date))
        {
            throw new DomainRuleException(ErrorCodes.OuvrierNonAffecte, "Affectez d'abord cette personne au chantier.");
        }

        return await db.Tiers.AsNoTracking().Where(tier => tier.Id == tierId).Select(tier => tier.FullName).FirstAsync(cancellationToken);
    }

    /// <summary>Une photo (recue, en attente ou annoncee) ou un motif (CA-CAI-004.1).</summary>
    private static void EnsureJustified(string? noProofReasonCode, bool withPhoto, int photos)
    {
        if (noProofReasonCode is null && !withPhoto && photos == 0)
        {
            throw new DomainRuleException(ErrorCodes.JustificatifOuMotifObligatoire, "Ajoutez une photo ou un motif.");
        }
    }

    // --- Outils ---

    private async Task<CashExpense> LoadAsync(Guid boxId, Guid expenseId, CancellationToken cancellationToken)
        => await db.CashExpenses.FirstOrDefaultAsync(expense => expense.Id == expenseId && expense.CashBoxId == boxId, cancellationToken)
            ?? throw new NotFoundException();

    private async Task<CashExpenseResult> ResultAsync(Guid boxId, Guid expenseId, CancellationToken cancellationToken)
    {
        var expense = await db.CashExpenses.AsNoTracking().FirstAsync(candidate => candidate.Id == expenseId, cancellationToken);
        var box = await db.CashBoxes.AsNoTracking().FirstAsync(candidate => candidate.Id == boxId, cancellationToken);
        return new CashExpenseResult(
            await projector.ExpenseDetailAsync(expense, cancellationToken), [await projector.BoxAsync(box, cancellationToken)]);
    }
}

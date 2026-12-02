using System.Globalization;
using Chantier.Core.Cash;
using Chantier.Core.DTOs.Cash;
using Chantier.Core.Entities.Cash;
using Chantier.Core.Entities.Common;
using Chantier.Core.Entities.Identity;
using Chantier.Core.Exceptions;
using Chantier.Core.Identity;
using Chantier.Core.Materials;
using Chantier.Core.Sites;
using Chantier.Core.Validation;
using Chantier.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;

namespace Chantier.Infrastructure.Services.Cash;

/// <summary>Ouverture d'une caisse et seuil « solde bas » (direction). Montants et beneficiaires jamais journalises (A-11).</summary>
public sealed class CashBoxService(
    ApplicationDbContext db,
    CashAccess access,
    CashBoxRecalculator recalculator,
    CashProjector projector,
    ICashQueryService queries,
    ISiteNumbering numbering,
    IUserDirectory directory,
    IOptions<CashOptions> options,
    TimeProvider time) : ICashBoxService
{
    public async Task<CashBoxCreationResult> OpenAsync(OpenCashBoxDto dto, CashActionContext? context = null, CancellationToken cancellationToken = default)
    {
        context = (context ?? CashActionContext.Api).WithDevice(dto.ClientCreatedAt);
        await access.RequireAsync(Permissions.CashBoxesManage, cancellationToken);

        // A-14 : fermee par defaut hors developpement, tant que la cloture n'existe pas.
        if (!options.Value.AllowOpening)
        {
            throw new ForbiddenException();
        }

        var today = AlgeriaDate.Today(time);
        var errors = new ErrorCollector();
        var clientId = CashTransferInput.CheckClientId(dto.ClientId, errors);
        if (dto.HolderUserId is null || dto.HolderUserId == Guid.Empty)
        {
            errors.Add("holderUserId", "Le chef est obligatoire.");
        }

        if (dto.SiteId is null || dto.SiteId == Guid.Empty)
        {
            errors.Add("siteId", "Le chantier est obligatoire.");
        }

        // Date absente : aujourd'hui (Algerie).
        var funding = CashTransferInput.Validate(dto.Funding with { Date = dto.Funding.Date ?? today }, today, errors);
        var threshold = CashRules.CheckThreshold(dto.LowBalanceThreshold, "lowBalanceThreshold", errors);
        errors.ThrowIfAny();

        var holderId = dto.HolderUserId!.Value;
        var siteId = dto.SiteId!.Value;

        // On n'alimente jamais sa propre caisse.
        if (holderId == access.UserId)
        {
            throw new ForbiddenException();
        }

        var opened = await CashWrites.RunAsync(db, async () =>
        {
            await AppLocks.AcquireAsync(db, CashLocks.Site(siteId), cancellationToken);
            await AppLocks.AcquireAsync(db, CashLocks.Holder(holderId), cancellationToken);

            // Renvoi : la caisse existante, avant tout controle d'etat.
            if (await db.CashBoxes.FirstOrDefaultAsync(box => box.ClientId == clientId, cancellationToken) is { } known)
            {
                return known.HolderUserId == holderId && known.SiteId == siteId
                    ? (known.Id, Created: false)
                    : throw CashTransferInput.ClientIdAlreadyUsed();
            }

            if (await db.CashTransfers.AnyAsync(transfer => transfer.ClientId == clientId, cancellationToken))
            {
                throw CashTransferInput.ClientIdAlreadyUsed();
            }

            await EnsureCanOpenAsync(siteId, holderId, cancellationToken);

            var box = CashBox.Open(
                siteId, holderId, await numbering.NextAsync(siteId, NumberPrefixes.CashBox, cancellationToken), today, threshold, clientId, dto.ClientCreatedAt);
            var transfer = CashTransfer.Funding(
                box, await numbering.NextAsync(siteId, NumberPrefixes.CashFunding, cancellationToken), funding, clientId, dto.ClientCreatedAt);
            db.CashBoxes.Add(box);
            db.CashTransfers.Add(transfer);
            CashHistory.Box(db, box, CashEventType.Created, context);
            CashHistory.Transfer(db, transfer, CashEventType.Created, context);
            await db.SaveChangesAsync(cancellationToken);

            await recalculator.RecomputeAsync(box, cancellationToken);
            await db.SaveChangesAsync(cancellationToken);
            return (box.Id, Created: true);
        }, cancellationToken);

        return new CashBoxCreationResult(await queries.DetailAsync(opened.Id, cancellationToken), opened.Created);
    }

    public async Task<CashBoxResponse> SetThresholdAsync(
        Guid boxId, string? version, decimal? lowBalanceThreshold, CashActionContext? context = null, CancellationToken cancellationToken = default)
    {
        context ??= CashActionContext.Api;
        await access.RequireAsync(Permissions.CashBoxesManage, cancellationToken);

        var errors = new ErrorCollector();
        if (!BasicEntity.TryParseVersion(version, out var expected))
        {
            errors.Add("version", "La version est invalide.");
        }

        var threshold = CashRules.CheckThreshold(lowBalanceThreshold, "lowBalanceThreshold", errors);
        errors.ThrowIfAny();

        await CashWrites.RunAsync(db, async () =>
        {
            await AppLocks.AcquireAsync(db, CashLocks.Box(boxId), cancellationToken);
            var box = await access.ManagedBoxAsync(boxId, cancellationToken);
            box.EnsureOpen();
            if (box.RowVersion != expected)
            {
                throw new ConflictException(await projector.BoxAsync(box, cancellationToken));
            }

            var previous = box.LowBalanceThreshold;
            if (box.SetThreshold(threshold))
            {
                CashHistory.Box(db, box, CashEventType.ThresholdChanged, context, [new FieldChange("lowBalanceThreshold", Text(previous), Text(threshold))]);
                await db.SaveChangesAsync(cancellationToken);
            }

            return true;
        }, cancellationToken);

        return await projector.BoxAsync(await access.VisibleBoxAsync(boxId, cancellationToken), cancellationToken);
    }

    public async Task<CashBoxResponse> CloseAsync(Guid boxId, CashActionContext? context = null, CancellationToken cancellationToken = default)
    {
        context ??= CashActionContext.Api;
        await access.RequireAsync(Permissions.CashBoxesManage, cancellationToken);

        await CashWrites.RunAsync(db, async () =>
        {
            await AppLocks.AcquireAsync(db, CashLocks.Box(boxId), cancellationToken);
            var box = await access.ManagedBoxAsync(boxId, cancellationToken);

            // Double appui : deja cloturee, rien a faire.
            if (!box.IsOpen)
            {
                return false;
            }

            // Solde nul, plus rien a confirmer ni a controler : sinon de l'argent ou un doute resterait sans suite.
            var pending = await db.CashTransfers.AsNoTracking()
                .Where(transfer => transfer.CashBoxId == boxId
                    && (transfer.Status == CashTransferStatus.AwaitingConfirmation || transfer.Status == CashTransferStatus.Disputed))
                .OrderBy(transfer => transfer.CreatedAt)
                .ThenBy(transfer => transfer.Number)
                .Select(transfer => transfer.Number)
                .ToListAsync(cancellationToken);
            var toControl = await db.CashExpenses.AsNoTracking()
                .Where(expense => expense.CashBoxId == boxId
                    && (expense.Status == CashExpenseStatus.Submitted || expense.Status == CashExpenseStatus.NeedsInfo))
                .OrderBy(expense => expense.CreatedAt)
                .ThenBy(expense => expense.Number)
                .Select(expense => expense.Number)
                .ToListAsync(cancellationToken);

            if (box.Balance != 0m || pending.Count > 0 || toControl.Count > 0)
            {
                var blockers = new Dictionary<string, string[]>();
                if (box.Balance != 0m)
                {
                    blockers["balance"] = [Text(box.Balance)!];
                }

                if (pending.Count > 0)
                {
                    blockers["pendingTransfers"] = pending.ToArray();
                }

                if (toControl.Count > 0)
                {
                    blockers["expensesToControl"] = toControl.ToArray();
                }

                throw new DomainRuleException(
                    ErrorCodes.ClotureImpossible, "Solde non nul, remise à confirmer ou dépense à contrôler : réglez-les avant de clôturer.")
                {
                    Errors = blockers,
                };
            }

            box.Close(access.UserId, time.GetUtcNow());
            CashHistory.Box(db, box, CashEventType.Closed, context);
            await db.SaveChangesAsync(cancellationToken);
            return true;
        }, cancellationToken);

        return await projector.BoxAsync(await access.VisibleBoxAsync(boxId, cancellationToken), cancellationToken);
    }

    /// <summary>A-1 : titulaire chef de chantier actif et affecte, chantier non archive, pas deja de caisse ouverte pour ce couple.</summary>
    private async Task EnsureCanOpenAsync(Guid siteId, Guid holderId, CancellationToken cancellationToken)
    {
        var site = await db.Sites.AsNoTracking().FirstOrDefaultAsync(candidate => candidate.Id == siteId, cancellationToken);
        if (site is null || !await access.CanSeeNewBoxAsync(siteId, cancellationToken))
        {
            throw new NotFoundException();
        }

        var people = await directory.GetNamesAndRolesAsync([holderId], cancellationToken);
        if (!people.TryGetValue(holderId, out var holder)
            || holder.Role != RoleNames.ChefChantier
            || await directory.IsActiveAsync(holderId, cancellationToken) != true)
        {
            throw new Core.Exceptions.ValidationException("holderUserId", "Le titulaire doit être un chef de chantier actif.");
        }

        site.EnsureWritable();

        if (!await db.SiteMembers.AnyAsync(member => member.SiteId == siteId && member.UserId == holderId, cancellationToken))
        {
            throw new DomainRuleException(ErrorCodes.ChefNonAffecte, "Ce chef n'est pas affecté à ce chantier.");
        }

        if (await db.CashBoxes.AnyAsync(
                box => box.SiteId == siteId && box.HolderUserId == holderId && box.Status == CashBoxStatus.Open, cancellationToken))
        {
            throw new DomainRuleException(ErrorCodes.CaisseDejaOuverte, "Ce chef a déjà une caisse ouverte sur ce chantier.");
        }
    }

    private static string? Text(decimal? amount) => amount?.ToString("0.00", CultureInfo.InvariantCulture);
}

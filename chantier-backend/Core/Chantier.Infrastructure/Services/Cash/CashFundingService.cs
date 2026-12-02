using Chantier.Core.Cash;
using Chantier.Core.DTOs.Cash;
using Chantier.Core.Entities.Cash;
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
/// Alimentations (US-CAI-002). Le solde ne change qu'avec la confirmation du titulaire. Un renvoi d'une creation (<c>clientId</c>) ou une transition
/// deja atteinte est sans effet, avant tout controle d'etat.
/// </summary>
public sealed class CashFundingService(
    ApplicationDbContext db,
    CashAccess access,
    CashBoxRecalculator recalculator,
    CashProjector projector,
    ISiteNumbering numbering,
    IUserDirectory directory,
    IOptions<CashOptions> options,
    TimeProvider time) : ICashFundingService
{
    public async Task<CashTransferCreationResult> AddAsync(
        Guid boxId, CreateCashFundingDto dto, CashActionContext? context = null, CancellationToken cancellationToken = default)
    {
        context = (context ?? CashActionContext.Api).WithDevice(dto.ClientCreatedAt);
        await access.RequireAsync(Permissions.CashBoxesManage, cancellationToken);

        var errors = new ErrorCollector();
        var clientId = CashTransferInput.CheckClientId(dto.ClientId, errors);
        var fields = CashTransferInput.Validate(dto.Fields, AlgeriaDate.Today(time), errors);
        errors.ThrowIfAny();

        var added = await CashWrites.RunAsync(db, async () =>
        {
            await AppLocks.AcquireAsync(db, CashLocks.Box(boxId), cancellationToken);
            var box = await access.ManagedBoxAsync(boxId, cancellationToken);

            if (await db.CashTransfers.FirstOrDefaultAsync(transfer => transfer.ClientId == clientId, cancellationToken) is { } known)
            {
                return known.CashBoxId == boxId && known.Kind == CashTransferKind.Funding
                    ? (known.Id, Created: false)
                    : throw CashTransferInput.ClientIdAlreadyUsed();
            }

            box.EnsureOpen();

            // On n'alimente jamais sa propre caisse.
            if (box.HolderUserId == access.UserId)
            {
                throw new ForbiddenException();
            }

            // Il ne pourrait pas confirmer (H-CAI-30).
            if (await directory.IsActiveAsync(box.HolderUserId, cancellationToken) != true)
            {
                throw new DomainRuleException(
                    ErrorCodes.TitulaireDesactive, "Le compte de ce chef est désactivé : il ne peut pas recevoir d'argent.");
            }

            var transfer = CashTransfer.Funding(
                box, await numbering.NextAsync(box.SiteId, NumberPrefixes.CashFunding, cancellationToken), fields, clientId, dto.ClientCreatedAt);
            db.CashTransfers.Add(transfer);
            CashHistory.Transfer(db, transfer, CashEventType.Created, context);
            await db.SaveChangesAsync(cancellationToken);

            await recalculator.RecomputeAsync(box, cancellationToken);
            await db.SaveChangesAsync(cancellationToken);
            return (transfer.Id, Created: true);
        }, cancellationToken);

        return new CashTransferCreationResult(await ResultAsync(boxId, added.Id, cancellationToken), added.Created);
    }

    public Task<CashTransferResult> ConfirmAsync(Guid boxId, Guid transferId, CashActionContext? context = null, CancellationToken cancellationToken = default)
    {
        context ??= CashActionContext.Api;
        return TransitionAsync(
            boxId,
            transferId,
            asHolder: true,
            CashTransferStatus.Confirmed,
            transfer =>
            {
                var from = transfer.Status;
                transfer.Confirm(access.UserId, time.GetUtcNow());
                CashHistory.Transfer(db, transfer, CashEventType.Confirmed, context, from);
            },
            cancellationToken);
    }

    public async Task<CashTransferResult> DisputeAsync(
        Guid boxId, Guid transferId, DisputeCashFundingDto dto, CashActionContext? context = null, CancellationToken cancellationToken = default)
    {
        context ??= CashActionContext.Api;
        await access.RequireAsync(Permissions.CashBoxesUse, cancellationToken);

        var errors = new ErrorCollector();
        var note = CashRules.CheckText(dto.ReasonNote, CashRules.NoteMaxLength, "reasonNote", errors);
        var reason = CashRules.CheckReason(dto.ReasonCode, options.Value.Reasons.FundingDispute, note, "reasonCode", "reasonNote", errors);

        // Le montant recu n'a de sens qu'avec « Montant different » : ignore avec un autre motif.
        decimal? received = reason == CashRules.WrongAmountReason
            ? CashRules.CheckAmount(dto.ReceivedAmount, "receivedAmount", errors)
            : null;
        errors.ThrowIfAny();

        return await TransitionAsync(
            boxId,
            transferId,
            asHolder: true,
            CashTransferStatus.Disputed,
            transfer =>
            {
                var from = transfer.Status;
                transfer.Dispute(reason, note, received, access.UserId, time.GetUtcNow());
                CashHistory.Transfer(db, transfer, CashEventType.Disputed, context, from, reason, note);
            },
            cancellationToken);
    }

    public async Task<CashTransferResult> CancelAsync(
        Guid boxId, Guid transferId, string? reasonNote, CashActionContext? context = null, CancellationToken cancellationToken = default)
    {
        context ??= CashActionContext.Api;
        await access.RequireAsync(Permissions.CashBoxesManage, cancellationToken);

        var errors = new ErrorCollector();
        var reason = CashRules.CheckRequiredText(reasonNote, CashRules.NoteMaxLength, "reasonNote", errors);
        errors.ThrowIfAny();

        return await TransitionAsync(
            boxId,
            transferId,
            asHolder: false,
            CashTransferStatus.Cancelled,
            transfer =>
            {
                var from = transfer.Status;
                transfer.Cancel(reason, access.UserId, time.GetUtcNow());
                CashHistory.Transfer(db, transfer, CashEventType.Cancelled, context, from, reasonNote: reason);
            },
            cancellationToken);
    }

    /// <summary>Transition d'une alimentation sous le verrou de la caisse : ligne, historique et totaux, tout ou rien.</summary>
    private async Task<CashTransferResult> TransitionAsync(
        Guid boxId,
        Guid transferId,
        bool asHolder,
        CashTransferStatus target,
        Action<CashTransfer> apply,
        CancellationToken cancellationToken)
    {
        await CashWrites.RunAsync(db, async () =>
        {
            await AppLocks.AcquireAsync(db, CashLocks.Box(boxId), cancellationToken);
            var box = asHolder
                ? await access.HolderBoxAsync(boxId, cancellationToken)
                : await access.ManagedBoxAsync(boxId, cancellationToken);

            // La ligne est cherchee dans la caisse de la route (OWASP API1).
            var transfer = await db.CashTransfers.FirstOrDefaultAsync(
                    candidate => candidate.Id == transferId && candidate.CashBoxId == boxId && candidate.Kind == CashTransferKind.Funding, cancellationToken)
                ?? throw new NotFoundException();

            // Double appui : l'etat vise est deja atteint, rien a faire.
            if (transfer.Status == target)
            {
                return false;
            }

            box.EnsureOpen();
            apply(transfer);
            if (asHolder)
            {
                box.RecordHolderOperation(time.GetUtcNow());
            }

            await db.SaveChangesAsync(cancellationToken);

            await recalculator.RecomputeAsync(box, cancellationToken);
            await db.SaveChangesAsync(cancellationToken);
            return true;
        }, cancellationToken);

        return await ResultAsync(boxId, transferId, cancellationToken);
    }

    private async Task<CashTransferResult> ResultAsync(Guid boxId, Guid transferId, CancellationToken cancellationToken)
    {
        var transfer = await db.CashTransfers.AsNoTracking().FirstAsync(candidate => candidate.Id == transferId, cancellationToken);
        var box = await db.CashBoxes.AsNoTracking().FirstAsync(candidate => candidate.Id == boxId, cancellationToken);
        return new CashTransferResult(await projector.TransferAsync(transfer, cancellationToken), await projector.BoxAsync(box, cancellationToken));
    }
}

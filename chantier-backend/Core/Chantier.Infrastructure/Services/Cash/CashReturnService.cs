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

namespace Chantier.Infrastructure.Services.Cash;

/// <summary>
/// Restitutions (US-CAI-010) : le chef rend de l'argent, la direction confirme (jamais l'auteur). Une restitution a confirmer reduit le <b>disponible</b>
/// tout de suite, le <b>solde</b> seulement a la confirmation. Jamais plus que le disponible de la caisse. Tout s'ecrit sous le verrou de la caisse,
/// en une transaction ; un etat deja atteint est un double appui sans effet.
/// </summary>
public sealed class CashReturnService(
    ApplicationDbContext db,
    CashAccess access,
    CashBoxRecalculator recalculator,
    CashProjector projector,
    ISiteNumbering numbering,
    TimeProvider time) : ICashReturnService
{
    public Task<CashTransferCreationResult> AddAsync(
        Guid boxId, CreateCashReturnDto dto, CashActionContext? context = null, CancellationToken cancellationToken = default)
        => CreateAsync(boxId, dto, observed: false, context, cancellationToken);

    public Task<CashTransferCreationResult> AddObservedAsync(
        Guid boxId, CreateCashReturnDto dto, CashActionContext? context = null, CancellationToken cancellationToken = default)
        => CreateAsync(boxId, dto, observed: true, context, cancellationToken);

    public Task<CashTransferResult> ConfirmAsync(Guid boxId, Guid transferId, CashActionContext? context = null, CancellationToken cancellationToken = default)
    {
        context ??= CashActionContext.Api;
        return TransitionAsync(
            boxId,
            transferId,
            CashTransferStatus.Confirmed,
            actor: Actor.Direction,
            (box, transfer) =>
            {
                EnsureNotAuthor(transfer);
                var from = transfer.Status;
                transfer.Confirm(access.UserId, time.GetUtcNow());
                CashHistory.Transfer(db, transfer, CashEventType.Confirmed, context, from);
            },
            cancellationToken);
    }

    public async Task<CashTransferResult> DisputeAsync(
        Guid boxId, Guid transferId, string? reasonNote, CashActionContext? context = null, CancellationToken cancellationToken = default)
    {
        context ??= CashActionContext.Api;
        await access.RequireAsync(Permissions.CashBoxesManage, cancellationToken);

        var errors = new ErrorCollector();
        var note = CashRules.CheckRequiredText(reasonNote, CashRules.NoteMaxLength, "reasonNote", errors);
        errors.ThrowIfAny();

        return await TransitionAsync(
            boxId,
            transferId,
            CashTransferStatus.Disputed,
            Actor.Direction,
            (box, transfer) =>
            {
                EnsureNotAuthor(transfer);
                var from = transfer.Status;
                transfer.Dispute(ReasonRules.Other, note, receivedAmount: null, access.UserId, time.GetUtcNow());
                CashHistory.Transfer(db, transfer, CashEventType.Disputed, context, from, ReasonRules.Other, note);
            },
            cancellationToken);
    }

    public async Task<CashTransferResult> CancelAsync(
        Guid boxId, Guid transferId, string? reasonNote, CashActionContext? context = null, CancellationToken cancellationToken = default)
    {
        context ??= CashActionContext.Api;
        await access.RequireAsync(Permissions.CashBoxesView, cancellationToken);

        var errors = new ErrorCollector();
        var reason = CashRules.CheckRequiredText(reasonNote, CashRules.NoteMaxLength, "reasonNote", errors);
        errors.ThrowIfAny();

        return await TransitionAsync(
            boxId,
            transferId,
            CashTransferStatus.Cancelled,
            Actor.HolderOrDirection,
            (box, transfer) =>
            {
                // La direction n'annule que ce qu'elle a elle-meme contestee : jamais une restitution encore a confirmer.
                if (box.HolderUserId != access.UserId && transfer.Status != CashTransferStatus.Disputed)
                {
                    throw new ForbiddenException();
                }

                var from = transfer.Status;
                transfer.Cancel(reason, access.UserId, time.GetUtcNow());
                CashHistory.Transfer(db, transfer, CashEventType.Cancelled, context, from, reasonNote: reason);
            },
            cancellationToken);
    }

    private async Task<CashTransferCreationResult> CreateAsync(
        Guid boxId, CreateCashReturnDto dto, bool observed, CashActionContext? context, CancellationToken cancellationToken)
    {
        context = (context ?? CashActionContext.Api).WithDevice(dto.ClientCreatedAt);
        await access.RequireAsync(observed ? Permissions.CashBoxesManage : Permissions.CashBoxesUse, cancellationToken);

        var errors = new ErrorCollector();
        var clientId = CashTransferInput.CheckClientId(dto.ClientId, errors);
        var fields = CashTransferInput.Validate(dto.Fields, AlgeriaDate.Today(time), errors);
        if (observed && string.IsNullOrWhiteSpace(dto.Fields.Note))
        {
            errors.Add("reasonNote", "Expliquez pourquoi la direction constate cette restitution.");
        }

        errors.ThrowIfAny();

        var added = await CashWrites.RunAsync(db, async () =>
        {
            await AppLocks.AcquireAsync(db, CashLocks.Box(boxId), cancellationToken);
            var box = observed
                ? await access.ManagedBoxAsync(boxId, cancellationToken)
                : await access.HolderBoxAsync(boxId, cancellationToken);

            // Renvoi : la restitution existante, avant tout controle d'etat.
            if (await db.CashTransfers.FirstOrDefaultAsync(transfer => transfer.ClientId == clientId, cancellationToken) is { } known)
            {
                return known.CashBoxId == boxId && known.Kind == CashTransferKind.Return
                    ? (known.Id, Created: false)
                    : throw CashTransferInput.ClientIdAlreadyUsed();
            }

            box.EnsureOpen();

            // La direction ne constate pas une restitution de sa propre caisse.
            if (observed && box.HolderUserId == access.UserId)
            {
                throw new DomainRuleException(ErrorCodes.AutoControleInterdit, "Vous ne pouvez pas constater votre propre restitution.");
            }

            // On ne rend jamais plus que ce que la caisse a de disponible : les montants deja en cours de restitution sont deduits.
            if (fields.Amount > box.Available)
            {
                throw new DomainRuleException(ErrorCodes.MontantSuperieurAuDisponible, "Le montant dépasse le disponible de cette caisse.");
            }

            var number = await numbering.NextAsync(box.SiteId, NumberPrefixes.CashReturn, cancellationToken);
            var now = time.GetUtcNow();
            var transfer = observed
                ? CashTransfer.ObservedReturn(box, number, fields, clientId, dto.ClientCreatedAt, access.UserId, now)
                : CashTransfer.Return(box, number, fields, clientId, dto.ClientCreatedAt);
            db.CashTransfers.Add(transfer);
            CashHistory.Transfer(db, transfer, CashEventType.Created, context);
            if (observed)
            {
                CashHistory.Transfer(db, transfer, CashEventType.Confirmed, context, CashTransferStatus.AwaitingConfirmation);
            }
            else
            {
                box.RecordHolderOperation(now);
            }

            await db.SaveChangesAsync(cancellationToken);

            await recalculator.RecomputeAsync(box, cancellationToken);
            await db.SaveChangesAsync(cancellationToken);
            return (transfer.Id, Created: true);
        }, cancellationToken);

        return new CashTransferCreationResult(await ResultAsync(boxId, added.Id, cancellationToken), added.Created);
    }

    private enum Actor
    {
        Direction,
        HolderOrDirection,
    }

    /// <summary>Transition d'une restitution sous le verrou de la caisse : ligne, historique et totaux, tout ou rien.</summary>
    private async Task<CashTransferResult> TransitionAsync(
        Guid boxId,
        Guid transferId,
        CashTransferStatus target,
        Actor actor,
        Action<CashBox, CashTransfer> apply,
        CancellationToken cancellationToken)
    {
        await CashWrites.RunAsync(db, async () =>
        {
            await AppLocks.AcquireAsync(db, CashLocks.Box(boxId), cancellationToken);
            CashBox box;
            if (actor == Actor.Direction)
            {
                box = await access.ManagedBoxAsync(boxId, cancellationToken);
            }
            else
            {
                // Titulaire (Use) ou direction (Manage) : le droit depend de qui agit, jamais d'un 404 revelateur.
                box = await access.VisibleBoxAsync(boxId, cancellationToken);
                await access.RequireAsync(box.HolderUserId == access.UserId ? Permissions.CashBoxesUse : Permissions.CashBoxesManage, cancellationToken);
            }

            // La ligne est cherchee dans la caisse de la route (OWASP API1).
            var transfer = await db.CashTransfers.FirstOrDefaultAsync(
                    candidate => candidate.Id == transferId && candidate.CashBoxId == boxId && candidate.Kind == CashTransferKind.Return, cancellationToken)
                ?? throw new NotFoundException();

            // Double appui : l'etat vise est deja atteint, rien a faire.
            if (transfer.Status == target)
            {
                return false;
            }

            box.EnsureOpen();
            apply(box, transfer);
            if (box.HolderUserId == access.UserId)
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

    /// <summary>Jamais l'auteur lui-meme : la direction qui a constate ou le chef qui a saisi ne confirme pas sa propre remise.</summary>
    private void EnsureNotAuthor(CashTransfer transfer)
    {
        if (transfer.CreatedBy == access.UserId)
        {
            throw new DomainRuleException(ErrorCodes.AutoControleInterdit, "Vous ne pouvez pas confirmer votre propre remise.");
        }
    }

    private async Task<CashTransferResult> ResultAsync(Guid boxId, Guid transferId, CancellationToken cancellationToken)
    {
        var transfer = await db.CashTransfers.AsNoTracking().FirstAsync(candidate => candidate.Id == transferId, cancellationToken);
        var box = await db.CashBoxes.AsNoTracking().FirstAsync(candidate => candidate.Id == boxId, cancellationToken);
        return new CashTransferResult(await projector.TransferAsync(transfer, cancellationToken), await projector.BoxAsync(box, cancellationToken));
    }
}

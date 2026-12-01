using Chantier.Core.Entities.Materials;
using Chantier.Core.Exceptions;
using Chantier.Core.Materials;
using Chantier.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace Chantier.Infrastructure.Services.Materials;

/// <summary>
/// Libelles des statuts systeme et sous-statuts (global, ADR 0020). Un sous-statut modifie fait avancer la version des demandes qui le portent : le
/// telephone recoit son nouveau nom. L'index unique tranche les creations simultanees.
/// </summary>
public sealed class RequestStatusService(ApplicationDbContext db) : IRequestStatusService
{
    public async Task<RequestStatusCatalogResponse> GetAsync(bool includeInactive, CancellationToken cancellationToken = default)
    {
        var subStatuses = await db.RequestSubStatuses.AsNoTracking()
            .Where(subStatus => includeInactive || subStatus.IsActive)
            .ToListAsync(cancellationToken);

        return new RequestStatusCatalogResponse(
            await CustomisedAsync(cancellationToken),
            subStatuses
                // Dans l'ordre du flux (celui de l'enumeration), puis l'ordre choisi, puis le nom.
                .OrderBy(subStatus => subStatus.ParentStatus)
                .ThenBy(subStatus => subStatus.SortOrder)
                .ThenBy(subStatus => subStatus.NormalizedNameFr, StringComparer.Ordinal)
                .Select(RequestSubStatusResponse.From)
                .ToList());
    }

    public async Task<IReadOnlyList<RequestStatusSettingResponse>> CustomisedAsync(CancellationToken cancellationToken = default)
        => (await db.RequestStatusSettings.AsNoTracking()
                .Where(setting => setting.LabelFr != null || setting.LabelAr != null || setting.Color != null)
                .ToListAsync(cancellationToken))
            .OrderBy(setting => setting.Status)
            .Select(RequestStatusSettingResponse.From)
            .ToList();

    public async Task<RequestStatusSettingResponse> SaveSettingAsync(RequestStatus status, string? labelFr, string? labelAr, string? color, CancellationToken cancellationToken = default)
    {
        if (!Enum.IsDefined(status))
        {
            throw new NotFoundException();
        }

        var setting = await db.RequestStatusSettings.FirstOrDefaultAsync(candidate => candidate.Status == status, cancellationToken);
        if (setting is null)
        {
            setting = RequestStatusSetting.Create(status);
            db.RequestStatusSettings.Add(setting);
        }

        setting.Apply(labelFr, labelAr, color);
        try
        {
            await db.SaveChangesAsync(cancellationToken);
        }
        catch (DbUpdateException exception) when (exception is DbUpdateConcurrencyException || exception.IsUniqueViolation())
        {
            // Deux administrateurs au meme instant : le second relit et applique sa saisie.
            db.ChangeTracker.Clear();
            setting = await db.RequestStatusSettings.FirstAsync(candidate => candidate.Status == status, cancellationToken);
            setting.Apply(labelFr, labelAr, color);
            await db.SaveChangesAsync(cancellationToken);
        }

        return RequestStatusSettingResponse.From(setting);
    }

    public async Task<RequestSubStatusResponse> CreateAsync(RequestStatus parent, SubStatusInput input, CancellationToken cancellationToken = default)
    {
        var subStatus = RequestSubStatus.Create(parent, input);
        await EnsureNameFreeAsync(subStatus, cancellationToken);
        db.RequestSubStatuses.Add(subStatus);
        await SaveAsync(subStatus, cancellationToken);
        return RequestSubStatusResponse.From(subStatus);
    }

    public async Task<RequestSubStatusResponse> UpdateAsync(Guid subStatusId, string version, SubStatusInput input, CancellationToken cancellationToken = default)
    {
        var subStatus = await LoadAsync(subStatusId, cancellationToken);
        await ListRules.EnsureVersionAsync(subStatus, version, () => Task.FromResult<object>(RequestSubStatusResponse.From(subStatus)));

        subStatus.Update(input);
        await EnsureNameFreeAsync(subStatus, cancellationToken);
        await DbTransactions.RunAsync(db, async () =>
        {
            await SaveAsync(subStatus, cancellationToken);

            // Aucune valeur ne change : seule la version des lignes avance, pour que les telephones rechargent le nom et la couleur.
            await db.MaterialRequests
                .Where(request => request.SubStatusId == subStatusId)
                .ExecuteUpdateAsync(set => set.SetProperty(request => request.UpdatedAt, request => request.UpdatedAt), cancellationToken);
            return true;
        }, cancellationToken);

        return RequestSubStatusResponse.From(subStatus);
    }

    public async Task<RequestSubStatusResponse> SetActiveAsync(Guid subStatusId, bool active, CancellationToken cancellationToken = default)
    {
        var subStatus = await LoadAsync(subStatusId, cancellationToken);
        if (subStatus.IsActive != active)
        {
            if (active)
            {
                subStatus.Activate();
            }
            else
            {
                subStatus.Deactivate();
            }

            await SaveAsync(subStatus, cancellationToken);
        }

        return RequestSubStatusResponse.From(subStatus);
    }

    public async Task DeleteAsync(Guid subStatusId, CancellationToken cancellationToken = default)
    {
        var subStatus = await db.RequestSubStatuses.FirstOrDefaultAsync(candidate => candidate.Id == subStatusId, cancellationToken);
        if (subStatus is null)
        {
            return;
        }

        if (await db.MaterialRequests.AnyAsync(request => request.SubStatusId == subStatusId, cancellationToken))
        {
            throw new DomainRuleException(ErrorCodes.SousStatutUtilise, "Des demandes portent ce sous-statut : désactivez-le.");
        }

        db.RequestSubStatuses.Remove(subStatus);
        await SaveAsync(subStatus, cancellationToken);
    }

    private async Task<RequestSubStatus> LoadAsync(Guid subStatusId, CancellationToken cancellationToken)
        => await db.RequestSubStatuses.FirstOrDefaultAsync(subStatus => subStatus.Id == subStatusId, cancellationToken) ?? throw new NotFoundException();

    private async Task SaveAsync(RequestSubStatus subStatus, CancellationToken cancellationToken)
    {
        try
        {
            await db.SaveChangesAsync(cancellationToken);
        }
        catch (DbUpdateConcurrencyException)
        {
            await db.Entry(subStatus).ReloadAsync(cancellationToken);
            throw new ConflictException(RequestSubStatusResponse.From(subStatus));
        }
        catch (DbUpdateException exception) when (exception.IsUniqueViolation())
        {
            throw NameTaken();
        }
    }

    private async Task EnsureNameFreeAsync(RequestSubStatus subStatus, CancellationToken cancellationToken)
    {
        if (await db.RequestSubStatuses.AnyAsync(
            other => other.ParentStatus == subStatus.ParentStatus && other.NormalizedNameFr == subStatus.NormalizedNameFr && other.Id != subStatus.Id,
            cancellationToken))
        {
            throw NameTaken();
        }
    }

    private static DomainRuleException NameTaken() => new(ErrorCodes.SousStatutExistant, "Un sous-statut de même nom existe déjà pour ce statut.");
}

using Chantier.Core.Entities.Payroll;
using Chantier.Core.Exceptions;
using Chantier.Core.Materials;
using Chantier.Core.Payroll;
using Chantier.Core.Works;
using Chantier.Infrastructure.Persistence;
using Chantier.Infrastructure.Services.Materials;
using Microsoft.EntityFrameworkCore;

namespace Chantier.Infrastructure.Services.Payroll;

/// <summary>Prix par defaut des unites (global). L'index unique tranche les creations simultanees. Prix jamais dans les logs.</summary>
public sealed class UnitRateService(ApplicationDbContext db) : IUnitRateService
{
    public async Task<IReadOnlyList<UnitRateResponse>> ListAsync(CancellationToken cancellationToken = default)
        => (await db.UnitRates.AsNoTracking().ToListAsync(cancellationToken))
            .OrderBy(rate => rate.Unit)
            .Select(ToResponse)
            .ToList();

    public async Task<UnitRateResponse> CreateAsync(MeasureUnit? unit, decimal? unitPrice, CancellationToken cancellationToken = default)
    {
        var rate = UnitRate.Create(unit, unitPrice);
        if (await db.UnitRates.AnyAsync(other => other.Unit == rate.Unit, cancellationToken))
        {
            throw AlreadyPriced();
        }

        db.UnitRates.Add(rate);
        await SaveAsync(rate, cancellationToken);
        return ToResponse(rate);
    }

    public async Task<UnitRateResponse> UpdateAsync(
        Guid unitRateId, string version, decimal? unitPrice, CancellationToken cancellationToken = default)
    {
        var rate = await db.UnitRates.FirstOrDefaultAsync(candidate => candidate.Id == unitRateId, cancellationToken)
            ?? throw new NotFoundException();
        await ListRules.EnsureVersionAsync(rate, version, () => Task.FromResult<object>(ToResponse(rate)));

        rate.SetPrice(unitPrice);
        await SaveAsync(rate, cancellationToken);
        return ToResponse(rate);
    }

    public async Task DeleteAsync(Guid unitRateId, CancellationToken cancellationToken = default)
    {
        var rate = await db.UnitRates.FirstOrDefaultAsync(candidate => candidate.Id == unitRateId, cancellationToken);
        if (rate is null)
        {
            return;
        }

        db.UnitRates.Remove(rate);
        await SaveAsync(rate, cancellationToken);
    }

    private async Task SaveAsync(UnitRate rate, CancellationToken cancellationToken)
    {
        try
        {
            await db.SaveChangesAsync(cancellationToken);
        }
        catch (DbUpdateConcurrencyException)
        {
            await db.Entry(rate).ReloadAsync(cancellationToken);
            throw new ConflictException(ToResponse(rate));
        }
        catch (DbUpdateException exception) when (exception.IsUniqueViolation())
        {
            throw AlreadyPriced();
        }
    }

    private static UnitRateResponse ToResponse(UnitRate rate)
        => new(rate.Id, rate.Unit, DecimalScale.Normalize(rate.UnitPrice), rate.Version);

    private static DomainRuleException AlreadyPriced()
        => new(ErrorCodes.PrixUniteExistant, "Cette unité a déjà un prix par défaut.");
}

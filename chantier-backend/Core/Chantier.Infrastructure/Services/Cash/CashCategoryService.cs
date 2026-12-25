using Chantier.Core.Cash;
using Chantier.Core.Entities.Cash;
using Chantier.Core.Exceptions;
using Chantier.Infrastructure.Persistence;
using Chantier.Infrastructure.Services.Materials;
using Microsoft.EntityFrameworkCore;

namespace Chantier.Infrastructure.Services.Cash;

/// <summary>Catégories de dépense (globales). L'index unique sur le nom normalisé tranche les créations simultanées.</summary>
public sealed class CashCategoryService(ApplicationDbContext db) : ICashCategoryService
{
    /// <summary>Écart entre deux rangs : on peut en insérer un entre deux plus tard.</summary>
    private const int SortStep = 10;

    public async Task<CashCategoryResponse> CreateAsync(CashCategoryInput input, CancellationToken cancellationToken = default)
    {
        var last = await db.CashCategories.MaxAsync(category => (int?)category.SortOrder, cancellationToken) ?? 0;
        var category = CashCategory.Create(input, input.SortOrder ?? last + SortStep);
        await EnsureNameFreeAsync(category.NormalizedName, null, cancellationToken);

        db.CashCategories.Add(category);
        await SaveAsync(category, cancellationToken);
        return CashCategoryResponse.From(category);
    }

    public async Task<CashCategoryResponse> UpdateAsync(Guid categoryId, UpdateCashCategoryDto dto, CancellationToken cancellationToken = default)
    {
        var category = await LoadAsync(categoryId, cancellationToken);
        await ListRules.EnsureVersionAsync(category, dto.Version, () => Task.FromResult<object>(CashCategoryResponse.From(category)));

        category.Update(dto.Data);
        await EnsureNameFreeAsync(category.NormalizedName, category.Id, cancellationToken);
        await SaveAsync(category, cancellationToken);
        return CashCategoryResponse.From(category);
    }

    public async Task<CashCategoryResponse> SetActiveAsync(Guid categoryId, bool active, CancellationToken cancellationToken = default)
    {
        var category = await LoadAsync(categoryId, cancellationToken);
        if (category.IsActive != active)
        {
            if (active)
            {
                category.Activate();
            }
            else
            {
                category.Deactivate();
            }

            await SaveAsync(category, cancellationToken);
        }

        return CashCategoryResponse.From(category);
    }

    private async Task<CashCategory> LoadAsync(Guid categoryId, CancellationToken cancellationToken)
        => await db.CashCategories.FirstOrDefaultAsync(category => category.Id == categoryId, cancellationToken) ?? throw new NotFoundException();

    private async Task SaveAsync(CashCategory category, CancellationToken cancellationToken)
    {
        try
        {
            await db.SaveChangesAsync(cancellationToken);
        }
        catch (DbUpdateConcurrencyException)
        {
            await db.Entry(category).ReloadAsync(cancellationToken);
            throw new ConflictException(CashCategoryResponse.From(category));
        }
        catch (DbUpdateException exception) when (exception.IsUniqueViolation())
        {
            throw NameTaken();
        }
    }

    private async Task EnsureNameFreeAsync(string normalizedName, Guid? exceptId, CancellationToken cancellationToken)
    {
        if (await db.CashCategories.AnyAsync(category => category.NormalizedName == normalizedName && category.Id != exceptId, cancellationToken))
        {
            throw NameTaken();
        }
    }

    private static DomainRuleException NameTaken() => new(ErrorCodes.CategorieExistante, "Une catégorie de même nom existe déjà.");
}

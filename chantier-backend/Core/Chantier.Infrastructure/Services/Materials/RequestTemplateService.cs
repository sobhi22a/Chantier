using Chantier.Core.Entities.Common;
using Chantier.Core.Entities.Materials;
using Chantier.Core.Exceptions;
using Chantier.Core.Materials;
using Chantier.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;

namespace Chantier.Infrastructure.Services.Materials;

/// <summary>Modeles de demande (ADR 0021) : chaque ligne est validee comme une ligne de demande ; l'index unique tranche les creations simultanees.</summary>
public sealed class RequestTemplateService(ApplicationDbContext db, IOptions<MaterialsOptions> options, TimeProvider time) : IRequestTemplateService
{
    public async Task<IReadOnlyList<RequestTemplateResponse>> ListAsync(CancellationToken cancellationToken = default)
    {
        var templates = await db.RequestTemplates.AsNoTracking().OrderBy(template => template.NormalizedName).ToListAsync(cancellationToken);
        return await ToResponsesAsync(templates, cancellationToken);
    }

    public async Task<RequestTemplateResponse> CreateAsync(string? name, IReadOnlyList<RequestTemplateLineInput> lines, CancellationToken cancellationToken = default)
    {
        var cleaned = string.IsNullOrWhiteSpace(name) ? null : name.Trim();
        if (cleaned is null || cleaned.Length > RequestTemplate.NameMaxLength)
        {
            throw new Core.Exceptions.ValidationException(
                "name", cleaned is null ? "Le nom est obligatoire." : $"Trop long ({RequestTemplate.NameMaxLength} caractères au maximum).");
        }

        if (lines.Count is 0 or > RequestGroup.MaxLines)
        {
            throw new Core.Exceptions.ValidationException("lines", $"Un modèle porte sur 1 à {RequestGroup.MaxLines} produits.");
        }

        var template = RequestTemplate.Create(cleaned, await ValidateLinesAsync(lines, cancellationToken));
        if (await db.RequestTemplates.AnyAsync(other => other.NormalizedName == template.NormalizedName, cancellationToken))
        {
            throw NameTaken();
        }

        db.RequestTemplates.Add(template);
        try
        {
            await db.SaveChangesAsync(cancellationToken);
        }
        catch (DbUpdateException exception) when (exception.IsUniqueViolation())
        {
            throw NameTaken();
        }

        return (await ToResponsesAsync([template], cancellationToken))[0];
    }

    public async Task DeleteAsync(Guid templateId, CancellationToken cancellationToken = default)
    {
        var template = await db.RequestTemplates.FirstOrDefaultAsync(candidate => candidate.Id == templateId, cancellationToken);
        if (template is null)
        {
            return;
        }

        db.RequestTemplates.Remove(template);
        await db.SaveChangesAsync(cancellationToken);
    }

    private async Task<List<RequestTemplateLine>> ValidateLinesAsync(IReadOnlyList<RequestTemplateLineInput> lines, CancellationToken cancellationToken)
    {
        var accepted = new List<RequestTemplateLine>(lines.Count);
        for (var index = 0; index < lines.Count; index++)
        {
            var line = lines[index];
            Product? product = null;
            if (line.ProductId is { } productId)
            {
                product = await db.Products.AsNoTracking().FirstOrDefaultAsync(candidate => candidate.Id == productId, cancellationToken)
                    ?? throw new Core.Exceptions.ValidationException($"lines[{index}].productId", "Ce produit n'existe pas dans le catalogue.");
            }

            try
            {
                // Memes regles qu'une ligne de demande ; la date de besoin, propre a chaque demande, n'est pas gardee dans le modele.
                var valid = RequestRules.Validate(
                    new RequestFields(line.ProductId, line.FreeProductName, line.QuantityValue, line.Unit, null, AlgeriaDate.Today(time), null, null),
                    product,
                    options.Value);
                accepted.Add(new RequestTemplateLine(valid.ProductId, valid.FreeProductName, valid.Quantity.Value, valid.Quantity.Unit));
            }
            catch (Core.Exceptions.ValidationException exception)
            {
                throw new Core.Exceptions.ValidationException(
                    exception.Errors.ToDictionary(entry => $"lines[{index}].{entry.Key}", entry => entry.Value), exception.Code);
            }
            catch (DomainRuleException exception)
            {
                throw new DomainRuleException(exception.Code, exception.Message) { Errors = new Dictionary<string, string[]> { [$"lines[{index}]"] = [exception.Code] } };
            }
        }

        return accepted;
    }

    private async Task<List<RequestTemplateResponse>> ToResponsesAsync(IReadOnlyCollection<RequestTemplate> templates, CancellationToken cancellationToken)
    {
        var productIds = templates.SelectMany(template => template.Lines).Select(line => line.ProductId).OfType<Guid>().Distinct().ToList();
        var products = await db.Products.AsNoTracking()
            .Where(product => productIds.Contains(product.Id))
            .ToDictionaryAsync(product => product.Id, cancellationToken);

        return templates
            .Select(template => new RequestTemplateResponse(
                template.Id,
                template.Name,
                template.Lines
                    .Select(line =>
                    {
                        var product = line.ProductId is { } id ? products.GetValueOrDefault(id) : null;
                        return new RequestTemplateLineResponse(
                            new ProductRefResponse(line.ProductId, product?.NameFr, product?.NameAr, line.FreeProductName),
                            Quantity.Of(line.Quantity, line.Unit),
                            line.ProductId is null || product?.IsActive == true);
                    })
                    .ToList()))
            .ToList();
    }

    private static DomainRuleException NameTaken() => new(ErrorCodes.ModeleExistant, "Un modèle de même nom existe déjà.");
}

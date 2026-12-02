using System.Globalization;
using System.Text.Json;
using System.Text.Json.Serialization;
using Chantier.Core.Entities.Materials;
using Chantier.Core.Entities.Sites;
using Chantier.Core.Entities.Sync;
using Chantier.Core.Materials;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.ChangeTracking;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Microsoft.EntityFrameworkCore.Storage.ValueConversion;

namespace Chantier.Infrastructure.Persistence.Configurations;

/// <summary>Unite stockee par son code stable (<c>sac</c>, <c>m3</c>...) et non par le nom de l'enumeration : meme texte en base, en JSON et dans les vecteurs.</summary>
public sealed class MeasureUnitConverter()
    : ValueConverter<MeasureUnit, string>(unit => MeasureUnits.Code(unit), code => Parse(code))
{
    private static MeasureUnit Parse(string code)
        => MeasureUnits.TryParse(code, out var unit) ? unit : throw new InvalidOperationException("Code d'unité inconnu en base.");
}

public sealed class ProductConfiguration : BasicEntityConfiguration<Product>
{
    public override void Configure(EntityTypeBuilder<Product> builder)
    {
        base.Configure(builder);

        builder.ToTable("Products");

        builder.Property(product => product.NameFr).HasMaxLength(Product.NameMaxLength).IsRequired();
        builder.Property(product => product.NameAr).HasMaxLength(Product.NameMaxLength);
        builder.Property(product => product.NormalizedNameFr).HasMaxLength(Product.NameMaxLength * 2).IsRequired();
        builder.Property(product => product.DefaultUnit).HasConversion(new MeasureUnitConverter()).HasMaxLength(10);
        builder.Property(product => product.BagMassKg).HasPrecision(9, 3);

        // Unites autorisees : codes separes par des virgules (« sac,t,kg »), jamais de texte libre.
        builder.Property(product => product.AllowedUnits)
            .HasConversion(
                units => string.Join(',', units.Select(MeasureUnits.Code)),
                text => ParseUnits(text),
                new ValueComparer<IReadOnlyList<MeasureUnit>>(
                    (left, right) => left!.SequenceEqual(right!),
                    units => units.Aggregate(0, (hash, unit) => HashCode.Combine(hash, unit)),
                    units => units.ToList()))
            .HasMaxLength(100)
            .IsRequired();

        // Prix par unite : « sac:780.00,m3:3500.00 » ; ils ne se lisent qu'avec leur produit et changent sa version.
        builder.Property(product => product.UnitPrices)
            .HasConversion(
                prices => string.Join(',', prices.Select(price => $"{MeasureUnits.Code(price.Unit)}:{price.Price.ToString("0.00", CultureInfo.InvariantCulture)}")),
                text => ParsePrices(text),
                new ValueComparer<IReadOnlyList<ProductUnitPrice>>(
                    (left, right) => left!.SequenceEqual(right!),
                    prices => prices.Aggregate(0, (hash, price) => HashCode.Combine(hash, price)),
                    prices => prices.ToList()))
            .HasMaxLength(300)
            .IsRequired();

        // Unicite du nom sans tenir compte de la casse, des accents ni des espaces superflus.
        builder.HasIndex(product => product.NormalizedNameFr).IsUnique().HasFilter("[DeletedAt] IS NULL");
        builder.HasIndex(product => new { product.Category, product.IsActive });
        builder.HasIndex(product => product.RowVersion);
    }

    private static IReadOnlyList<MeasureUnit> ParseUnits(string text)
        => text.Split(',', StringSplitOptions.RemoveEmptyEntries).Select(ParseUnit).ToList();

    private static IReadOnlyList<ProductUnitPrice> ParsePrices(string text)
        => text.Split(',', StringSplitOptions.RemoveEmptyEntries)
            .Select(item => item.Split(':'))
            .Select(parts => new ProductUnitPrice(ParseUnit(parts[0]), decimal.Parse(parts[1], CultureInfo.InvariantCulture)))
            .ToList();

    private static MeasureUnit ParseUnit(string code)
        => MeasureUnits.TryParse(code, out var unit) ? unit : throw new InvalidOperationException("Code d'unité inconnu en base.");
}

public sealed class SupplierConfiguration : BasicEntityConfiguration<Supplier>
{
    public override void Configure(EntityTypeBuilder<Supplier> builder)
    {
        base.Configure(builder);

        builder.ToTable("Suppliers");

        builder.Property(supplier => supplier.Name).HasMaxLength(Supplier.NameMaxLength).IsRequired();
        builder.Property(supplier => supplier.NormalizedName).HasMaxLength(Supplier.NameMaxLength * 2).IsRequired();
        builder.Property(supplier => supplier.Phone).HasMaxLength(30);
        builder.PrimitiveCollection(supplier => supplier.ProductIds);

        builder.HasIndex(supplier => supplier.NormalizedName).IsUnique().HasFilter("[DeletedAt] IS NULL");
        builder.HasIndex(supplier => supplier.RowVersion);
    }
}

public sealed class MaterialRequestConfiguration : BasicEntityConfiguration<MaterialRequest>
{
    private const int NumberMaxLength = 20;

    public override void Configure(EntityTypeBuilder<MaterialRequest> builder)
    {
        base.Configure(builder);

        builder.ToTable("MaterialRequests", table => table.HasCheckConstraint(
            "CK_MaterialRequests_Product",
            "[ProductId] IS NOT NULL OR [FreeProductName] IS NOT NULL"));

        builder.Property(request => request.SiteId).IsRequired();
        builder.Property(request => request.Number).HasMaxLength(NumberMaxLength).IsRequired();
        builder.Property(request => request.FreeProductName).HasMaxLength(100);
        builder.Property(request => request.QuantityValue).HasColumnName("Quantity").HasPrecision(18, 3);
        builder.Property(request => request.Unit).HasConversion(new MeasureUnitConverter()).HasMaxLength(10);
        builder.Property(request => request.Note).HasMaxLength(200);
        builder.Property(request => request.StatusReasonCode).HasMaxLength(50);
        builder.Property(request => request.StatusReasonNote).HasMaxLength(200);
        builder.Property(request => request.ReceivedQuantity).HasPrecision(18, 3);

        builder.HasOne<Site>().WithMany().HasForeignKey(request => request.SiteId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<Product>().WithMany().HasForeignKey(request => request.ProductId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<Zone>().WithMany().HasForeignKey(request => request.ZoneId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<RequestGroup>().WithMany().HasForeignKey(request => request.GroupId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<RequestSubStatus>().WithMany().HasForeignKey(request => request.SubStatusId).OnDelete(DeleteBehavior.Restrict);
        builder.HasIndex(request => request.SubStatusId);

        // Un rang par demande, jamais reutilise.
        builder.HasIndex(request => new { request.GroupId, request.LineNumber }).IsUnique();

        // Numero unique par chantier ; idempotence de la creation hors ligne (un renvoi du meme clientId ne cree rien).
        builder.HasIndex(request => new { request.SiteId, request.Number }).IsUnique().HasFilter("[DeletedAt] IS NULL");
        builder.HasIndex(request => new { request.SiteId, request.ClientId }).IsUnique().HasFilter("[ClientId] IS NOT NULL");

        // Listes et vues du suivi ; recherche de doublon ; curseur de synchronisation.
        builder.HasIndex(request => new { request.SiteId, request.Status, request.Priority, request.NeededBy });
        builder.HasIndex(request => new { request.SiteId, request.ProductId, request.ZoneId, request.Status });
        builder.HasIndex(request => new { request.SiteId, request.RowVersion });

        // Pull d'un utilisateur qui voit tous les chantiers (Admin) : aucun filtre de chantier, donc un index qui commence par la version (R2-08).
        builder.HasIndex(request => request.RowVersion);
    }
}

public sealed class RequestGroupConfiguration : BasicEntityConfiguration<RequestGroup>
{
    public override void Configure(EntityTypeBuilder<RequestGroup> builder)
    {
        base.Configure(builder);

        builder.ToTable("RequestGroups");

        builder.Property(group => group.SiteId).IsRequired();
        builder.Property(group => group.Number).HasMaxLength(RequestGroup.NumberMaxLength).IsRequired();
        builder.Property(group => group.Note).HasMaxLength(RequestGroup.NoteMaxLength);

        builder.HasOne<Site>().WithMany().HasForeignKey(group => group.SiteId).OnDelete(DeleteBehavior.Restrict);

        builder.HasIndex(group => new { group.SiteId, group.Number }).IsUnique().HasFilter("[DeletedAt] IS NULL");

        // Idempotence de la creation groupee et rattachement des lignes saisies hors ligne.
        builder.HasIndex(group => new { group.SiteId, group.ClientId }).IsUnique().HasFilter("[ClientId] IS NOT NULL");
        builder.HasIndex(group => new { group.SiteId, group.RowVersion });
        builder.HasIndex(group => group.RowVersion);
    }
}

public sealed class RequestSubStatusConfiguration : BasicEntityConfiguration<RequestSubStatus>
{
    public override void Configure(EntityTypeBuilder<RequestSubStatus> builder)
    {
        base.Configure(builder);

        builder.ToTable("RequestSubStatuses");

        builder.Property(subStatus => subStatus.NameFr).HasMaxLength(RequestSubStatus.NameMaxLength).IsRequired();
        builder.Property(subStatus => subStatus.NameAr).HasMaxLength(RequestSubStatus.NameMaxLength);
        builder.Property(subStatus => subStatus.NormalizedNameFr).HasMaxLength(RequestSubStatus.NameMaxLength).IsRequired();
        builder.Property(subStatus => subStatus.Color).HasMaxLength(StatusColors.MaxLength).IsRequired();

        builder.HasIndex(subStatus => new { subStatus.ParentStatus, subStatus.NormalizedNameFr }).IsUnique().HasFilter("[DeletedAt] IS NULL");
    }
}

public sealed class RequestTemplateConfiguration : BasicEntityConfiguration<RequestTemplate>
{
    private static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web) { Converters = { new JsonStringEnumConverter() } };

    public override void Configure(EntityTypeBuilder<RequestTemplate> builder)
    {
        base.Configure(builder);

        builder.ToTable("RequestTemplates");

        builder.Property(template => template.Name).HasMaxLength(RequestTemplate.NameMaxLength).IsRequired();
        builder.Property(template => template.NormalizedName).HasMaxLength(RequestTemplate.NameMaxLength * 2).IsRequired();

        // « [{productId, freeProductName, quantity, unit}] » : les lignes ne se lisent qu'avec leur modele.
        builder.Property(template => template.Lines)
            .HasConversion(
                lines => JsonSerializer.Serialize(lines, Json),
                text => JsonSerializer.Deserialize<List<RequestTemplateLine>>(text, Json) ?? new List<RequestTemplateLine>(),
                new ValueComparer<IReadOnlyList<RequestTemplateLine>>(
                    (left, right) => ReferenceEquals(left, right) || (left != null && right != null && left.SequenceEqual(right)),
                    lines => lines.Aggregate(0, (hash, line) => HashCode.Combine(hash, line)),
                    lines => lines.ToList()))
            .IsRequired();

        builder.HasIndex(template => template.NormalizedName).IsUnique().HasFilter("[DeletedAt] IS NULL");
    }
}

public sealed class RequestStatusSettingConfiguration : BasicEntityConfiguration<RequestStatusSetting>
{
    public override void Configure(EntityTypeBuilder<RequestStatusSetting> builder)
    {
        base.Configure(builder);

        builder.ToTable("RequestStatusSettings");

        builder.Property(setting => setting.LabelFr).HasMaxLength(RequestStatusSetting.LabelMaxLength);
        builder.Property(setting => setting.LabelAr).HasMaxLength(RequestStatusSetting.LabelMaxLength);
        builder.Property(setting => setting.Color).HasMaxLength(StatusColors.MaxLength);

        builder.HasIndex(setting => setting.Status).IsUnique().HasFilter("[DeletedAt] IS NULL");
    }
}

public sealed class MaterialOrderConfiguration : BasicEntityConfiguration<MaterialOrder>
{
    public override void Configure(EntityTypeBuilder<MaterialOrder> builder)
    {
        base.Configure(builder);

        builder.ToTable("MaterialOrders");

        builder.Property(order => order.SiteId).IsRequired();
        builder.Property(order => order.UnitPrice).HasPrecision(18, 2);
        builder.Property(order => order.Amount).HasPrecision(18, 2);
        builder.Property(order => order.PriceUnit).HasConversion(new MeasureUnitConverter()).HasMaxLength(10);
        builder.Property(order => order.PriceBagMassKg).HasPrecision(9, 3);
        builder.Ignore(order => order.FrozenPrice);
        builder.Property(order => order.PurchaseOrderNumber).HasMaxLength(MaterialOrder.PurchaseOrderNumberMaxLength);
        builder.Property(order => order.Note).HasMaxLength(200);
        builder.Property(order => order.CancelReasonCode).HasMaxLength(50);
        builder.Property(order => order.CancelReasonNote).HasMaxLength(200);

        builder.HasOne<Site>().WithMany().HasForeignKey(order => order.SiteId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<MaterialRequest>().WithMany().HasForeignKey(order => order.RequestId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<Supplier>().WithMany().HasForeignKey(order => order.SupplierId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<PurchaseOrder>().WithMany().HasForeignKey(order => order.PurchaseOrderId).OnDelete(DeleteBehavior.Restrict);
        builder.HasIndex(order => order.PurchaseOrderId);

        // Une seule commande active par demande (COMMANDE_EXISTANTE) : une commande annulee libere la demande.
        builder.HasIndex(order => order.RequestId).IsUnique().HasFilter("[DeletedAt] IS NULL AND [CancelledAt] IS NULL");

        // Idempotence de la creation (meme clientId renvoye : meme commande).
        builder.HasIndex(order => new { order.SiteId, order.ClientId }).IsUnique().HasFilter("[ClientId] IS NOT NULL");
        builder.HasIndex(order => new { order.SiteId, order.RowVersion });
    }
}

public sealed class PurchaseOrderConfiguration : BasicEntityConfiguration<PurchaseOrder>
{
    public override void Configure(EntityTypeBuilder<PurchaseOrder> builder)
    {
        base.Configure(builder);

        builder.ToTable("PurchaseOrders");

        builder.Property(order => order.SiteId).IsRequired();
        builder.Property(order => order.Number).HasMaxLength(PurchaseOrder.NumberMaxLength).IsRequired();

        builder.HasOne<Site>().WithMany().HasForeignKey(order => order.SiteId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<Supplier>().WithMany().HasForeignKey(order => order.SupplierId).OnDelete(DeleteBehavior.Restrict);

        // Un numero par chantier, jamais reutilise : unique SANS filtre, lignes supprimees comprises. La base refuse un doublon meme hors de l'application.
        builder.HasIndex(order => new { order.SiteId, order.Number }).IsUnique();

        // Idempotence de la commande groupee (meme clientId renvoye : meme bon).
        builder.HasIndex(order => new { order.SiteId, order.ClientId }).IsUnique().HasFilter("[ClientId] IS NOT NULL");
        builder.HasIndex(order => new { order.SiteId, order.RowVersion });
        builder.HasIndex(order => order.RowVersion);
    }
}

public sealed class DeliveryConfiguration : BasicEntityConfiguration<Delivery>
{
    private const int NumberMaxLength = 20;

    public override void Configure(EntityTypeBuilder<Delivery> builder)
    {
        base.Configure(builder);

        builder.ToTable("Deliveries", table =>
        {
            table.HasCheckConstraint("CK_Deliveries_Product", "[ProductId] IS NOT NULL OR [FreeProductName] IS NOT NULL");
            table.HasCheckConstraint("CK_Deliveries_Supplier", "[SupplierId] IS NOT NULL OR [FreeSupplierName] IS NOT NULL");
        });

        builder.Property(delivery => delivery.SiteId).IsRequired();
        builder.Property(delivery => delivery.Number).HasMaxLength(NumberMaxLength).IsRequired();
        builder.Property(delivery => delivery.FreeSupplierName).HasMaxLength(100);
        builder.Property(delivery => delivery.FreeProductName).HasMaxLength(100);
        builder.Property(delivery => delivery.QuantityValue).HasColumnName("Quantity").HasPrecision(18, 3);
        builder.Property(delivery => delivery.Unit).HasConversion(new MeasureUnitConverter()).HasMaxLength(10);
        builder.Property(delivery => delivery.QuantityInRequestUnit).HasPrecision(18, 3);
        builder.Property(delivery => delivery.DeliveryNoteNumber).HasMaxLength(30);
        builder.Property(delivery => delivery.ReserveReasonCode).HasMaxLength(50);
        builder.Property(delivery => delivery.ReserveNote).HasMaxLength(200);
        builder.Property(delivery => delivery.CancelReasonCode).HasMaxLength(50);
        builder.Property(delivery => delivery.CancelReasonNote).HasMaxLength(200);
        builder.Property(delivery => delivery.UnitPrice).HasPrecision(18, 2);
        builder.Property(delivery => delivery.Amount).HasPrecision(18, 2);

        builder.HasOne<Site>().WithMany().HasForeignKey(delivery => delivery.SiteId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<MaterialRequest>().WithMany().HasForeignKey(delivery => delivery.RequestId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<Supplier>().WithMany().HasForeignKey(delivery => delivery.SupplierId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<Product>().WithMany().HasForeignKey(delivery => delivery.ProductId).OnDelete(DeleteBehavior.Restrict);

        // Numero unique par chantier ; idempotence de la creation hors ligne.
        builder.HasIndex(delivery => new { delivery.SiteId, delivery.Number }).IsUnique().HasFilter("[DeletedAt] IS NULL");
        builder.HasIndex(delivery => new { delivery.SiteId, delivery.ClientId }).IsUnique().HasFilter("[ClientId] IS NOT NULL");

        // Recalcul d'une demande ; livraisons a traiter (non rattachees) ; doublon de BL ; liste par date ; curseur de synchronisation.
        builder.HasIndex(delivery => new { delivery.SiteId, delivery.RequestId, delivery.Status });
        builder.HasIndex(delivery => new { delivery.SiteId, delivery.Status }).HasFilter("[RequestId] IS NULL");
        builder.HasIndex(delivery => new { delivery.SiteId, delivery.SupplierId, delivery.ProductId, delivery.DeliveryNoteNumber });
        builder.HasIndex(delivery => new { delivery.SiteId, delivery.DeliveryDate });
        builder.HasIndex(delivery => new { delivery.SiteId, delivery.RowVersion });
        builder.HasIndex(delivery => delivery.RowVersion);
    }
}

public sealed class PhotoConfiguration : BasicEntityConfiguration<Photo>
{
    public override void Configure(EntityTypeBuilder<Photo> builder)
    {
        base.Configure(builder);

        // ADR 0025 : une photo a exactement un lien, un bon de livraison ou une depense de caisse.
        builder.ToTable("Photos", table => table.HasCheckConstraint(
            "CK_Photos_OneLink",
            "([DeliveryId] IS NOT NULL AND [CashExpenseId] IS NULL) OR ([DeliveryId] IS NULL AND [CashExpenseId] IS NOT NULL)"));

        builder.Property(photo => photo.SiteId).IsRequired();
        builder.Property(photo => photo.ContentType).HasMaxLength(50).IsRequired();
        builder.Property(photo => photo.Sha256).HasMaxLength(64).IsFixedLength().IsRequired();
        builder.Property(photo => photo.StorageKey).HasMaxLength(200);

        builder.HasOne<Site>().WithMany().HasForeignKey(photo => photo.SiteId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<Delivery>().WithMany().HasForeignKey(photo => photo.DeliveryId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<Chantier.Core.Entities.Cash.CashExpense>().WithMany().HasForeignKey(photo => photo.CashExpenseId).OnDelete(DeleteBehavior.Restrict);

        builder.HasIndex(photo => new { photo.SiteId, photo.ClientId }).IsUnique().HasFilter("[ClientId] IS NOT NULL");
        builder.HasIndex(photo => photo.DeliveryId);
        builder.HasIndex(photo => photo.CashExpenseId);
        builder.HasIndex(photo => new { photo.SiteId, photo.RowVersion });
        builder.HasIndex(photo => photo.RowVersion);
    }
}

public sealed class MaterialEventConfiguration : BasicEntityConfiguration<MaterialEvent>
{
    private static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web);

    public override void Configure(EntityTypeBuilder<MaterialEvent> builder)
    {
        base.Configure(builder);

        builder.ToTable("MaterialEvents");

        builder.Property(materialEvent => materialEvent.ReasonCode).HasMaxLength(50);
        builder.Property(materialEvent => materialEvent.ReasonNote).HasMaxLength(MaterialEvent.ReasonNoteMaxLength);

        // « [{field, old, new}] » : jamais un prix (les modifications commerciales ont leur type dedie).
        builder.Property(materialEvent => materialEvent.Changes)
            .HasConversion(
                changes => changes == null ? null : JsonSerializer.Serialize(changes, Json),
                text => text == null ? null : JsonSerializer.Deserialize<List<FieldChange>>(text, Json),
                new ValueComparer<IReadOnlyList<FieldChange>?>(
                    (left, right) => ReferenceEquals(left, right) || (left != null && right != null && left.SequenceEqual(right)),
                    changes => changes == null ? 0 : changes.Aggregate(0, (hash, change) => HashCode.Combine(hash, change)),
                    changes => changes == null ? null : changes.ToList()));

        builder.HasIndex(materialEvent => new { materialEvent.SubjectType, materialEvent.SubjectId, materialEvent.CreatedAt });
        builder.HasIndex(materialEvent => materialEvent.SiteId);
    }
}

public sealed class SyncOperationLogConfiguration : IEntityTypeConfiguration<SyncOperationLog>
{
    public void Configure(EntityTypeBuilder<SyncOperationLog> builder)
    {
        builder.ToTable("SyncOperationLogs");

        // Cle = identifiant de l'operation genere par le telephone : un renvoi retrouve son resultat.
        builder.HasKey(log => log.ClientId);
        builder.Property(log => log.ClientId).ValueGeneratedNever();
        builder.Property(log => log.Entity).HasMaxLength(30).IsRequired();
        builder.Property(log => log.Operation).HasMaxLength(30).IsRequired();
        builder.Property(log => log.Outcome).HasMaxLength(20).IsRequired();
        builder.Property(log => log.Code).HasMaxLength(50);
        builder.Property(log => log.ConflictFields).HasMaxLength(200);

        // Purge des operations anciennes (comme les pierres tombales).
        builder.HasIndex(log => log.CreatedAt);
    }
}

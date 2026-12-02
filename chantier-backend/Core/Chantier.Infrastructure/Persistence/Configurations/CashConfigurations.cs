using System.Text.Json;
using Chantier.Core.Cash;
using Chantier.Core.Entities.Cash;
using Chantier.Core.Entities.Identity;
using Chantier.Core.Entities.Sites;
using Chantier.Core.Entities.Tiers;
using Chantier.Core.Materials;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.ChangeTracking;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Chantier.Infrastructure.Persistence.Configurations;

// Caisse (ADR 0023) : montants en DZD, decimal(18,2) explicite (la convention (18,3) est celle des quantites). Index sur ClientId seul en plus de
// (chantier, ClientId) : un meme identifiant renvoye sur une autre caisse, meme d'un autre chantier, est refuse.

public sealed class CashBoxConfiguration : BasicEntityConfiguration<CashBox>
{
    public override void Configure(EntityTypeBuilder<CashBox> builder)
    {
        base.Configure(builder);

        builder.ToTable("CashBoxes");

        builder.Property(box => box.SiteId).IsRequired();
        builder.Property(box => box.HolderUserId).IsRequired();
        builder.Property(box => box.Number).HasMaxLength(CashBox.NumberMaxLength).IsRequired();
        builder.Property(box => box.LowBalanceThreshold).HasPrecision(18, 2);
        builder.Property(box => box.Balance).HasPrecision(18, 2);
        builder.Property(box => box.PendingFundingAmount).HasPrecision(18, 2);
        builder.Property(box => box.PendingReturnAmount).HasPrecision(18, 2);
        builder.Property(box => box.ReceivedAmount).HasPrecision(18, 2);
        builder.Property(box => box.ReturnedAmount).HasPrecision(18, 2);
        builder.Property(box => box.SpentAmount).HasPrecision(18, 2);
        builder.Property(box => box.ToControlAmount).HasPrecision(18, 2);
        builder.Property(box => box.RejectedAmount).HasPrecision(18, 2);

        builder.HasOne<Site>().WithMany().HasForeignKey(box => box.SiteId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<AppUser>().WithMany().HasForeignKey(box => box.HolderUserId).OnDelete(DeleteBehavior.Restrict);

        builder.HasIndex(box => new { box.SiteId, box.Number }).IsUnique();

        // Une seule caisse ouverte par (titulaire, chantier) : arbitre final (A-1).
        builder.HasIndex(box => new { box.HolderUserId, box.SiteId }).IsUnique().HasFilter("[Status] = N'Open' AND [DeletedAt] IS NULL");
        builder.HasIndex(box => new { box.SiteId, box.ClientId }).IsUnique().HasFilter("[ClientId] IS NOT NULL");
        builder.HasIndex(box => box.ClientId);
        builder.HasIndex(box => new { box.HolderUserId, box.Status });
        builder.HasIndex(box => new { box.SiteId, box.RowVersion });
        builder.HasIndex(box => box.RowVersion);
    }
}

public sealed class CashTransferConfiguration : BasicEntityConfiguration<CashTransfer>
{
    public override void Configure(EntityTypeBuilder<CashTransfer> builder)
    {
        base.Configure(builder);

        builder.ToTable("CashTransfers", table => table.HasCheckConstraint("CK_CashTransfers_Amount", "[Amount] > 0"));

        builder.Property(transfer => transfer.Number).HasMaxLength(CashBox.NumberMaxLength).IsRequired();
        builder.Property(transfer => transfer.Amount).HasPrecision(18, 2);
        builder.Property(transfer => transfer.Reference).HasMaxLength(CashRules.ReferenceMaxLength);
        builder.Property(transfer => transfer.Note).HasMaxLength(CashRules.NoteMaxLength);
        builder.Property(transfer => transfer.DisputeReasonCode).HasMaxLength(CashRules.ReasonCodeMaxLength);
        builder.Property(transfer => transfer.DisputeNote).HasMaxLength(CashRules.NoteMaxLength);
        builder.Property(transfer => transfer.ReceivedAmount).HasPrecision(18, 2);
        builder.Property(transfer => transfer.CancelReason).HasMaxLength(CashRules.NoteMaxLength);

        builder.HasOne<CashBox>().WithMany().HasForeignKey(transfer => transfer.CashBoxId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<Site>().WithMany().HasForeignKey(transfer => transfer.SiteId).OnDelete(DeleteBehavior.Restrict);

        builder.HasIndex(transfer => new { transfer.SiteId, transfer.Number }).IsUnique();
        builder.HasIndex(transfer => new { transfer.SiteId, transfer.ClientId }).IsUnique().HasFilter("[ClientId] IS NOT NULL");
        builder.HasIndex(transfer => transfer.ClientId);
        builder.HasIndex(transfer => new { transfer.CashBoxId, transfer.Status });
        builder.HasIndex(transfer => new { transfer.SiteId, transfer.RowVersion });
        builder.HasIndex(transfer => transfer.RowVersion);
    }
}

public sealed class CashExpenseConfiguration : BasicEntityConfiguration<CashExpense>
{
    public override void Configure(EntityTypeBuilder<CashExpense> builder)
    {
        base.Configure(builder);

        builder.ToTable("CashExpenses", table => table.HasCheckConstraint("CK_CashExpenses_Amount", "[Amount] > 0"));

        builder.Property(expense => expense.Number).HasMaxLength(CashBox.NumberMaxLength).IsRequired();
        builder.Property(expense => expense.Amount).HasPrecision(18, 2);

        // Le nom d'une personne choisie dans la liste (150) est plus long qu'un beneficiaire saisi (100) : jamais tronque.
        builder.Property(expense => expense.BeneficiaryName).HasMaxLength(Tier.NameMaxLength);
        builder.Property(expense => expense.Note).HasMaxLength(CashRules.NoteMaxLength);
        builder.Property(expense => expense.NoProofReasonCode).HasMaxLength(CashRules.ReasonCodeMaxLength);
        builder.Property(expense => expense.ReviewReasonCode).HasMaxLength(CashRules.ReasonCodeMaxLength);
        builder.Property(expense => expense.ReviewNote).HasMaxLength(CashRules.NoteMaxLength);
        builder.Property(expense => expense.HolderReply).HasMaxLength(CashRules.NoteMaxLength);
        builder.Property(expense => expense.CancelReasonCode).HasMaxLength(CashRules.ReasonCodeMaxLength);
        builder.Property(expense => expense.CancelNote).HasMaxLength(CashRules.NoteMaxLength);

        builder.HasOne<CashBox>().WithMany().HasForeignKey(expense => expense.CashBoxId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<Site>().WithMany().HasForeignKey(expense => expense.SiteId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<CashCategory>().WithMany().HasForeignKey(expense => expense.CategoryId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<Tier>().WithMany().HasForeignKey(expense => expense.TierId).OnDelete(DeleteBehavior.Restrict);

        builder.HasIndex(expense => new { expense.SiteId, expense.Number }).IsUnique();
        builder.HasIndex(expense => new { expense.SiteId, expense.ClientId }).IsUnique().HasFilter("[ClientId] IS NOT NULL");
        builder.HasIndex(expense => expense.ClientId);
        builder.HasIndex(expense => new { expense.CashBoxId, expense.Date });
        builder.HasIndex(expense => new { expense.Status, expense.Date });
        builder.HasIndex(expense => new { expense.TierId, expense.Date });
        builder.HasIndex(expense => new { expense.SiteId, expense.RowVersion });
        builder.HasIndex(expense => expense.RowVersion);
    }
}

public sealed class CashCategoryConfiguration : BasicEntityConfiguration<CashCategory>
{
    public override void Configure(EntityTypeBuilder<CashCategory> builder)
    {
        base.Configure(builder);

        builder.ToTable("CashCategories");

        builder.Property(category => category.NameFr).HasMaxLength(CashCategory.NameMaxLength).IsRequired();
        builder.Property(category => category.NameAr).HasMaxLength(CashCategory.NameMaxLength);
        builder.Property(category => category.NormalizedName).HasMaxLength(CashCategory.NameMaxLength * 2).IsRequired();
        builder.Property(category => category.SystemCode).HasMaxLength(CashCategory.SystemCodeMaxLength);

        builder.HasIndex(category => category.NormalizedName).IsUnique();
        builder.HasIndex(category => category.SystemCode).IsUnique().HasFilter("[SystemCode] IS NOT NULL");
    }
}

public sealed class CashEventConfiguration : BasicEntityConfiguration<CashEvent>
{
    private static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web);

    public override void Configure(EntityTypeBuilder<CashEvent> builder)
    {
        base.Configure(builder);

        builder.ToTable("CashEvents");

        builder.Property(cashEvent => cashEvent.FromStatus).HasMaxLength(CashEvent.StatusMaxLength);
        builder.Property(cashEvent => cashEvent.ToStatus).HasMaxLength(CashEvent.StatusMaxLength);
        builder.Property(cashEvent => cashEvent.ReasonCode).HasMaxLength(CashRules.ReasonCodeMaxLength);
        builder.Property(cashEvent => cashEvent.ReasonNote).HasMaxLength(CashRules.NoteMaxLength);

        // « [{field, old, new}] », comme l'historique des materiaux.
        builder.Property(cashEvent => cashEvent.Changes)
            .HasConversion(
                changes => changes == null ? null : JsonSerializer.Serialize(changes, Json),
                text => text == null ? null : JsonSerializer.Deserialize<List<FieldChange>>(text, Json),
                new ValueComparer<IReadOnlyList<FieldChange>?>(
                    (left, right) => ReferenceEquals(left, right) || (left != null && right != null && left.SequenceEqual(right)),
                    changes => changes == null ? 0 : changes.Aggregate(0, (hash, change) => HashCode.Combine(hash, change)),
                    changes => changes == null ? null : changes.ToList()));

        builder.HasOne<CashBox>().WithMany().HasForeignKey(cashEvent => cashEvent.CashBoxId).OnDelete(DeleteBehavior.Restrict);

        builder.HasIndex(cashEvent => new { cashEvent.SubjectType, cashEvent.SubjectId });
        builder.HasIndex(cashEvent => cashEvent.CashBoxId);
    }
}

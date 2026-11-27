using Chantier.Core.Entities.Identity;
using Chantier.Core.Entities.Sites;
using Chantier.Core.Entities.Tiers;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Chantier.Infrastructure.Persistence.Configurations;

public sealed class TradeConfiguration : BasicEntityConfiguration<Trade>
{
    public override void Configure(EntityTypeBuilder<Trade> builder)
    {
        base.Configure(builder);

        builder.ToTable("Trades");

        builder.Property(trade => trade.NameFr).HasMaxLength(Trade.NameMaxLength).IsRequired();
        builder.Property(trade => trade.NameAr).HasMaxLength(Trade.NameMaxLength);
        builder.Property(trade => trade.NormalizedNameFr).HasMaxLength(Trade.NameMaxLength * 2).IsRequired();

        builder.HasIndex(trade => trade.NormalizedNameFr).IsUnique().HasFilter("[DeletedAt] IS NULL");
    }
}

public sealed class TierConfiguration : BasicEntityConfiguration<Tier>
{
    public override void Configure(EntityTypeBuilder<Tier> builder)
    {
        base.Configure(builder);

        builder.ToTable("Tiers");

        builder.Property(tier => tier.FullName).HasMaxLength(Tier.NameMaxLength).IsRequired();
        builder.Property(tier => tier.NormalizedName).HasMaxLength(Tier.NameMaxLength * 2).IsRequired();
        builder.Property(tier => tier.Phone).HasMaxLength(30);
        builder.Property(tier => tier.Address).HasMaxLength(Tier.AddressMaxLength);
        builder.Property(tier => tier.Wilaya).HasMaxLength(Tier.PlaceMaxLength);
        builder.Property(tier => tier.Commune).HasMaxLength(Tier.PlaceMaxLength);
        builder.Property(tier => tier.Note).HasMaxLength(Tier.NoteMaxLength);

        builder.HasMany(tier => tier.Trades)
            .WithOne()
            .HasForeignKey(link => link.TierId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasIndex(tier => tier.NormalizedName);
        builder.HasIndex(tier => tier.ClientId).IsUnique().HasFilter("[ClientId] IS NOT NULL");
        builder.HasOne<AppUser>().WithMany().HasForeignKey(tier => tier.UserId).OnDelete(DeleteBehavior.Restrict);
        builder.HasIndex(tier => tier.UserId).IsUnique().HasFilter("[UserId] IS NOT NULL");
    }
}

public sealed class TierTradeConfiguration : IEntityTypeConfiguration<TierTrade>
{
    public void Configure(EntityTypeBuilder<TierTrade> builder)
    {
        builder.ToTable("TierTrades");
        builder.HasKey(link => new { link.TierId, link.TradeId });

        builder.HasOne<Trade>()
            .WithMany()
            .HasForeignKey(link => link.TradeId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasIndex(link => link.TradeId);
    }
}

public sealed class SiteTierConfiguration : BasicEntityConfiguration<SiteTier>
{
    public override void Configure(EntityTypeBuilder<SiteTier> builder)
    {
        base.Configure(builder);

        builder.ToTable("SiteTiers");

        builder.Property(link => link.SiteId).IsRequired();
        builder.Property(link => link.TierId).IsRequired();

        builder.HasOne<Site>().WithMany().HasForeignKey(link => link.SiteId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<Tier>().WithMany().HasForeignKey(link => link.TierId).OnDelete(DeleteBehavior.Restrict);

        // Une seule affectation active par (chantier, personne) ; un retrait libere le couple.
        builder.HasIndex(link => new { link.SiteId, link.TierId }).IsUnique().HasFilter("[DeletedAt] IS NULL");
        builder.HasIndex(link => link.TierId);
        builder.HasIndex(link => new { link.SiteId, link.RowVersion });
    }
}

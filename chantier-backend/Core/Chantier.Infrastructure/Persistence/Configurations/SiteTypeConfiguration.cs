using Chantier.Core.Entities.Sites;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Chantier.Infrastructure.Persistence.Configurations;

public sealed class SiteTypeDefinitionConfiguration : BasicEntityConfiguration<SiteTypeDefinition>
{
    public override void Configure(EntityTypeBuilder<SiteTypeDefinition> builder)
    {
        base.Configure(builder);

        builder.ToTable("SiteTypes");

        builder.Property(type => type.Code).HasMaxLength(SiteType.CodeMaxLength).IsRequired();
        builder.Property(type => type.NameFr).HasMaxLength(SiteTypeDefinition.NameMaxLength).IsRequired();
        builder.Property(type => type.NameAr).HasMaxLength(SiteTypeDefinition.NameMaxLength);
        builder.Property(type => type.NormalizedNameFr).HasMaxLength(SiteTypeDefinition.NameMaxLength * 2).IsRequired();

        builder.HasIndex(type => type.Code).IsUnique().HasFilter("[DeletedAt] IS NULL");
        builder.HasIndex(type => type.NormalizedNameFr).IsUnique().HasFilter("[DeletedAt] IS NULL");
    }
}

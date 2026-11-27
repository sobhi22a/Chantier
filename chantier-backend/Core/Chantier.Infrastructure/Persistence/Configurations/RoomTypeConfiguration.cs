using Chantier.Core.Entities.Sites;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Chantier.Infrastructure.Persistence.Configurations;

public sealed class RoomTypeDefinitionConfiguration : BasicEntityConfiguration<RoomTypeDefinition>
{
    public override void Configure(EntityTypeBuilder<RoomTypeDefinition> builder)
    {
        base.Configure(builder);

        builder.ToTable("RoomTypes");

        builder.Property(type => type.Code).HasMaxLength(RoomType.CodeMaxLength).IsRequired();
        builder.Property(type => type.NameFr).HasMaxLength(RoomTypeDefinition.NameMaxLength).IsRequired();
        builder.Property(type => type.NameAr).HasMaxLength(RoomTypeDefinition.NameMaxLength);
        builder.Property(type => type.NormalizedNameFr).HasMaxLength(RoomTypeDefinition.NameMaxLength * 2).IsRequired();

        builder.HasIndex(type => type.Code).IsUnique().HasFilter("[DeletedAt] IS NULL");
        builder.HasIndex(type => type.NormalizedNameFr).IsUnique().HasFilter("[DeletedAt] IS NULL");
    }
}

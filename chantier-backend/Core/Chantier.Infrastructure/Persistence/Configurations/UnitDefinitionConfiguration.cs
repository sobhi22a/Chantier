using Chantier.Core.Entities.Materials;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Chantier.Infrastructure.Persistence.Configurations;

public sealed class UnitDefinitionConfiguration : BasicEntityConfiguration<UnitDefinition>
{
    public override void Configure(EntityTypeBuilder<UnitDefinition> builder)
    {
        base.Configure(builder);

        builder.ToTable("Units");

        builder.Property(unit => unit.Code).HasMaxLength(10).IsRequired();
        builder.Property(unit => unit.NameFr).HasMaxLength(UnitDefinition.NameMaxLength).IsRequired();
        builder.Property(unit => unit.NameAr).HasMaxLength(UnitDefinition.NameMaxLength);
        builder.Property(unit => unit.SymbolFr).HasMaxLength(UnitDefinition.SymbolMaxLength).IsRequired();
        builder.Property(unit => unit.SymbolAr).HasMaxLength(UnitDefinition.SymbolMaxLength);
        builder.Property(unit => unit.NormalizedNameFr).HasMaxLength(UnitDefinition.NameMaxLength * 2).IsRequired();

        builder.HasIndex(unit => unit.Code).IsUnique().HasFilter("[DeletedAt] IS NULL");
        builder.HasIndex(unit => unit.NormalizedNameFr).IsUnique().HasFilter("[DeletedAt] IS NULL");
    }
}

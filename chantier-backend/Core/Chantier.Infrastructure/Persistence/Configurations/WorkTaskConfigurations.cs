using Chantier.Core.Entities.Sites;
using Chantier.Core.Entities.Tiers;
using Chantier.Core.Entities.Works;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Chantier.Infrastructure.Persistence.Configurations;

public sealed class WorkTaskConfiguration : BasicEntityConfiguration<WorkTask>
{
    private const int NumberMaxLength = 20;

    public override void Configure(EntityTypeBuilder<WorkTask> builder)
    {
        base.Configure(builder);

        builder.ToTable("WorkTasks", table =>
        {
            table.HasCheckConstraint("CK_WorkTasks_Quantity", "[Quantity] > 0");
            table.HasCheckConstraint("CK_WorkTasks_Progress", "[Progress] BETWEEN 0 AND 100");
        });

        builder.Property(task => task.Number).HasMaxLength(NumberMaxLength).IsRequired();
        builder.Property(task => task.QuantityValue).HasColumnName("Quantity").HasPrecision(18, 3);
        builder.Property(task => task.Unit).HasConversion(new MeasureUnitConverter()).HasMaxLength(10);
        builder.Property(task => task.Note).HasMaxLength(WorkTask.NoteMaxLength);
        builder.Property(task => task.CancelReason).HasMaxLength(WorkTask.NoteMaxLength);

        builder.HasOne<Site>().WithMany().HasForeignKey(task => task.SiteId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<Zone>().WithMany().HasForeignKey(task => task.ZoneId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<Tier>().WithMany().HasForeignKey(task => task.TierId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<Trade>().WithMany().HasForeignKey(task => task.TradeId).OnDelete(DeleteBehavior.Restrict);

        builder.HasMany(task => task.Events).WithOne().HasForeignKey(change => change.TaskId).OnDelete(DeleteBehavior.Cascade);

        // Numero unique par chantier ; idempotence de la creation.
        builder.HasIndex(task => new { task.SiteId, task.Number }).IsUnique().HasFilter("[DeletedAt] IS NULL");
        builder.HasIndex(task => new { task.SiteId, task.ClientId }).IsUnique().HasFilter("[ClientId] IS NOT NULL");

        // Recapitulatif d'un mois ; taches d'une personne, d'une zone ; curseur de synchronisation.
        builder.HasIndex(task => new { task.SiteId, task.Status, task.CompletedOn });
        builder.HasIndex(task => new { task.SiteId, task.TierId });
        builder.HasIndex(task => new { task.SiteId, task.ZoneId });
        builder.HasIndex(task => new { task.SiteId, task.RowVersion });
    }
}

public sealed class WorkTaskEventConfiguration : IEntityTypeConfiguration<WorkTaskEvent>
{
    public void Configure(EntityTypeBuilder<WorkTaskEvent> builder)
    {
        builder.ToTable("WorkTaskEvents");
        builder.HasKey(change => change.Id);
        builder.Property(change => change.Id).ValueGeneratedNever();
        builder.Property(change => change.Reason).HasMaxLength(WorkTask.NoteMaxLength);
        builder.HasIndex(change => change.TaskId);
    }
}

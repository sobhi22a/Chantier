using Chantier.Core.Entities.Attendances;
using Chantier.Core.Entities.Payroll;
using Chantier.Core.Entities.Tiers;
using Chantier.Core.Entities.Works;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Chantier.Infrastructure.Persistence.Configurations;

public sealed class TierPayConfiguration : BasicEntityConfiguration<TierPay>
{
    public override void Configure(EntityTypeBuilder<TierPay> builder)
    {
        base.Configure(builder);

        builder.ToTable("TierPays");
        builder.Property(pay => pay.MonthlySalary).HasPrecision(18, 2);

        builder.HasOne<Tier>().WithMany().HasForeignKey(pay => pay.TierId).OnDelete(DeleteBehavior.Restrict);
        builder.HasMany(pay => pay.Rates).WithOne().HasForeignKey(rate => rate.TierPayId).OnDelete(DeleteBehavior.Cascade);

        builder.HasIndex(pay => pay.TierId).IsUnique().HasFilter("[DeletedAt] IS NULL");
    }
}

public sealed class TierRateConfiguration : IEntityTypeConfiguration<TierRate>
{
    public void Configure(EntityTypeBuilder<TierRate> builder)
    {
        builder.ToTable("TierRates", table => table.HasCheckConstraint("CK_TierRates_UnitPrice", "[UnitPrice] > 0"));
        builder.HasKey(rate => rate.Id);
        builder.Property(rate => rate.Id).ValueGeneratedNever();
        builder.Property(rate => rate.Unit).HasConversion(new MeasureUnitConverter()).HasMaxLength(10);
        builder.Property(rate => rate.UnitPrice).HasPrecision(18, 2);
        builder.HasOne<Trade>().WithMany().HasForeignKey(rate => rate.TradeId).OnDelete(DeleteBehavior.Restrict);
        builder.HasIndex(rate => new { rate.TierPayId, rate.TradeId, rate.Unit }).IsUnique();
    }
}

public sealed class UnitRateConfiguration : BasicEntityConfiguration<UnitRate>
{
    public override void Configure(EntityTypeBuilder<UnitRate> builder)
    {
        base.Configure(builder);

        builder.ToTable("UnitRates", table => table.HasCheckConstraint("CK_UnitRates_UnitPrice", "[UnitPrice] > 0"));
        builder.Property(rate => rate.Unit).HasConversion(new MeasureUnitConverter()).HasMaxLength(10);
        builder.Property(rate => rate.UnitPrice).HasPrecision(18, 2);

        // Un seul prix par defaut actif par unite.
        builder.HasIndex(rate => rate.Unit).IsUnique().HasFilter("[DeletedAt] IS NULL");
    }
}

public sealed class PayslipConfiguration : BasicEntityConfiguration<Payslip>
{
    public override void Configure(EntityTypeBuilder<Payslip> builder)
    {
        base.Configure(builder);

        builder.ToTable("Payslips", table => table.HasCheckConstraint("CK_Payslips_NetAmount", "[NetAmount] >= 0"));
        builder.Property(slip => slip.BaseSalary).HasPrecision(18, 2);
        builder.Property(slip => slip.AbsenceDays).HasPrecision(4, 1);
        builder.Property(slip => slip.AbsenceAmount).HasPrecision(18, 2);
        builder.Property(slip => slip.TaskAmount).HasPrecision(18, 2);
        builder.Property(slip => slip.Bonus).HasPrecision(18, 2);
        builder.Property(slip => slip.Deduction).HasPrecision(18, 2);
        builder.Property(slip => slip.NetAmount).HasPrecision(18, 2);
        builder.Property(slip => slip.Note).HasMaxLength(Payslip.NoteMaxLength);
        builder.Ignore(slip => slip.IsPaid);

        builder.HasOne<Tier>().WithMany().HasForeignKey(slip => slip.TierId).OnDelete(DeleteBehavior.Restrict);
        builder.HasMany(slip => slip.Lines).WithOne().HasForeignKey(line => line.PayslipId).OnDelete(DeleteBehavior.Cascade);

        // Une seule fiche active par personne et par mois.
        builder.HasIndex(slip => new { slip.TierId, slip.Month }).IsUnique().HasFilter("[DeletedAt] IS NULL");
        builder.HasIndex(slip => slip.Month);
    }
}

public sealed class PayslipLineConfiguration : IEntityTypeConfiguration<PayslipLine>
{
    public void Configure(EntityTypeBuilder<PayslipLine> builder)
    {
        builder.ToTable("PayslipLines", table =>
        {
            table.HasCheckConstraint("CK_PayslipLines_Percent", "[Percent] BETWEEN 1 AND 100");
            table.HasCheckConstraint("CK_PayslipLines_Progress", "[Progress] BETWEEN 0 AND 100");
        });
        builder.HasKey(line => line.Id);
        builder.Property(line => line.Id).ValueGeneratedNever();
        builder.Property(line => line.Quantity).HasPrecision(18, 3);
        builder.Property(line => line.Unit).HasConversion(new MeasureUnitConverter()).HasMaxLength(10);
        builder.Property(line => line.UnitPrice).HasPrecision(18, 2);
        builder.Property(line => line.Amount).HasPrecision(18, 2);
        builder.HasOne<WorkTask>().WithMany().HasForeignKey(line => line.TaskId).OnDelete(DeleteBehavior.Restrict);

        // Une tache figure une fois par fiche ; ses parts se suivent d'une fiche a l'autre (acomptes).
        builder.HasIndex(line => new { line.TaskId, line.PayslipId }).IsUnique();
    }
}

public sealed class AttendanceConfiguration : BasicEntityConfiguration<Attendance>
{
    public override void Configure(EntityTypeBuilder<Attendance> builder)
    {
        base.Configure(builder);

        builder.ToTable("Attendances");
        builder.Property(mark => mark.Note).HasMaxLength(Attendance.NoteMaxLength);
        builder.HasOne<Tier>().WithMany().HasForeignKey(mark => mark.TierId).OnDelete(DeleteBehavior.Restrict);

        // Un seul pointage par personne et par jour.
        builder.HasIndex(mark => new { mark.TierId, mark.Date }).IsUnique().HasFilter("[DeletedAt] IS NULL");
        builder.HasIndex(mark => mark.Date);
    }
}

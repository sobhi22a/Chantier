using System.Linq.Expressions;
using Chantier.Core.Entities.Cash;
using Chantier.Core.Entities.Common;
using Chantier.Core.Entities.Identity;
using Chantier.Core.Entities.Materials;
using Chantier.Core.Entities.Attendances;
using Chantier.Core.Entities.Payroll;
using Chantier.Core.Entities.Reference;
using Chantier.Core.Entities.Sites;
using Chantier.Core.Entities.Sync;
using Chantier.Core.Entities.Tiers;
using Chantier.Core.Entities.Works;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Identity.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace Chantier.Infrastructure.Persistence;

public class ApplicationDbContext(DbContextOptions<ApplicationDbContext> options)
    : IdentityDbContext<AppUser, AppRole, Guid>(options)
{
    public DbSet<Site> Sites => Set<Site>();

    public DbSet<Zone> Zones => Set<Zone>();

    public DbSet<SiteMember> SiteMembers => Set<SiteMember>();

    public DbSet<SiteCounter> SiteCounters => Set<SiteCounter>();

    public DbSet<RefreshToken> RefreshTokens => Set<RefreshToken>();

    public DbSet<Wilaya> Wilayas => Set<Wilaya>();

    public DbSet<Commune> Communes => Set<Commune>();

    public DbSet<Product> Products => Set<Product>();

    public DbSet<Supplier> Suppliers => Set<Supplier>();

    public DbSet<MaterialRequest> MaterialRequests => Set<MaterialRequest>();

    public DbSet<MaterialEvent> MaterialEvents => Set<MaterialEvent>();

    public DbSet<MaterialOrder> MaterialOrders => Set<MaterialOrder>();

    public DbSet<PurchaseOrder> PurchaseOrders => Set<PurchaseOrder>();

    public DbSet<RequestGroup> RequestGroups => Set<RequestGroup>();

    public DbSet<RequestSubStatus> RequestSubStatuses => Set<RequestSubStatus>();

    public DbSet<RequestTemplate> RequestTemplates => Set<RequestTemplate>();

    public DbSet<RequestStatusSetting> RequestStatusSettings => Set<RequestStatusSetting>();

    public DbSet<Delivery> Deliveries => Set<Delivery>();

    public DbSet<Photo> Photos => Set<Photo>();

    public DbSet<SyncOperationLog> SyncOperationLogs => Set<SyncOperationLog>();

    public DbSet<Trade> Trades => Set<Trade>();
    public DbSet<RoomTypeDefinition> RoomTypes => Set<RoomTypeDefinition>();

    public DbSet<UnitDefinition> Units => Set<UnitDefinition>();

    public DbSet<SiteTypeDefinition> SiteTypes => Set<SiteTypeDefinition>();

    public DbSet<UnitRate> UnitRates => Set<UnitRate>();

    public DbSet<Tier> Tiers => Set<Tier>();

    public DbSet<SiteTier> SiteTiers => Set<SiteTier>();

    public DbSet<WorkTask> WorkTasks => Set<WorkTask>();

    public DbSet<TierPay> TierPays => Set<TierPay>();

    public DbSet<Payslip> Payslips => Set<Payslip>();

    public DbSet<Attendance> Attendances => Set<Attendance>();

    public DbSet<PayslipLine> PayslipLines => Set<PayslipLine>();

    public DbSet<CashBox> CashBoxes => Set<CashBox>();

    public DbSet<CashTransfer> CashTransfers => Set<CashTransfer>();

    public DbSet<CashExpense> CashExpenses => Set<CashExpense>();

    public DbSet<CashCategory> CashCategories => Set<CashCategory>();

    public DbSet<CashEvent> CashEvents => Set<CashEvent>();

    protected override void ConfigureConventions(ModelConfigurationBuilder configurationBuilder)
    {
        // Aucun decimal sans precision explicite (ADR 0003) : montants (18,2) et cotes (7,2) sont fixes par entite ;
        // (18,3) est la precision par defaut des quantites.
        configurationBuilder.Properties<decimal>().HavePrecision(18, 3);

        // Enumerations toujours en chaines (contrat d'API), jamais en entiers.
        configurationBuilder.Properties<Enum>().HaveConversion<string>().HaveMaxLength(50);
    }

    protected override void OnModelCreating(ModelBuilder builder)
    {
        base.OnModelCreating(builder);

        builder.ApplyConfigurationsFromAssembly(typeof(ApplicationDbContext).Assembly);

        builder.Entity<AppUser>().ToTable("Users");
        builder.Entity<AppRole>().ToTable("Roles");
        builder.Entity<IdentityUserRole<Guid>>().ToTable("UserRoles");
        builder.Entity<IdentityUserClaim<Guid>>().ToTable("UserClaims");
        builder.Entity<IdentityUserLogin<Guid>>().ToTable("UserLogins");
        builder.Entity<IdentityUserToken<Guid>>().ToTable("UserTokens");
        builder.Entity<IdentityRoleClaim<Guid>>().ToTable("RoleClaims");

        ApplySoftDeleteFilter(builder);
    }

    /// <summary>
    /// Filtre de requete <b>nomme</b> (EF Core 10) sur toutes les entites <see cref="BasicEntity"/> : les lignes supprimees
    /// logiquement ne sont jamais lues par megarde. La synchronisation le desactive nommement pour les pierres tombales.
    /// </summary>
    private static void ApplySoftDeleteFilter(ModelBuilder builder)
    {
        foreach (var entityType in builder.Model.GetEntityTypes()
                     .Where(type => type.BaseType is null && typeof(BasicEntity).IsAssignableFrom(type.ClrType)))
        {
            var parameter = Expression.Parameter(entityType.ClrType, "entity");
            var isNotDeleted = Expression.Equal(
                Expression.Property(parameter, nameof(BasicEntity.DeletedAt)),
                Expression.Constant(null, typeof(DateTimeOffset?)));

            entityType.SetQueryFilter(QueryFilterNames.SoftDelete, Expression.Lambda(isNotDeleted, parameter));
        }
    }
}

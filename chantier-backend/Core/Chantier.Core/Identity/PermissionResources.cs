namespace Chantier.Core.Identity;

/// <summary>Catalogue des ressources et actions de permission (en code, pas en base : ADR 0005).</summary>
public static class PermissionResources
{
    public const string AllSites = "AllSites";
    public const string Sites = "Sites";
    public const string Zones = "Zones";
    public const string SiteMembers = "SiteMembers";
    public const string ContractAmount = "ContractAmount";
    public const string Users = "Users";
    public const string Products = "Products";
    public const string Suppliers = "Suppliers";
    public const string SupplierPhone = "SupplierPhone";
    public const string Prices = "Prices";
    public const string Requests = "Requests";
    public const string RequestStatuses = "RequestStatuses";
    public const string RequestTemplates = "RequestTemplates";
    public const string Orders = "Orders";
    public const string Deliveries = "Deliveries";
    public const string DeliveryPhotos = "DeliveryPhotos";
    public const string UserPhone = "UserPhone";
    public const string Roles = "Roles";
    public const string Trades = "Trades";
    public const string RoomTypes = "RoomTypes";
    public const string Units = "Units";
    public const string SiteTypes = "SiteTypes";
    public const string Tiers = "Tiers";
    public const string TierPhone = "TierPhone";
    public const string SiteTiers = "SiteTiers";
    public const string Tasks = "Tasks";
    public const string Payroll = "Payroll";
    public const string Attendance = "Attendance";
    public const string CashBoxes = "CashBoxes";
    public const string CashExpenses = "CashExpenses";
    public const string CashCategories = "CashCategories";
}

public static class PermissionActions
{
    public const string View = "View";
    public const string Create = "Create";
    public const string Update = "Update";

    /// <summary><c>Delete</c> = archiver : aucune suppression physique (H-13).</summary>
    public const string Delete = "Delete";

    // Actions metier des demandes, commandes et livraisons de materiaux (docs/api/demandes-materiaux-livraisons.md).
    public const string UpdateAny = "UpdateAny";
    public const string Approve = "Approve";
    public const string Cancel = "Cancel";
    public const string CancelAny = "CancelAny";
    public const string Receive = "Receive";
    public const string Settle = "Settle";
    public const string Archive = "Archive";
    public const string LinkProduct = "LinkProduct";
    public const string SetSubStatus = "SetSubStatus";
    public const string Attach = "Attach";

    // Caisse (docs/api/caisse-chef-chantier.md, ADR 0024).
    public const string ViewAll = "ViewAll";
    public const string Manage = "Manage";
    public const string Use = "Use";
    public const string Control = "Control";
}

/// <summary>Permissions du socle sous la forme <c>Ressource.Action</c>, telles qu'exposees par <c>GET /auth/me</c>.</summary>
public static class Permissions
{
    /// <summary>Type de claim de role qui porte une permission.</summary>
    public const string ClaimType = "Permission";

    public const string AllSitesView = "AllSites.View";
    public const string SitesView = "Sites.View";
    public const string SitesCreate = "Sites.Create";
    public const string SitesUpdate = "Sites.Update";
    public const string SitesDelete = "Sites.Delete";
    public const string ZonesView = "Zones.View";
    public const string ZonesCreate = "Zones.Create";
    public const string ZonesUpdate = "Zones.Update";
    public const string ZonesDelete = "Zones.Delete";
    public const string SiteMembersView = "SiteMembers.View";
    public const string SiteMembersUpdate = "SiteMembers.Update";
    public const string ContractAmountView = "ContractAmount.View";
    public const string UsersView = "Users.View";
    public const string UsersCreate = "Users.Create";
    public const string UsersUpdate = "Users.Update";

    // Demandes de materiaux, commandes, livraisons (le role decide de l'action, l'affectation du perimetre).
    public const string ProductsView = "Products.View";
    public const string ProductsCreate = "Products.Create";
    public const string ProductsUpdate = "Products.Update";
    public const string SuppliersView = "Suppliers.View";
    public const string SuppliersCreate = "Suppliers.Create";
    public const string SuppliersUpdate = "Suppliers.Update";
    public const string SupplierPhoneView = "SupplierPhone.View";
    public const string PricesView = "Prices.View";
    public const string RequestsView = "Requests.View";
    public const string RequestsCreate = "Requests.Create";
    public const string RequestsUpdate = "Requests.Update";
    public const string RequestsUpdateAny = "Requests.UpdateAny";
    public const string RequestsApprove = "Requests.Approve";
    public const string RequestsCancel = "Requests.Cancel";
    public const string RequestsCancelAny = "Requests.CancelAny";
    public const string RequestsReceive = "Requests.Receive";
    public const string RequestsSettle = "Requests.Settle";
    public const string RequestsArchive = "Requests.Archive";
    public const string RequestsLinkProduct = "Requests.LinkProduct";
    public const string RequestsSetSubStatus = "Requests.SetSubStatus";
    public const string RequestStatusesCreate = "RequestStatuses.Create";
    public const string RequestStatusesUpdate = "RequestStatuses.Update";
    public const string RequestStatusesDelete = "RequestStatuses.Delete";
    public const string RequestTemplatesCreate = "RequestTemplates.Create";
    public const string RequestTemplatesDelete = "RequestTemplates.Delete";
    public const string OrdersCreate = "Orders.Create";
    public const string OrdersUpdate = "Orders.Update";
    public const string OrdersCancel = "Orders.Cancel";
    public const string DeliveriesView = "Deliveries.View";
    public const string DeliveriesCreate = "Deliveries.Create";
    public const string DeliveriesUpdate = "Deliveries.Update";
    public const string DeliveriesAttach = "Deliveries.Attach";
    public const string DeliveryPhotosCreate = "DeliveryPhotos.Create";
    public const string DeliveryPhotosView = "DeliveryPhotos.View";

    // Administration des comptes et des roles.
    public const string UserPhoneView = "UserPhone.View";
    public const string RolesView = "Roles.View";
    public const string RolesCreate = "Roles.Create";
    public const string RolesUpdate = "Roles.Update";

    // Tiers (ouvriers, macons...), metiers et affectation des tiers aux chantiers.
    public const string RoomTypesView = "RoomTypes.View";
    public const string RoomTypesCreate = "RoomTypes.Create";
    public const string RoomTypesUpdate = "RoomTypes.Update";
    public const string RoomTypesDelete = "RoomTypes.Delete";
    public const string UnitsView = "Units.View";
    public const string UnitsUpdate = "Units.Update";
    public const string SiteTypesView = "SiteTypes.View";
    public const string SiteTypesCreate = "SiteTypes.Create";
    public const string SiteTypesUpdate = "SiteTypes.Update";
    public const string SiteTypesDelete = "SiteTypes.Delete";
    public const string TradesView = "Trades.View";
    public const string TradesCreate = "Trades.Create";
    public const string TradesUpdate = "Trades.Update";
    public const string TiersView = "Tiers.View";
    public const string TiersCreate = "Tiers.Create";
    public const string TiersUpdate = "Tiers.Update";
    public const string TierPhoneView = "TierPhone.View";
    public const string SiteTiersView = "SiteTiers.View";
    public const string SiteTiersUpdate = "SiteTiers.Update";

    // Taches des chantiers (qui fait quoi, sur quelle zone) et recapitulatif par ouvrier.
    public const string TasksView = "Tasks.View";
    public const string TasksCreate = "Tasks.Create";
    public const string TasksUpdate = "Tasks.Update";
    public const string TasksApprove = "Tasks.Approve";

    // Paie des ouvriers (salaires et prix : donnees sensibles, tous chantiers confondus). Approve = marquer paye.
    public const string PayrollView = "Payroll.View";
    public const string PayrollCreate = "Payroll.Create";
    public const string PayrollUpdate = "Payroll.Update";
    public const string PayrollApprove = "Payroll.Approve";

    // Pointage : absences et retards, limites aux chantiers de l'utilisateur.
    public const string AttendanceView = "Attendance.View";
    public const string AttendanceUpdate = "Attendance.Update";

    // Caisses des chefs de chantier (ADR 0024). Use = actions du titulaire sur sa caisse ; Control = controler les depenses (delegable).
    public const string CashBoxesView = "CashBoxes.View";
    public const string CashBoxesViewAll = "CashBoxes.ViewAll";
    public const string CashBoxesManage = "CashBoxes.Manage";
    public const string CashBoxesUse = "CashBoxes.Use";
    public const string CashExpensesControl = "CashExpenses.Control";
    public const string CashCategoriesUpdate = "CashCategories.Update";

    /// <summary>
    /// Permissions qu'aucun autre role qu'Admin ne peut recevoir : elles permettraient de s'attribuer des droits
    /// (comptes, roles) ou de lire le telephone d'un compte (H-17).
    /// </summary>
    public static readonly IReadOnlySet<string> ReservedToAdmin = new HashSet<string>(StringComparer.Ordinal)
    {
        UsersCreate, UsersUpdate, UserPhoneView, RolesView, RolesCreate, RolesUpdate,
    };

    /// <summary>
    /// Permissions de la caisse qui ne se donnent qu'au role Direction (l'Admin est verrouille) : tout voir, gerer les caisses
    /// (H-ARCH-CAI-05). Les categories de depense s'en sont retirees le 2026-12-25 : le chef les gere depuis « Nouvelle depense ».
    /// </summary>
    public static readonly IReadOnlySet<string> ReservedToDirection = new HashSet<string>(StringComparer.Ordinal)
    {
        CashBoxesViewAll, CashBoxesManage,
    };

    /// <summary>Toutes les permissions connues du code (catalogue propose a l'ecran des roles).</summary>
    public static IReadOnlyList<string> All() => typeof(Permissions)
        .GetFields(System.Reflection.BindingFlags.Public | System.Reflection.BindingFlags.Static)
        .Where(field => field.IsLiteral && field.Name != nameof(ClaimType))
        .Select(field => (string)field.GetRawConstantValue()!)
        .Order(StringComparer.Ordinal)
        .ToList();

    /// <summary>Toutes les permissions des demandes de materiaux (catalogue du contrat) : sert aux tests de la matrice.</summary>
    public static readonly IReadOnlyList<string> Materials =
    [
        ProductsView, ProductsCreate, ProductsUpdate, SuppliersView, SuppliersCreate, SuppliersUpdate, SupplierPhoneView, PricesView,
        RequestsView, RequestsCreate, RequestsUpdate, RequestsUpdateAny, RequestsApprove, RequestsCancel, RequestsCancelAny,
        RequestsReceive, RequestsSettle, RequestsArchive, RequestsLinkProduct, RequestsSetSubStatus, RequestStatusesCreate, RequestStatusesUpdate,
        RequestStatusesDelete, RequestTemplatesCreate, RequestTemplatesDelete, OrdersCreate, OrdersUpdate, OrdersCancel,
        DeliveriesView, DeliveriesCreate, DeliveriesUpdate, DeliveriesAttach, DeliveryPhotosCreate, DeliveryPhotosView,
    ];

    public static string Of(string resource, string action) => $"{resource}.{action}";
}

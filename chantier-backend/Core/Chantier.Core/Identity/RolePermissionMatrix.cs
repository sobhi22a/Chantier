using Chantier.Core.Entities.Identity;

namespace Chantier.Core.Identity;

/// <summary>
/// Matrice par defaut role -> permissions (ADR 0005, « Droits par rôle » de docs/metier/socle.md).
/// Un seeder idempotent <b>ajoute</b> les claims manquantes a la base sans jamais retirer un ajout manuel ;
/// Q-02 et Q-05 (Direction voit tout, ConducteurTravaux affecte) changent une ligne de ce tableau, pas du code metier.
/// </summary>
public static class RolePermissionMatrix
{
    private static readonly string[] ReadOnly =
    [
        Permissions.SitesView, Permissions.ZonesView, Permissions.SiteMembersView,
    ];

    // Tous les roles voient le catalogue, les demandes et les livraisons de leurs chantiers (prix, telephone et photos a part).
    private static readonly string[] MaterialsReadOnly =
    [
        Permissions.ProductsView, Permissions.SuppliersView, Permissions.RequestsView, Permissions.DeliveriesView, Permissions.UnitsView,
    ];

    // Caisse (ADR 0024) : la direction voit tout, ouvre, alimente et controle. Exception a « Direction lit seulement » (H-ARCH-CAI-09).
    private static readonly string[] CashDirection =
    [
        Permissions.CashBoxesView, Permissions.CashBoxesViewAll, Permissions.CashBoxesManage, Permissions.CashExpensesControl,
        Permissions.CashCategoriesUpdate,
    ];

    private static readonly IReadOnlyDictionary<string, IReadOnlyList<string>> ByRole = new Dictionary<string, IReadOnlyList<string>>(StringComparer.Ordinal)
    {
        [RoleNames.Admin] =
        [
            Permissions.AllSitesView,
            Permissions.SitesView, Permissions.SitesCreate, Permissions.SitesUpdate, Permissions.SitesDelete,
            Permissions.ZonesView, Permissions.ZonesCreate, Permissions.ZonesUpdate, Permissions.ZonesDelete,
            Permissions.SiteMembersView, Permissions.SiteMembersUpdate,
            Permissions.ContractAmountView,
            Permissions.UsersView, Permissions.UsersCreate, Permissions.UsersUpdate, Permissions.UserPhoneView,
            Permissions.RolesView, Permissions.RolesCreate, Permissions.RolesUpdate,
            Permissions.TradesView, Permissions.TradesCreate, Permissions.TradesUpdate,
            Permissions.RoomTypesView, Permissions.RoomTypesCreate, Permissions.RoomTypesUpdate, Permissions.RoomTypesDelete,
            Permissions.UnitsUpdate,
            Permissions.SiteTypesView, Permissions.SiteTypesCreate, Permissions.SiteTypesUpdate, Permissions.SiteTypesDelete,
            Permissions.TiersView, Permissions.TiersCreate, Permissions.TiersUpdate, Permissions.TierPhoneView,
            Permissions.SiteTiersView, Permissions.SiteTiersUpdate,
            Permissions.TasksView, Permissions.TasksCreate, Permissions.TasksUpdate, Permissions.TasksApprove,
            // La paie couvre tous les chantiers : Admin seul par defaut, l'Admin peut l'accorder a un autre role.
            Permissions.PayrollView, Permissions.PayrollCreate, Permissions.PayrollUpdate, Permissions.PayrollApprove,
            Permissions.AttendanceView, Permissions.AttendanceUpdate,
            .. MaterialsReadOnly,
            Permissions.ProductsCreate, Permissions.ProductsUpdate, Permissions.SuppliersCreate, Permissions.SuppliersUpdate,
            Permissions.SupplierPhoneView, Permissions.PricesView,
            Permissions.RequestsCreate, Permissions.RequestsUpdate, Permissions.RequestsUpdateAny, Permissions.RequestsApprove,
            Permissions.RequestsCancel, Permissions.RequestsCancelAny, Permissions.RequestsReceive, Permissions.RequestsSettle,
            Permissions.RequestsArchive, Permissions.RequestsLinkProduct, Permissions.RequestsSetSubStatus,
            Permissions.RequestStatusesCreate, Permissions.RequestStatusesUpdate, Permissions.RequestStatusesDelete,
            Permissions.RequestTemplatesCreate, Permissions.RequestTemplatesDelete,
            Permissions.OrdersCreate, Permissions.OrdersUpdate, Permissions.OrdersCancel,
            Permissions.DeliveriesCreate, Permissions.DeliveriesUpdate, Permissions.DeliveriesAttach,
            Permissions.DeliveryPhotosCreate, Permissions.DeliveryPhotosView,
            .. CashDirection,
        ],
        [RoleNames.Direction] =
        [
            .. ReadOnly,
            Permissions.ContractAmountView,
            Permissions.RoomTypesView, Permissions.SiteTypesView, Permissions.TradesView, Permissions.TiersView, Permissions.SiteTiersView, Permissions.TasksView,
            .. MaterialsReadOnly,
            Permissions.PricesView, Permissions.DeliveryPhotosView,
            Permissions.AttendanceView,
            .. CashDirection,
        ],
        [RoleNames.ConducteurTravaux] =
        [
            .. ReadOnly,
            Permissions.ContractAmountView,
            Permissions.ZonesCreate, Permissions.ZonesUpdate, Permissions.ZonesDelete,
            Permissions.TradesView, Permissions.TradesCreate, Permissions.TradesUpdate,
            Permissions.RoomTypesView, Permissions.RoomTypesCreate, Permissions.RoomTypesUpdate, Permissions.RoomTypesDelete,
            Permissions.SiteTypesView, Permissions.SiteTypesCreate, Permissions.SiteTypesUpdate, Permissions.SiteTypesDelete,
            Permissions.TiersView, Permissions.TiersCreate, Permissions.TiersUpdate, Permissions.TierPhoneView,
            Permissions.SiteTiersView, Permissions.SiteTiersUpdate,
            Permissions.TasksView, Permissions.TasksCreate, Permissions.TasksUpdate, Permissions.TasksApprove,
            Permissions.AttendanceView, Permissions.AttendanceUpdate,
            .. MaterialsReadOnly,
            Permissions.SupplierPhoneView, Permissions.PricesView,
            Permissions.RequestsCreate, Permissions.RequestsUpdate, Permissions.RequestsUpdateAny, Permissions.RequestsApprove,
            Permissions.RequestsCancel, Permissions.RequestsCancelAny, Permissions.RequestsSettle, Permissions.RequestsArchive,
            Permissions.RequestsSetSubStatus, Permissions.RequestTemplatesCreate, Permissions.RequestTemplatesDelete,
            Permissions.DeliveriesCreate, Permissions.DeliveriesUpdate, Permissions.DeliveriesAttach,
            Permissions.DeliveryPhotosCreate, Permissions.DeliveryPhotosView,
        ],
        [RoleNames.Achats] =
        [
            .. ReadOnly,
            Permissions.RoomTypesView, Permissions.SiteTypesView, Permissions.TradesView, Permissions.SiteTiersView,
            .. MaterialsReadOnly,
            Permissions.ProductsCreate, Permissions.ProductsUpdate, Permissions.SuppliersCreate, Permissions.SuppliersUpdate,
            Permissions.SupplierPhoneView, Permissions.PricesView,
            Permissions.RequestsSettle, Permissions.RequestsLinkProduct, Permissions.RequestsSetSubStatus,
            Permissions.OrdersCreate, Permissions.OrdersUpdate, Permissions.OrdersCancel,
            Permissions.DeliveriesCreate, Permissions.DeliveriesUpdate, Permissions.DeliveriesAttach,
            Permissions.DeliveryPhotosCreate, Permissions.DeliveryPhotosView,
        ],
        [RoleNames.ChefChantier] =
        [
            .. ReadOnly,
            Permissions.ZonesCreate, Permissions.ZonesUpdate,
            Permissions.RoomTypesView, Permissions.SiteTypesView, Permissions.TradesView, Permissions.TiersView, Permissions.TiersCreate, Permissions.TiersUpdate, Permissions.TierPhoneView,
            Permissions.SiteTiersView, Permissions.SiteTiersUpdate,
            Permissions.TasksView, Permissions.TasksCreate, Permissions.TasksUpdate,
            .. MaterialsReadOnly,
            Permissions.SupplierPhoneView,
            Permissions.RequestsCreate, Permissions.RequestsUpdate, Permissions.RequestsUpdateAny, Permissions.RequestsCancel, Permissions.RequestsReceive,
            Permissions.RequestsSetSubStatus, Permissions.RequestTemplatesCreate, Permissions.RequestTemplatesDelete,
            Permissions.DeliveriesCreate, Permissions.DeliveriesUpdate, Permissions.DeliveriesAttach,
            Permissions.DeliveryPhotosCreate, Permissions.DeliveryPhotosView,
            // Les catégories se gèrent depuis « Nouvelle dépense » (décision de l'utilisateur, 2026-12-25).
            Permissions.CashBoxesView, Permissions.CashBoxesUse, Permissions.CashCategoriesUpdate,
            Permissions.AttendanceView, Permissions.AttendanceUpdate,
        ],
        [RoleNames.ChefEquipe] =
        [
            .. ReadOnly,
            Permissions.RoomTypesView, Permissions.SiteTypesView, Permissions.TradesView, Permissions.SiteTiersView, Permissions.TasksView,
            .. MaterialsReadOnly,
            Permissions.RequestsCreate, Permissions.RequestsUpdate, Permissions.RequestsCancel,
        ],
    };

    public static IReadOnlyList<string> For(string role)
        => ByRole.TryGetValue(role, out var permissions) ? permissions : [];

    public static IReadOnlyCollection<string> Roles => ByRole.Keys.ToArray();
}

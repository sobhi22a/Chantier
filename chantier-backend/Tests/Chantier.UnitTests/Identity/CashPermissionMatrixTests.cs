using Chantier.Core.Entities.Identity;
using Chantier.Core.Identity;

namespace Chantier.UnitTests.Identity;

/// <summary>La matrice par defaut de la caisse est exactement le tableau « Permissions » de <c>docs/api/caisse-chef-chantier.md</c> (ADR 0024).</summary>
[TestFixture]
public class CashPermissionMatrixTests
{
    private static readonly Dictionary<string, string[]> Contract = new()
    {
        [Permissions.CashBoxesView] = [RoleNames.Admin, RoleNames.Direction, RoleNames.ChefChantier],
        [Permissions.CashBoxesViewAll] = [RoleNames.Admin, RoleNames.Direction],
        [Permissions.CashBoxesManage] = [RoleNames.Admin, RoleNames.Direction],
        [Permissions.CashBoxesUse] = [RoleNames.ChefChantier],
        [Permissions.CashExpensesControl] = [RoleNames.Admin, RoleNames.Direction],
        // Le chef gère les catégories depuis « Nouvelle dépense » (décision de l'utilisateur, 2026-12-25).
        [Permissions.CashCategoriesUpdate] = [RoleNames.Admin, RoleNames.Direction, RoleNames.ChefChantier],
    };

    public static IEnumerable<TestCaseData> Cells()
        => from role in RoleNames.All
           from permission in Contract.Keys
           select new TestCaseData(role, permission, Contract[permission].Contains(role)).SetName($"Caisse : {role} / {permission}");

    [TestCaseSource(nameof(Cells))]
    public void A_role_holds_a_cash_permission_exactly_when_the_contract_says_so(string role, string permission, bool expected)
        => Assert.That(RolePermissionMatrix.For(role).Contains(permission), Is.EqualTo(expected));

    [Test]
    public void The_cash_permissions_of_the_catalogue_are_those_of_the_contract()
        => Assert.That(Permissions.All().Where(permission => permission.StartsWith("Cash", StringComparison.Ordinal)), Is.EquivalentTo(Contract.Keys));

    [Test]
    public void Only_the_control_can_be_delegated_and_the_view_the_use_stay_assignable()
        => Assert.That(
            Permissions.ReservedToDirection,
            Is.EquivalentTo(new[] { Permissions.CashBoxesViewAll, Permissions.CashBoxesManage }));
}

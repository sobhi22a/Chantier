import { screen, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { http, HttpResponse } from "msw";

import { PERMISSIONS_BY_ROLE, apiUrl, server, setupMockServer } from "@chantier-frontend/testing";

import { mockSession, renderApp } from "../../testing/renderApp";

setupMockServer();

const permission = (code: string, reservedToDirection = false) => {
  const [resource = "", action = ""] = code.split(".");
  return { code, resource, action, reservedToAdmin: false, reservedToDirection };
};

describe("Écran des rôles : droits de la caisse (ADR 0024, H-ARCH-CAI-05)", () => {
  it("désactive, avec leur explication, les droits réservés à la direction ; le contrôle reste attribuable", async () => {
    mockSession("Admin");
    server.use(
      http.get(apiUrl("/roles"), () =>
        HttpResponse.json({
          items: [{ id: "r1", name: "ConducteurTravaux", description: null, isSystem: false, isLocked: false, userCount: 2, permissions: ["CashBoxes.View"], version: "1" }],
        }),
      ),
      http.get(apiUrl("/roles/permissions"), () =>
        HttpResponse.json({
          items: [
            permission("CashBoxes.View"),
            permission("CashBoxes.ViewAll", true),
            permission("CashBoxes.Manage", true),
            permission("CashBoxes.Use"),
            permission("CashExpenses.Control"),
            permission("CashCategories.Update"),
          ],
        }),
      ),
    );
    const user = userEvent.setup();
    renderApp("/admin/roles");

    await user.click(await screen.findByRole("button", { name: /^Modifier les droits de/ }));
    const dialog = await screen.findByRole("dialog");
    const box = (name: string) => within(dialog).getByRole("checkbox", { name }) as HTMLInputElement;

    expect(box("Caisses des chefs de chantier : Voir toutes les caisses").disabled).toBe(true);
    expect(box("Caisses des chefs de chantier : Ouvrir, alimenter et clôturer").disabled).toBe(true);
    expect(within(dialog).getAllByText("Réservé à la direction : ce droit ne se donne pas à un autre rôle.")).toHaveLength(2);
    // Les catégories se gèrent depuis la saisie d'une dépense : le droit se donne au chef de chantier.
    expect(box("Catégories de dépense de caisse : Modifier").disabled).toBe(false);
    // Voir (ajouté d'office avec le contrôle), tenir sa caisse et contrôler : attribuables.
    expect(box("Caisses des chefs de chantier : Voir").disabled).toBe(false);
    expect(box("Caisses des chefs de chantier : Voir").checked).toBe(true);
    expect(box("Caisses des chefs de chantier : Tenir sa caisse (titulaire)").disabled).toBe(false);
    expect(box("Dépenses de caisse : Contrôler les dépenses").disabled).toBe(false);
  });
});

describe("Droits de la caisse par rôle (contrat §2)", () => {
  it("donne tout à la direction et à l'administrateur, la caisse personnelle au chef, rien aux autres", () => {
    for (const role of ["Admin", "Direction"] as const) {
      expect(PERMISSIONS_BY_ROLE[role]).toEqual(expect.arrayContaining(["CashBoxes.View", "CashBoxes.ViewAll", "CashBoxes.Manage", "CashExpenses.Control", "CashCategories.Update"]));
      expect(PERMISSIONS_BY_ROLE[role]).not.toContain("CashBoxes.Use");
    }
    expect(PERMISSIONS_BY_ROLE.ChefChantier).toEqual(expect.arrayContaining(["CashBoxes.View", "CashBoxes.Use", "CashCategories.Update"]));
    expect(PERMISSIONS_BY_ROLE.ChefChantier).not.toContain("CashBoxes.Manage");
    expect(PERMISSIONS_BY_ROLE.ChefChantier).not.toContain("CashExpenses.Control");
    for (const role of ["ConducteurTravaux", "Achats", "ChefEquipe"] as const) {
      expect(PERMISSIONS_BY_ROLE[role].filter((code) => code.startsWith("Cash"))).toEqual([]);
    }
  });
});

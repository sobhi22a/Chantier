import { screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { http, HttpResponse } from "msw";

import { apiUrl, setupMockServer } from "@chantier-frontend/testing";

import { mockSession, renderApp } from "../../testing/renderApp";

const server = setupMockServer();

describe("menu : tâches et travail, types d'ouvrage", () => {
  it("ouvre « Tâches et travail » depuis le menu", async () => {
    mockSession("ChefChantier");
    server.use(http.get(apiUrl("/sites"), () => HttpResponse.json({ items: [], page: 1, pageSize: 100, totalCount: 0 })));
    const user = userEvent.setup();
    renderApp("/sites");

    const menu = await screen.findByRole("navigation", { name: "Menu principal" });
    await user.click(within(menu).getByRole("link", { name: "Tâches et travail" }));

    expect(await screen.findByRole("heading", { name: "Tâches et travail des ouvriers" })).toBeTruthy();
    expect(await screen.findByText("Aucun chantier.")).toBeTruthy();
  });

  it("ajoute un type d'ouvrage", async () => {
    mockSession("ConducteurTravaux");
    let sent: unknown;
    const school = { id: "00000000-0000-7000-8000-000000000e11", code: "School", nameFr: "École", nameAr: null, isSystem: true, isActive: true, version: "AAAAAAAAB9E=" };
    server.use(
      http.get(apiUrl("/site-types"), () => HttpResponse.json({ items: [school] })),
      http.post(apiUrl("/site-types"), async ({ request }) => {
        sent = await request.json();
        return HttpResponse.json({ ...school, code: "Mosquée", nameFr: "Mosquée", isSystem: false }, { status: 201 });
      }),
    );
    const user = userEvent.setup();
    renderApp("/site-types");

    await user.click(await screen.findByRole("button", { name: "Nouveau type" }));
    const dialog = await screen.findByRole("dialog");
    await user.type(within(dialog).getByRole("textbox", { name: /Nom en français/ }), "Mosquée");
    await user.click(within(dialog).getByRole("button", { name: "Créer" }));

    await waitFor(() => expect(sent).toEqual({ nameFr: "Mosquée", nameAr: null }));
  });
});

import { screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { http, HttpResponse } from "msw";

import { apiUrl, problem, setupMockServer } from "@chantier-frontend/testing";

import { mockSession, renderApp } from "../../testing/renderApp";

const server = setupMockServer();

const unit = (changes: Record<string, unknown> = {}) => ({
  id: "00000000-0000-7000-8000-000000000f01",
  code: "m2",
  nameFr: "Mètre carré",
  nameAr: "متر مربع",
  symbolFr: "m²",
  symbolAr: "م²",
  isActive: true,
  version: "AAAAAAAAB9E=",
  ...changes,
});

const TONNE = unit({ id: "00000000-0000-7000-8000-000000000f02", code: "t", nameFr: "Tonne", nameAr: "طن", symbolFr: "T", symbolAr: "طن", isActive: false });

describe("unités de mesure", () => {
  it("modifie le nom et le symbole avec la version lue", async () => {
    mockSession("Admin");
    let sent: unknown;
    server.use(
      http.get(apiUrl("/units"), () => HttpResponse.json({ items: [unit(), TONNE] })),
      http.put(apiUrl("/units/:unitId"), async ({ request }) => {
        sent = await request.json();
        return HttpResponse.json(unit({ symbolFr: "M2" }));
      }),
    );
    const user = userEvent.setup();
    renderApp("/catalog/units");

    // Une unité désactivée reste listée et se réactive ; aucun ajout ni suppression.
    expect(await screen.findByRole("button", { name: "Activer Tonne" })).toBeTruthy();
    expect(screen.queryByRole("button", { name: /Supprimer|Nouvelle unité/ })).toBeNull();

    await user.click(screen.getByRole("button", { name: "Modifier Mètre carré" }));
    const dialog = await screen.findByRole("dialog");
    const symbol = within(dialog).getByRole("textbox", { name: /Symbole en français/ });
    await user.clear(symbol);
    await user.type(symbol, "M2");
    await user.click(within(dialog).getByRole("button", { name: "Enregistrer" }));

    await waitFor(() => expect(sent).toEqual({ version: "AAAAAAAAB9E=", nameFr: "Mètre carré", symbolFr: "M2", nameAr: "متر مربع", symbolAr: "م²" }));
  });

  it("signale sous le nom qu'une autre unité le porte déjà", async () => {
    mockSession("Admin");
    server.use(
      http.get(apiUrl("/units"), () => HttpResponse.json({ items: [unit()] })),
      http.put(apiUrl("/units/:unitId"), () => problem(422, "UNITE_EXISTANTE")),
    );
    const user = userEvent.setup();
    renderApp("/catalog/units");

    await user.click(await screen.findByRole("button", { name: "Modifier Mètre carré" }));
    const dialog = await screen.findByRole("dialog");
    await user.click(within(dialog).getByRole("button", { name: "Enregistrer" }));

    expect(await within(dialog).findByText("Une unité porte déjà ce nom.")).toBeTruthy();
  });

  it("désactive après confirmation", async () => {
    mockSession("Admin");
    let called = false;
    server.use(
      http.get(apiUrl("/units"), () => HttpResponse.json({ items: [unit()] })),
      http.post(apiUrl("/units/:unitId/deactivate"), () => {
        called = true;
        return HttpResponse.json(unit({ isActive: false }));
      }),
    );
    const user = userEvent.setup();
    renderApp("/catalog/units");

    await user.click(await screen.findByRole("button", { name: "Désactiver Mètre carré" }));
    const dialog = await screen.findByRole("dialog");
    await user.click(within(dialog).getByRole("button", { name: "Désactiver" }));

    await waitFor(() => expect(called).toBe(true));
  });

  it("n'est pas proposée au menu d'un conducteur de travaux", async () => {
    mockSession("ConducteurTravaux");
    renderApp("/catalog/units");

    expect(await screen.findByRole("navigation", { name: "Menu principal" })).toBeTruthy();
    expect(screen.queryByRole("link", { name: "Unités de mesure" })).toBeNull();
    expect(screen.queryByRole("button", { name: /Modifier/ })).toBeNull();
  });
});

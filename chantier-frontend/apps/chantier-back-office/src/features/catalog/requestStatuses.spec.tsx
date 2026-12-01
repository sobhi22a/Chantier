import { screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { http, HttpResponse } from "msw";

import type { RequestSubStatusResponse } from "@chantier-frontend/api-core";
import { REQUEST_DEM009_ID, SITE_UV18_ID, apiUrl, makeRequest, makeRequestDetail, problem, server, setupMockServer } from "@chantier-frontend/testing";

import { mockMaterialsReads } from "../../testing/materialsMocks";
import { mockSession, renderApp } from "../../testing/renderApp";

setupMockServer();

afterEach(() => {
  document.documentElement.removeAttribute("lang");
  document.documentElement.removeAttribute("dir");
});

const QUOTE: RequestSubStatusResponse = {
  id: "00000000-0000-7000-8000-0000000005a1",
  parentStatus: "Requested",
  nameFr: "Devis demandé",
  nameAr: "طُلب عرض سعر",
  color: "yellow",
  sortOrder: 0,
  isActive: true,
  version: "7",
};

const catalogue = (subStatuses: RequestSubStatusResponse[] = [QUOTE], statuses: object[] = []) =>
  server.use(http.get(apiUrl("/request-statuses"), () => HttpResponse.json({ statuses, subStatuses })));

describe("Statuts des demandes (ADR 0020)", () => {
  it("est réservé à l'administrateur", async () => {
    mockSession("ConducteurTravaux");
    catalogue();
    const { router } = renderApp("/catalog/request-statuses");

    await waitFor(() => expect(router.state.location.pathname).toBe("/unauthorized"));
  });

  it("renomme et recolore un statut du flux", async () => {
    mockSession("Admin");
    catalogue();
    const bodies: unknown[] = [];
    server.use(
      http.put(apiUrl("/request-statuses/:status"), async ({ request, params }) => {
        bodies.push({ status: params["status"], ...((await request.json()) as object) });
        return HttpResponse.json({ status: "Ordered", labelFr: "Chez le fournisseur" });
      }),
    );
    const user = userEvent.setup();
    renderApp("/catalog/request-statuses");

    await user.click(await screen.findByRole("button", { name: "Modifier Commandée" }));
    const dialog = await screen.findByRole("dialog", { name: "Statut « Commandée »" });
    await user.type(within(dialog).getByRole("textbox", { name: "Libellé (français)" }), "Chez le fournisseur");
    await user.click(within(dialog).getByRole("button", { name: "Enregistrer" }));

    await waitFor(() => expect(bodies).toEqual([{ status: "Ordered", labelFr: "Chez le fournisseur", labelAr: null, color: null }]));
    expect(await screen.findByText("Statut enregistré.")).toBeTruthy();
  });

  it("crée un sous-statut et signale un nom déjà pris sous le champ", async () => {
    mockSession("Admin");
    catalogue([]);
    const bodies: unknown[] = [];
    server.use(
      http.post(apiUrl("/request-statuses/sub-statuses"), async ({ request }) => {
        bodies.push(await request.json());
        return problem(422, "SOUS_STATUT_EXISTANT");
      }),
    );
    const user = userEvent.setup();
    renderApp("/catalog/request-statuses");

    await user.click(await screen.findByRole("button", { name: "Nouveau sous-statut" }));
    const dialog = await screen.findByRole("dialog", { name: "Nouveau sous-statut" });
    await user.click(within(dialog).getByRole("button", { name: "Créer" }));
    expect(await within(dialog).findByText("Choisissez le statut.")).toBeTruthy();
    expect(bodies).toHaveLength(0);

    await user.click(within(dialog).getByRole("textbox", { name: /^Statut du flux/ }));
    await user.click(await screen.findByRole("option", { name: "Validée" }));
    await user.type(within(dialog).getByRole("textbox", { name: /^Nom \(français\)/ }), "Devis demandé");
    await user.click(within(dialog).getByRole("button", { name: "Créer" }));

    await waitFor(() => expect(bodies).toEqual([{ parentStatus: "Validated", nameFr: "Devis demandé", nameAr: null, color: "blue", sortOrder: 0 }]));
    expect(await within(dialog).findByText("Un sous-statut de même nom existe déjà pour ce statut.")).toBeTruthy();
  });

  it("supprime un sous-statut après confirmation ; un refus du serveur s'affiche", async () => {
    mockSession("Admin");
    catalogue();
    let deletions = 0;
    server.use(
      http.delete(apiUrl("/request-statuses/sub-statuses/:id"), () => {
        deletions += 1;
        return problem(422, "SOUS_STATUT_UTILISE");
      }),
    );
    const user = userEvent.setup();
    renderApp("/catalog/request-statuses");

    await user.click(await screen.findByRole("button", { name: "Supprimer Devis demandé" }));
    const dialog = await screen.findByRole("dialog", { name: "Supprimer ce sous-statut ?" });
    expect(deletions).toBe(0);
    await user.click(within(dialog).getByRole("button", { name: "Supprimer" }));

    expect(await screen.findByText("Des demandes portent ce sous-statut : désactivez-le.")).toBeTruthy();
    expect(deletions).toBe(1);
  });

  it("montre le libellé choisi et le sous-statut dans la liste", async () => {
    mockSession("ConducteurTravaux");
    catalogue([QUOTE], [{ status: "Requested", labelFr: "À étudier", color: "grape" }]);
    mockMaterialsReads({
      requests: [makeRequest({ status: "Requested", subStatus: { id: QUOTE.id, nameFr: QUOTE.nameFr, nameAr: QUOTE.nameAr ?? null, color: QUOTE.color } })],
    });
    renderApp("/materials/to-approve");

    const table = await screen.findByRole("table");
    expect(await within(table).findByText("À étudier")).toBeTruthy();
    expect(within(table).getByText("Devis demandé")).toBeTruthy();
  });

  it("pose un sous-statut depuis la fiche, parmi ceux du statut courant", async () => {
    mockSession("ConducteurTravaux");
    mockMaterialsReads({ detail: makeRequestDetail({ status: "Requested" }) });
    catalogue([QUOTE, { ...QUOTE, id: "00000000-0000-7000-8000-0000000005a2", parentStatus: "Ordered", nameFr: "Camion en route" }]);
    const bodies: unknown[] = [];
    server.use(
      http.post(apiUrl("/sites/:siteId/requests/:requestId/sub-status"), async ({ request }) => {
        bodies.push(await request.json());
        return HttpResponse.json(makeRequestDetail({ status: "Requested" }));
      }),
    );
    const user = userEvent.setup();
    renderApp(`/materials/requests/${SITE_UV18_ID}/${REQUEST_DEM009_ID}`);

    const drawer = await screen.findByRole("dialog");
    await user.click(await within(drawer).findByRole("textbox", { name: "Sous-statut" }));
    expect(screen.queryByRole("option", { name: "Camion en route" })).toBeNull();
    await user.click(await screen.findByRole("option", { name: "Devis demandé" }));

    await waitFor(() => expect(bodies).toEqual([{ subStatusId: QUOTE.id }]));
    expect(await screen.findByText("Sous-statut de DEM-009 enregistré.")).toBeTruthy();
  });

  it("garde le sous-statut quand on re-clique celui qui est choisi", async () => {
    mockSession("ConducteurTravaux");
    const chosen = { id: QUOTE.id, nameFr: QUOTE.nameFr, nameAr: QUOTE.nameAr ?? null, color: QUOTE.color };
    mockMaterialsReads({ detail: makeRequestDetail({ status: "Requested", subStatus: chosen }) });
    catalogue([QUOTE]);
    const bodies: unknown[] = [];
    server.use(
      http.post(apiUrl("/sites/:siteId/requests/:requestId/sub-status"), async ({ request }) => {
        bodies.push(await request.json());
        return HttpResponse.json(makeRequestDetail({ status: "Requested" }));
      }),
    );
    const user = userEvent.setup();
    renderApp(`/materials/requests/${SITE_UV18_ID}/${REQUEST_DEM009_ID}`);

    const drawer = await screen.findByRole("dialog");
    const picker = await within(drawer).findByRole("textbox", { name: "Sous-statut" });
    await waitFor(() => expect((picker as HTMLInputElement).value).toBe(QUOTE.nameFr));
    await user.click(picker);
    await user.click(await screen.findByRole("option", { name: QUOTE.nameFr }));
    // Le temps qu'un envoi éventuel parte.
    await new Promise((resolve) => setTimeout(resolve, 200));

    expect(bodies).toHaveLength(0);
    expect((picker as HTMLInputElement).value).toBe(QUOTE.nameFr);
  });
});

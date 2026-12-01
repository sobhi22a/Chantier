import { screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { http, HttpResponse } from "msw";

import type { MaterialRequestResponse } from "@chantier-frontend/api-core";
import {
  REQUEST_DEM009_ID,
  SITE_UV18_ID,
  apiUrl,
  makeRequest,
  makeRequestDetail,
  makeSite,
  problem,
  server,
  setupMockServer,
} from "@chantier-frontend/testing";

import { mockMaterialsReads } from "../../testing/materialsMocks";
import { mockSession, renderApp } from "../../testing/renderApp";

setupMockServer();

afterEach(() => {
  document.documentElement.removeAttribute("lang");
  document.documentElement.removeAttribute("dir");
});

const GROUP_ID = "00000000-0000-7000-8000-0000000000f9";
const lineId = (rank: number) => `00000000-0000-7000-8000-0000000009${String(rank).padStart(2, "0")}`;

const lines = (statuses: ("Requested" | "Validated")[], lineCount = statuses.length) =>
  statuses.map((status, index) =>
    makeRequest({
      id: lineId(index + 1),
      groupId: GROUP_ID,
      lineNumber: index + 1,
      lineCount,
      number: index === 0 ? "DEM-014" : `DEM-014/0${index + 1}`,
      groupNote: "Coulage de la dalle",
      status,
    }),
  );

const openCreateForm = async (user: ReturnType<typeof userEvent.setup>) => {
  await screen.findByRole("table");
  await user.click(screen.getByRole("button", { name: "Nouvelle demande" }));
  return screen.findByRole("dialog", { name: "Nouvelle demande" });
};

const addCement = async (user: ReturnType<typeof userEvent.setup>, dialog: HTMLElement, quantity: string) => {
  await user.click(within(dialog).getByRole("textbox", { name: /^Produit/ }));
  await user.click(await screen.findByRole("option", { name: "Ciment CPJ 42,5" }));
  await waitFor(() => expect((within(dialog).getByRole("textbox", { name: /^Unité/ }) as HTMLInputElement).value).toBe("Sac"));
  await user.type(within(dialog).getByRole("textbox", { name: /^Quantité/ }), quantity);
  await user.click(within(dialog).getByRole("button", { name: "Ajouter un autre produit" }));
};

describe("Demandes à plusieurs produits (ADR 0019)", () => {
  it("envoie les produits ajoutés sous une seule demande, la ligne en cours comprise", async () => {
    mockSession("ChefChantier");
    mockMaterialsReads({ sites: [makeSite()], requests: [] });
    const bodies: unknown[] = [];
    server.use(
      http.post(apiUrl("/sites/:siteId/request-groups"), async ({ request }) => {
        bodies.push(await request.json());
        return HttpResponse.json({ id: GROUP_ID, number: "DEM-014", note: "Coulage", lines: lines(["Requested", "Requested"]) }, { status: 201 });
      }),
    );
    const user = userEvent.setup();
    renderApp("/materials/requests");
    await user.click(await screen.findByRole("button", { name: "Nouvelle demande" }));
    const dialog = await screen.findByRole("dialog", { name: "Nouvelle demande" });

    await addCement(user, dialog, "300");
    const added = within(dialog).getByRole("list", { name: "Produits de la demande" });
    expect(within(added).getByText(/Ciment CPJ 42,5/)).toBeTruthy();
    // Le produit repart à vide ; le chantier ne change plus tant que des lignes sont ajoutées.
    expect((within(dialog).getByRole("textbox", { name: /^Quantité/ }) as HTMLInputElement).value).toBe("");
    expect((within(dialog).getByRole("textbox", { name: /^Chantier/ }) as HTMLInputElement).disabled).toBe(true);

    await user.click(within(dialog).getByRole("radio", { name: "Autre produit (hors catalogue)" }));
    await user.type(within(dialog).getByRole("textbox", { name: /^Nom du produit/ }), "Poignées de porte");
    await user.type(within(dialog).getByRole("textbox", { name: /^Quantité/ }), "40");
    await user.click(within(dialog).getByRole("textbox", { name: /^Unité/ }));
    await user.click(await screen.findByRole("option", { name: "Pièce" }));
    await user.type(within(dialog).getByRole("textbox", { name: /^Remarque générale/ }), "Coulage");
    await user.click(within(dialog).getByRole("button", { name: "Créer la demande (2 produits)" }));

    await waitFor(() => expect(bodies).toHaveLength(1));
    expect(bodies[0]).toMatchObject({
      note: "Coulage",
      lines: [
        { productId: "00000000-0000-7000-8000-0000000000d1", quantity: { value: 300, unit: "sac" } },
        { productId: null, freeProductName: "Poignées de porte", quantity: { value: 40, unit: "u" } },
      ],
    });
    expect(await screen.findByText("Demande DEM-014 créée avec 2 produits.")).toBeTruthy();
  });

  it("n'exige pas de remplir la ligne en cours, et montre les lignes que le serveur refuse", async () => {
    mockSession("ChefChantier");
    mockMaterialsReads({ sites: [makeSite()] });
    const bodies: { lines: unknown[] }[] = [];
    server.use(
      http.post(apiUrl("/sites/:siteId/request-groups"), async ({ request }) => {
        bodies.push((await request.json()) as { lines: unknown[] });
        return problem(422, "PRODUIT_INACTIF", { errors: { "lines[0]": ["PRODUIT_INACTIF"] } });
      }),
    );
    const user = userEvent.setup();
    renderApp("/materials/requests");
    const dialog = await openCreateForm(user);

    await addCement(user, dialog, "300");
    await user.click(within(dialog).getByRole("button", { name: "Créer la demande (1 produit)" }));

    await waitFor(() => expect(bodies).toHaveLength(1));
    expect(bodies[0]?.lines).toHaveLength(1);
    expect(await within(dialog).findByText(/^Ligne 1 \(Ciment CPJ 42,5\) :/)).toBeTruthy();
    // La saisie reste : on retire la ligne fautive et on recommence.
    await user.click(within(dialog).getByRole("button", { name: "Retirer la ligne 1" }));
    expect(within(dialog).queryByRole("list", { name: "Produits de la demande" })).toBeNull();
  });

  it("propose les produits récents du chantier avec leur dernière unité", async () => {
    mockSession("ChefChantier");
    mockMaterialsReads({ sites: [makeSite()] });
    const user = userEvent.setup();
    renderApp("/materials/requests");
    const dialog = await openCreateForm(user);

    const recent = await within(dialog).findByRole("group", { name: "Récents :" });
    await user.click(within(recent).getByRole("button", { name: "Ciment CPJ 42,5" }));

    await waitFor(() => expect((within(dialog).getByRole("textbox", { name: /^Unité/ }) as HTMLInputElement).value).toBe("Sac"));
    expect((within(dialog).getByRole("textbox", { name: /^Produit/ }) as HTMLInputElement).value).toBe("Ciment CPJ 42,5");
  });

  it("groupe les lignes sous leur demande et valide toutes les lignes affichées d'un geste (CA-MAT-003.10)", async () => {
    mockSession("ConducteurTravaux");
    mockMaterialsReads({ requests: lines(["Requested", "Requested"], 3) });
    const bodies: unknown[] = [];
    server.use(
      http.post(apiUrl("/sites/:siteId/requests/batch/approve"), async ({ request }) => {
        bodies.push(await request.json());
        return HttpResponse.json({ results: [1, 2].map((rank) => ({ requestId: lineId(rank), outcome: "applied" })) });
      }),
    );
    const user = userEvent.setup();
    renderApp("/materials/to-approve");

    const table = await screen.findByRole("table");
    expect(within(table).getByText("3 produits")).toBeTruthy();
    expect(within(table).getByText("2 affichés sur 3")).toBeTruthy();
    expect(within(table).getByText("Coulage de la dalle")).toBeTruthy();
    // La case de l'en-tête coche toutes les lignes affichées de la demande.
    await user.click(within(table).getByRole("checkbox", { name: "Sélectionner toute la demande DEM-014" }));
    expect(screen.getByText("2 demandes sélectionnées")).toBeTruthy();

    await user.click(within(table).getByRole("button", { name: "Valider les 2 lignes de DEM-014" }));

    await waitFor(() => expect(bodies).toEqual([{ requestIds: [lineId(1), lineId(2)] }]));
    expect(await screen.findByText("DEM-014 : 2 lignes validées.")).toBeTruthy();
  });

  it("refuse les lignes d'une demande avec un seul motif", async () => {
    mockSession("ConducteurTravaux");
    mockMaterialsReads({ requests: lines(["Requested", "Requested"]) });
    const refused: string[] = [];
    server.use(
      http.post(apiUrl("/sites/:siteId/requests/:requestId/reject"), ({ params }) => {
        refused.push(String(params["requestId"]));
        return HttpResponse.json(makeRequestDetail({ status: "Rejected" }));
      }),
    );
    const user = userEvent.setup();
    renderApp("/materials/to-approve");

    await user.click(await screen.findByRole("button", { name: "Autres actions sur la demande DEM-014" }));
    await user.click(await screen.findByRole("menuitem", { name: "Refuser les 2 lignes" }));
    const dialog = await screen.findByRole("dialog", { name: "Refuser les 2 lignes de DEM-014" });
    await user.click(within(dialog).getByRole("textbox", { name: /^Motif/ }));
    await user.click((await screen.findAllByRole("option"))[0] as HTMLElement);
    await user.click(within(dialog).getByRole("button", { name: /refus/i }));

    await waitFor(() => expect(refused).toEqual([lineId(1), lineId(2)]));
  });

  it("montre les autres lignes dans la fiche d'une demande", async () => {
    mockSession("ChefChantier");
    const [first, second] = lines(["Requested", "Validated"]) as [MaterialRequestResponse, MaterialRequestResponse];
    mockMaterialsReads({
      requests: [first, second],
      detail: makeRequestDetail({
        ...first,
        id: REQUEST_DEM009_ID,
        lines: [
          { id: REQUEST_DEM009_ID, lineNumber: 1, number: "DEM-014", product: first.product, quantity: first.quantity, status: "Requested" },
          { id: lineId(2), lineNumber: 2, number: "DEM-014/02", product: second.product, quantity: second.quantity, status: "Validated" },
        ],
      }),
    });
    renderApp(`/materials/requests/${SITE_UV18_ID}/${REQUEST_DEM009_ID}`);

    const drawer = await screen.findByRole("dialog");
    expect(await within(drawer).findByText("Demande DEM-014 : 2 lignes")).toBeTruthy();
    expect(within(drawer).getByRole("link", { name: /DEM-014\/02/ }).getAttribute("href")).toContain(lineId(2));
  });
});

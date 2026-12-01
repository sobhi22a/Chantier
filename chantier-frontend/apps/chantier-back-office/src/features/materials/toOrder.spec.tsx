import { screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { http, HttpResponse } from "msw";

import { todayDateOnly } from "@chantier-frontend/i18n";
import {
  PERMISSIONS_BY_ROLE,
  REQUEST_DEM009_ID,
  SITE_OL40_ID,
  SITE_UV18_ID,
  SUPPLIER_SIGMA_ID,
  apiUrl,
  makeDelivery,
  makeFollowUp,
  makeOrder,
  makeProduct,
  makeRequest,
  makeRequestDetail,
  makeSite,
  problem,
  server,
  setupMockServer,
  type TestRole,
} from "@chantier-frontend/testing";

import { makeOrderPreview, mockMaterialsReads } from "../../testing/materialsMocks";
import { mockSession, renderApp } from "../../testing/renderApp";

setupMockServer();

const NBSP = String.fromCharCode(160);
const detailPath = `/materials/to-order/${SITE_UV18_ID}/${REQUEST_DEM009_ID}`;
const validated = () => makeRequest({ status: "Validated" });

/** Une quantité affichée « <nombre> unité » : le nombre est isolé (bdi), le texte complet est celui du <span> englobant. */
const quantityMatcher = (text: string) => (_content: string, element: Element | null) =>
  element?.tagName === "SPAN" && element.textContent === text && element.querySelector("bdi") !== null;

const orderedDetail = (overrides = {}) =>
  makeRequestDetail({ status: "Ordered", order: makeOrder(), deliveries: [], receivedQuantity: { value: 0, unit: "sac" }, remainingQuantity: { value: 300, unit: "sac" }, ...overrides });

afterEach(() => {
  document.documentElement.removeAttribute("lang");
  document.documentElement.removeAttribute("dir");
});

describe("À commander : file des Achats (CA-MAT-005.1)", () => {
  it("liste les demandes validées et les totaux par produit et par unité, sans jamais mélanger deux unités (CA-MAT-013.2, 013.3)", async () => {
    mockSession("Achats");
    const { listRequests } = mockMaterialsReads({
      requests: [validated()],
      followUp: makeFollowUp({
        toOrderTotals: [
          { productId: "p1", name: "Ciment CPJ 42,5", total: { value: 400, unit: "sac" }, massEquivalent: { value: 20, unit: "t" }, requestCount: 3 },
          { productId: "p2", name: "Sable 0/3", total: { value: 24, unit: "m3" }, massEquivalent: null, requestCount: 1 },
          { productId: "p2", name: "Sable 0/3", total: { value: 10, unit: "t" }, massEquivalent: null, requestCount: 1 },
        ],
      }),
    });
    renderApp(`/materials/to-order?siteId=${SITE_UV18_ID}`);

    const totals = await screen.findByRole("region", { name: "Totaux à commander" });
    const rows = within(totals).getAllByRole("row");
    // En-tête + une ligne par produit et par famille d'unités : 24 m³ et 10 T de sable restent deux lignes.
    expect(rows).toHaveLength(4);
    expect(within(rows[1] as HTMLElement).getByText(quantityMatcher(`400${NBSP}sacs`))).toBeTruthy();
    expect(within(rows[1] as HTMLElement).getByText(quantityMatcher(`20${NBSP}T`))).toBeTruthy();
    expect(within(rows[2] as HTMLElement).getByText(quantityMatcher(`24${NBSP}m³`))).toBeTruthy();
    expect(within(rows[3] as HTMLElement).getByText(quantityMatcher(`10${NBSP}T`))).toBeTruthy();

    expect(listRequests[0]?.searchParams.get("view")).toBe("toOrder");
    expect(await screen.findByRole("button", { name: "Commander DEM-009" })).toBeTruthy();
  });

  it("demande de choisir un chantier pour afficher les totaux quand l'utilisateur en a plusieurs", async () => {
    mockSession("Achats");
    mockMaterialsReads({ requests: [validated()] });
    renderApp("/materials/to-order");

    expect(await screen.findByText("Choisissez un chantier pour voir les totaux par produit.")).toBeTruthy();
  });

  it("affiche l'état vide", async () => {
    mockSession("Achats");
    mockMaterialsReads({ requests: [] });
    renderApp("/materials/to-order");

    expect(await screen.findByText("Aucune demande à commander.")).toBeTruthy();
  });

  it("montre la file en arabe : RTL, bouton et totaux traduits, quantités de gauche à droite", async () => {
    mockSession("Achats", { language: "ar" });
    mockMaterialsReads({ requests: [validated()] });
    renderApp(`/materials/to-order?siteId=${SITE_UV18_ID}`, "ar");

    expect(await screen.findByRole("heading", { level: 1, name: "طلبات المواد" })).toBeTruthy();
    expect((screen.getByRole("radio", { name: /^للطلبية/ }) as HTMLInputElement).checked).toBe(true);
    expect(document.documentElement.dir).toBe("rtl");
    expect(await screen.findByRole("button", { name: /تقديم طلبية للطلب.*DEM-009/ })).toBeTruthy();
    const totals = await screen.findByRole("region", { name: "المجاميع المطلوب طلبها" });
    const ltr = [...totals.querySelectorAll('bdi[dir="ltr"]')].map((node) => node.textContent);
    expect(ltr).toContain("400");
  });
});

/** Bouton de la fenêtre dès qu'il est actif : l'aperçu des prix doit d'abord être lu. */
const enabled = async (dialog: HTMLElement, name: string) => {
  const button = await within(dialog).findByRole("button", { name });
  await waitFor(() => expect((button as HTMLButtonElement).disabled).toBe(false), { timeout: 3000 });
  return button;
};

const created = (number: string) => ({
  id: "00000000-0000-7000-8000-000000000e01",
  number,
  supplierId: SUPPLIER_SIGMA_ID,
  supplierName: "Cimenterie Sigma (fictive)",
  orderDate: "2026-11-27",
  lines: [],
});

type OrderBody = Record<string, unknown> & { clientId: string; lines: { requestId: string; expectedAmount: number | null; unitPrice?: number }[] };

const capturePurchaseOrders = (...responses: (() => Response)[]) => {
  const bodies: OrderBody[] = [];
  server.use(
    http.post(apiUrl("/sites/:siteId/purchase-orders"), async ({ request }) => {
      bodies.push((await request.json()) as OrderBody);
      const respond = responses[Math.min(bodies.length, responses.length) - 1];
      return respond ? respond() : HttpResponse.json(created("BC-003"), { status: 201 });
    }),
  );
  return bodies;
};

const openSingle = async (user: ReturnType<typeof userEvent.setup>) => {
  await user.click(await screen.findByRole("button", { name: "Commander DEM-009" }));
  const dialog = await screen.findByRole("dialog", { name: "Commander DEM-009" });
  await waitFor(() => expect((within(dialog).getAllByRole("textbox", { name: /^Fournisseur/ })[0] as HTMLInputElement).value).not.toBe(""));
  return dialog;
};

const priceInput = (dialog: HTMLElement) => within(dialog).findByRole("textbox", { name: /^Prix unitaire HT — DEM-009/ });

describe("Commander une demande (CA-MAT-005.2 à 005.5)", () => {
  it("montre la ligne en tableau avec le prix de la fiche et le total, puis propose d'imprimer le bon créé", async () => {
    mockSession("Achats");
    mockMaterialsReads({ requests: [validated()] });
    const bodies = capturePurchaseOrders();
    const print = vi.spyOn(window, "print").mockImplementation(() => undefined);
    const user = userEvent.setup();
    renderApp("/materials/to-order");

    const dialog = await openSingle(user);
    // Quantité et unité sont celles de la demande, sans champ ; le prix de la fiche est prérempli.
    expect(within(dialog).queryByRole("textbox", { name: /^Quantité/ })).toBeNull();
    expect(((await priceInput(dialog)) as HTMLInputElement).value).toBe("780");
    const cells = within(within(dialog).getAllByRole("row")[1] as HTMLElement).getAllByRole("cell");
    expect(cells[2]?.textContent).toBe("300");
    expect(cells[3]?.textContent).toBe("sacs");
    expect(cells[4]?.textContent).toMatch(/Par sac/);
    expect(cells[5]?.textContent).toMatch(/234.000,00.DZD/);
    expect(await within(dialog).findByText(/Total HT : 234.000,00.DZD/)).toBeTruthy();
    expect((within(dialog).getAllByRole("textbox", { name: /^Fournisseur/ })[0] as HTMLInputElement).value).toBe("Cimenterie Sigma (fictive)");

    await user.click(await enabled(dialog, "Commander"));

    await waitFor(() => expect(bodies).toHaveLength(1));
    expect(bodies[0]).toMatchObject({ supplierId: SUPPLIER_SIGMA_ID, orderDate: todayDateOnly() });
    // Au prix de la fiche, aucun prix ne part : le montant vu est rappelé pour détecter un changement.
    expect(bodies[0]?.lines).toEqual([{ requestId: REQUEST_DEM009_ID, expectedAmount: 234000 }]);
    const done = await screen.findByRole("dialog", { name: "1 bon de commande créé." });
    await user.click(await enabled(done, "Imprimer le bon BC-003"));
    await waitFor(() => expect(print).toHaveBeenCalled());
    expect(document.querySelector(".print-sheet")?.textContent).toMatch(/Total HT : 234.000,00.DZD/);
    window.dispatchEvent(new Event("afterprint"));
    print.mockRestore();
  });

  it("permet de changer le prix : le serveur recalcule montant et total, et le prix saisi part avec la commande", async () => {
    mockSession("Achats");
    mockMaterialsReads({ requests: [validated()] });
    const bodies = capturePurchaseOrders();
    const user = userEvent.setup();
    renderApp("/materials/to-order");

    const dialog = await openSingle(user);
    const price = await priceInput(dialog);
    await user.clear(price);
    await user.type(price, "800");

    expect(await within(dialog).findByText(/Total HT : 240.000,00.DZD/, {}, { timeout: 3000 })).toBeTruthy();
    expect(within(dialog).getByText(/Fiche produit : 780,00.DZD/)).toBeTruthy();
    await user.click(await enabled(dialog, "Commander"));

    await waitFor(() => expect(bodies).toHaveLength(1));
    expect(bodies[0]?.lines).toEqual([{ requestId: REQUEST_DEM009_ID, expectedAmount: 240000, unitPrice: 800 }]);
  });

  it("refuse un prix nul, et « Annuler le changement » revient au prix de la fiche", async () => {
    mockSession("Achats");
    mockMaterialsReads({ requests: [validated()] });
    const user = userEvent.setup();
    renderApp("/materials/to-order");

    const dialog = await openSingle(user);
    const price = await priceInput(dialog);
    await user.clear(price);
    await user.type(price, "0");

    expect(await within(dialog).findByText("Le prix doit être supérieur à 0, avec deux décimales au plus.")).toBeTruthy();
    expect((within(dialog).getByRole("button", { name: "Commander" }) as HTMLButtonElement).disabled).toBe(true);
    await user.click(within(dialog).getByRole("button", { name: "Annuler le changement" }));
    expect((price as HTMLInputElement).value).toBe("780");
    await enabled(dialog, "Commander");
  });

  it("garde le même clientId quand on réessaie après un échec : une seule commande côté serveur (CA-MAT-005.5)", async () => {
    mockSession("Achats");
    mockMaterialsReads({ requests: [validated()] });
    const bodies = capturePurchaseOrders(
      () => problem(500, "ERREUR_INTERNE"),
      () => HttpResponse.json(created("BC-003"), { status: 201 }),
    );
    const user = userEvent.setup();
    renderApp("/materials/to-order");

    const dialog = await openSingle(user);
    await user.click(await enabled(dialog, "Commander"));
    expect(await within(dialog).findByText("Erreur du serveur. Réessayez ; si le problème continue, donnez la référence au support.")).toBeTruthy();
    await user.click(await enabled(dialog, "Commander"));

    await waitFor(() => expect(bodies).toHaveLength(2));
    expect(bodies[0]?.clientId).toBe(bodies[1]?.clientId);
  });

  it("dit « déjà commandée » sur la ligne quand une autre personne a commandé entre-temps (COMMANDE_EXISTANTE)", async () => {
    mockSession("Achats");
    mockMaterialsReads({ requests: [validated()] });
    capturePurchaseOrders(() => problem(422, "COMMANDE_EXISTANTE", { errors: { [REQUEST_DEM009_ID]: ["COMMANDE_EXISTANTE"] } }));
    const user = userEvent.setup();
    renderApp("/materials/to-order");

    const dialog = await openSingle(user);
    await user.click(await enabled(dialog, "Commander"));

    expect(await within(dialog).findByText("Cette demande est déjà commandée.")).toBeTruthy();
    expect(within(dialog).getByRole("button", { name: "Retirer les demandes refusées" })).toBeTruthy();
  });

  it("produit sans prix : commande bloquée, le prix se saisit sur la fiche et débloque la ligne", async () => {
    mockSession("Achats");
    const request = validated();
    const productId = request.product.productId as string;
    mockMaterialsReads({ requests: [request], products: [makeProduct({ unitPrices: [] })] });
    let saved: Record<string, unknown> | null = null;
    server.use(
      http.post(apiUrl("/order-suggestions/prices"), () =>
        HttpResponse.json(
          saved
            ? makeOrderPreview([{ requestId: request.id }], [request])
            : { lines: [{ requestId: request.id, productId, blocker: "PRIX_PRODUIT_MANQUANT" }], commercial: { total: 0, unpricedLineCount: 1 } },
        ),
      ),
      http.put(apiUrl("/products/:productId"), async ({ request: sent }) => {
        saved = (await sent.json()) as Record<string, unknown>;
        return HttpResponse.json(makeProduct());
      }),
    );
    const user = userEvent.setup();
    renderApp("/materials/to-order");

    const dialog = await openSingle(user);
    expect(await within(dialog).findByText("Le produit n'a pas de prix : saisissez-le sur sa fiche.")).toBeTruthy();
    expect((within(dialog).getByRole("button", { name: "Commander" }) as HTMLButtonElement).disabled).toBe(true);

    await user.click(within(dialog).getByRole("button", { name: "Ouvrir la fiche produit pour DEM-009" }));
    const sheet = await screen.findByRole("dialog", { name: "Modifier le produit" });
    await user.type(within(sheet).getByRole("textbox", { name: /^Prix par Sac/ }), "780");
    await user.click(within(sheet).getByRole("button", { name: "Enregistrer" }));

    await waitFor(() => expect(saved).toMatchObject({ unitPrices: [{ unit: "sac", price: 780 }] }));
    await enabled(dialog, "Commander");
    expect(within(dialog).getByText(/Total HT : 234.000,00.DZD/)).toBeTruthy();
  });

  it("produit hors catalogue : « Ajouter au catalogue » crée la fiche préremplie puis la rattache à la demande", async () => {
    mockSession("Achats");
    const free = makeRequest({ status: "Validated", product: { productId: null, name: null, nameAr: null, freeName: "Cales fictives" } });
    mockMaterialsReads({ requests: [free] });
    let linked: unknown = null;
    let body: Record<string, unknown> | null = null;
    server.use(
      http.post(apiUrl("/order-suggestions/prices"), () =>
        HttpResponse.json(makeOrderPreview([{ requestId: free.id }], [linked ? validated() : free])),
      ),
      http.post(apiUrl("/products"), async ({ request: sent }) => {
        body = (await sent.json()) as Record<string, unknown>;
        return HttpResponse.json(makeProduct({ nameFr: "Cales fictives" }), { status: 201 });
      }),
      http.post(apiUrl("/sites/:siteId/requests/:requestId/link-product"), async ({ request: sent }) => {
        linked = await sent.json();
        return HttpResponse.json(makeRequestDetail({ status: "Validated" }));
      }),
    );
    const user = userEvent.setup();
    renderApp("/materials/to-order");

    await user.click(await screen.findByRole("button", { name: "Commander DEM-009" }));
    const dialog = await screen.findByRole("dialog", { name: "Commander DEM-009" });
    await user.click(await within(dialog).findByRole("button", { name: "Ajouter au catalogue le produit de DEM-009" }));
    const sheet = await screen.findByRole("dialog", { name: "Nouveau produit" });
    expect((within(sheet).getByRole("textbox", { name: /^Nom en français/ }) as HTMLInputElement).value).toBe("Cales fictives");
    await user.type(within(sheet).getByRole("textbox", { name: /^Prix par Sac/ }), "780");
    await user.type(within(sheet).getByRole("textbox", { name: /^Masse d'un sac/ }), "50");
    await user.click(within(sheet).getByRole("button", { name: "Créer" }));

    await waitFor(() => expect(linked).toEqual({ productId: makeProduct().id }));
    expect(body).toMatchObject({ nameFr: "Cales fictives", defaultUnit: "sac", unitPrices: [{ unit: "sac", price: 780 }] });
    await waitFor(() => expect(within(dialog).queryByText(/Produit hors catalogue/)).toBeNull());
  });

  it("prix changé depuis l'aperçu (PRIX_MODIFIE) : la ligne reste, les montants sont à vérifier", async () => {
    mockSession("Achats");
    mockMaterialsReads({ requests: [validated()] });
    capturePurchaseOrders(() => problem(422, "PRIX_MODIFIE", { errors: { [REQUEST_DEM009_ID]: ["PRIX_MODIFIE"] } }));
    const user = userEvent.setup();
    renderApp("/materials/to-order");

    const dialog = await openSingle(user);
    await user.click(await enabled(dialog, "Commander"));

    expect(await within(dialog).findByText("Un prix a changé : vérifiez les montants puis commandez à nouveau.")).toBeTruthy();
    expect(within(dialog).queryByRole("button", { name: "Retirer les demandes refusées" })).toBeNull();
    await enabled(dialog, "Commander");
  });

  it("sans Prices.View, la fenêtre n'a ni prix ni référence externe et rien n'en part (CA-MAT-009.3)", async () => {
    mockSession("Achats", { permissions: PERMISSIONS_BY_ROLE.Achats.filter((permission) => permission !== "Prices.View") });
    mockMaterialsReads({ requests: [validated()] });
    server.use(
      http.post(apiUrl("/order-suggestions/prices"), () => HttpResponse.json(makeOrderPreview([{ requestId: REQUEST_DEM009_ID }], [validated()], false))),
    );
    const bodies = capturePurchaseOrders();
    const user = userEvent.setup();
    renderApp("/materials/to-order");

    const dialog = await openSingle(user);
    expect(within(dialog).queryByRole("columnheader", { name: /Prix unitaire|Montant/ })).toBeNull();
    expect(within(dialog).queryByRole("textbox", { name: /^(Référence externe|Prix unitaire)/ })).toBeNull();
    const submit = await enabled(dialog, "Commander");
    expect(dialog.textContent).not.toMatch(/Total HT|DZD/);
    await user.click(submit);

    await waitFor(() => expect(bodies).toHaveLength(1));
    expect(bodies[0]).not.toHaveProperty("purchaseOrderNumber");
    expect(bodies[0]?.lines).toEqual([{ requestId: REQUEST_DEM009_ID, expectedAmount: null }]);
  });
});

describe("Commande dans la fiche d'une demande (CA-MAT-005.6, 005.7, 008.5)", () => {
  it("montre le fournisseur, les dates, le prix par unité et le montant calculé par le serveur aux rôles « prix »", async () => {
    mockSession("Achats");
    mockMaterialsReads({ requests: [validated()], detail: orderedDetail() });
    renderApp(detailPath);

    const drawer = await screen.findByRole("dialog", { name: "Demande DEM-009" });
    const order = await within(drawer).findByRole("group", { name: "Commande" });
    expect(within(order).getByText("Cimenterie Sigma (fictive)")).toBeTruthy();
    expect(within(order).getByText("26/11/2026")).toBeTruthy();
    expect(within(order).getByText(/780,00.DZD par sac/)).toBeTruthy();
    expect(within(order).getByText(/234.000,00.DZD/)).toBeTruthy();
    expect(within(order).getByText("BC-2026-044")).toBeTruthy();
    expect(within(drawer).getByRole("button", { name: "Modifier la commande" })).toBeTruthy();
    expect(within(drawer).getByRole("button", { name: "Annuler la commande" })).toBeTruthy();
  });

  it("ne montre ni prix, ni montant, ni n° de bon de commande à un chef de chantier, et aucun bouton de commande (CA-MAT-005.12)", async () => {
    mockSession("ChefChantier");
    mockMaterialsReads({ detail: orderedDetail({ order: makeOrder({ commercial: undefined }) }) });
    renderApp(`/materials/requests/${SITE_UV18_ID}/${REQUEST_DEM009_ID}`);

    const drawer = await screen.findByRole("dialog", { name: "Demande DEM-009" });
    const order = await within(drawer).findByRole("group", { name: "Commande" });
    expect(within(order).getByText("Cimenterie Sigma (fictive)")).toBeTruthy();
    expect(drawer.textContent).not.toMatch(/DZD/);
    expect(drawer.textContent).not.toMatch(/BC-2026-044/);
    expect(within(drawer).queryByRole("button", { name: "Modifier la commande" })).toBeNull();
    expect(within(drawer).queryByRole("button", { name: "Annuler la commande" })).toBeNull();
    expect(within(drawer).queryByRole("button", { name: "Commander" })).toBeNull();
  });

  it("avertit quand la livraison prévue dépasse la date de besoin, sans bloquer (CA-MAT-005.4)", async () => {
    mockSession("ConducteurTravaux");
    mockMaterialsReads({ detail: orderedDetail({ order: makeOrder({ plannedAfterNeedDays: 3 }) }) });
    renderApp(`/materials/requests/${SITE_UV18_ID}/${REQUEST_DEM009_ID}`);

    const drawer = await screen.findByRole("dialog", { name: "Demande DEM-009" });
    expect(await within(drawer).findByText("Livraison prévue 3 jours après le besoin.")).toBeTruthy();
    // Le conducteur voit la commande mais n'a pas le bouton (CA-MAT-005.9).
    expect(within(drawer).queryByRole("button", { name: "Modifier la commande" })).toBeNull();
  });

  it("modifie la commande, prix compris : seuls les champs changés partent, avec la version de la commande (CA-MAT-005.6)", async () => {
    mockSession("Achats");
    mockMaterialsReads({ detail: orderedDetail() });
    const bodies: Record<string, unknown>[] = [];
    server.use(
      http.put(apiUrl("/sites/:siteId/requests/:requestId/order"), async ({ request }) => {
        bodies.push((await request.json()) as Record<string, unknown>);
        return HttpResponse.json(orderedDetail({ order: makeOrder({ version: "51003" }) }));
      }),
    );
    const user = userEvent.setup();
    renderApp(`/materials/requests/${SITE_UV18_ID}/${REQUEST_DEM009_ID}`);

    await user.click(await screen.findByRole("button", { name: "Modifier la commande" }));
    const dialog = await screen.findByRole("dialog", { name: "Modifier la commande de DEM-009" });
    expect(within(dialog).getByText(/Total HT : 234.000,00.DZD/)).toBeTruthy();
    const price = within(dialog).getByRole("textbox", { name: /^Prix unitaire HT — DEM-009/ });
    expect((price as HTMLInputElement).value).toBe("780");
    await user.clear(price);
    await user.type(price, "800");
    // L'ancien montant ne vaut plus : le serveur le recalculera.
    expect(within(dialog).queryByText(/Total HT/)).toBeNull();
    expect(within(dialog).getByText("Le montant sera recalculé à l'enregistrement.")).toBeTruthy();
    await user.click(within(dialog).getByRole("button", { name: "Enregistrer" }));

    await waitFor(() => expect(bodies).toEqual([{ version: "51002", unitPrice: 800 }]));
    expect(await screen.findByText("Commande de DEM-009 modifiée.")).toBeTruthy();
  });

  it("annule la commande avec un motif de la liste du serveur ; la demande redevient « Validée » (CA-MAT-005.7)", async () => {
    mockSession("Achats");
    mockMaterialsReads({ detail: orderedDetail() });
    const bodies: unknown[] = [];
    server.use(
      http.post(apiUrl("/sites/:siteId/requests/:requestId/order/cancel"), async ({ request }) => {
        bodies.push(await request.json());
        return HttpResponse.json(makeRequestDetail({ status: "Validated" }));
      }),
    );
    const user = userEvent.setup();
    renderApp(`/materials/requests/${SITE_UV18_ID}/${REQUEST_DEM009_ID}`);

    await user.click(await screen.findByRole("button", { name: "Annuler la commande" }));
    const dialog = await screen.findByRole("dialog", { name: "Annuler la commande de DEM-009 ?" });
    await user.click(within(dialog).getByRole("button", { name: "Annuler la commande" }));
    expect(await within(dialog).findByText("Choisissez un motif.")).toBeTruthy();
    expect(bodies).toHaveLength(0);

    await user.click(within(dialog).getByRole("textbox", { name: /Motif/ }));
    await user.click(await screen.findByRole("option", { name: "Prix refusé" }));
    await user.click(within(dialog).getByRole("button", { name: "Annuler la commande" }));

    await waitFor(() => expect(bodies).toEqual([{ reasonCode: "PriceRefused", reasonNote: null }]));
    expect(await screen.findByText("Commande de DEM-009 annulée.")).toBeTruthy();
  });

  it("n'offre pas d'annuler la commande dès qu'une livraison est retenue (le serveur répondrait TRANSITION_INTERDITE)", async () => {
    mockSession("Achats");
    mockMaterialsReads({
      detail: orderedDetail({ status: "PartiallyDelivered", receivedQuantity: { value: 200, unit: "sac" }, remainingQuantity: { value: 100, unit: "sac" } }),
    });
    renderApp(`/materials/requests/${SITE_UV18_ID}/${REQUEST_DEM009_ID}`);

    const drawer = await screen.findByRole("dialog", { name: "Demande DEM-009" });
    expect(await within(drawer).findByRole("button", { name: "Modifier la commande" })).toBeTruthy();
    expect(within(drawer).queryByRole("button", { name: "Annuler la commande" })).toBeNull();
    // Les Achats peuvent solder le manque d'une demande livrée partiellement (CA-MAT-008.5).
    expect(within(drawer).getByRole("button", { name: "Solder" })).toBeTruthy();
  });

  it("solde le manque avec un motif obligatoire (CA-MAT-008.5)", async () => {
    mockSession("ConducteurTravaux");
    mockMaterialsReads({ detail: orderedDetail({ status: "PartiallyDelivered", receivedQuantity: { value: 200, unit: "sac" }, remainingQuantity: { value: 100, unit: "sac" } }) });
    const bodies: unknown[] = [];
    server.use(
      http.post(apiUrl("/sites/:siteId/requests/:requestId/settle"), async ({ request }) => {
        bodies.push(await request.json());
        return HttpResponse.json(makeRequestDetail({ status: "Delivered", isSettled: true }));
      }),
    );
    const user = userEvent.setup();
    renderApp(`/materials/requests/${SITE_UV18_ID}/${REQUEST_DEM009_ID}`);

    await user.click(await screen.findByRole("button", { name: "Solder" }));
    const dialog = await screen.findByRole("dialog", { name: "Solder DEM-009 ?" });
    await user.click(within(dialog).getByRole("textbox", { name: /Motif/ }));
    await user.click(await screen.findByRole("option", { name: "Quantité suffisante" }));
    await user.click(within(dialog).getByRole("button", { name: "Solder la demande" }));

    await waitFor(() => expect(bodies).toEqual([{ reasonCode: "QuantitySufficient", reasonNote: null }]));
    expect(await screen.findByText("Demande DEM-009 soldée.")).toBeTruthy();
  });
});

describe("Accès à « À commander » (CA-MAT-005.9, CA-MAT-009.1)", () => {
  it.each<[TestRole, boolean]>([
    ["Admin", true],
    ["Achats", true],
    ["ConducteurTravaux", false],
    ["ChefChantier", false],
    ["ChefEquipe", false],
    ["Direction", false],
  ])("%s : l'ancienne adresse ouvre l'onglet « À commander » ; commande possible = %s", async (role, allowed) => {
    mockSession(role);
    const { followUpCalls } = mockMaterialsReads({ requests: [validated()], sites: [makeSite()] });
    const { router } = renderApp("/materials/to-order");

    await screen.findByRole("table");
    expect(router.state.location.search).toBe("?view=toOrder");
    expect((screen.getByRole("radio", { name: /^À commander/ }) as HTMLInputElement).checked).toBe(true);
    expect(screen.queryByRole("button", { name: "Commander DEM-009" }) !== null).toBe(allowed);
    expect(screen.queryByRole("checkbox", { name: "Sélectionner DEM-009" }) !== null).toBe(allowed);
    // Les totaux à commander ne sont lus que pour qui commande.
    if (allowed) await waitFor(() => expect(followUpCalls).toEqual([SITE_UV18_ID]));
    else expect(followUpCalls).toEqual([]);
  });

  it("garde la livraison reçue sans commande visible dans la fiche (livraison avant commande, CA-MAT-010.7)", async () => {
    mockSession("Achats");
    mockMaterialsReads({
      detail: makeRequestDetail({ status: "Validated", hasDeliveryWithoutOrder: true, deliveries: [{ ...makeDelivery(), photoCount: 0 } as never] }),
    });
    renderApp(`/materials/requests/${SITE_UV18_ID}/${REQUEST_DEM009_ID}`);

    const drawer = await screen.findByRole("dialog", { name: "Demande DEM-009" });
    expect(await within(drawer).findByText("Livraison reçue sans commande enregistrée.")).toBeTruthy();
    // Livraison avant commande : « Commander » reste proposé aux Achats (la commande recalcule le statut).
    expect(within(drawer).getByRole("button", { name: "Commander" })).toBeTruthy();
  });
});

describe("Commander plusieurs demandes chez un même fournisseur : un seul bon de commande", () => {
  const second = (overrides = {}) =>
    makeRequest({ id: "00000000-0000-7000-8000-000000000d10", number: "DEM-010", status: "Validated", ...overrides });

  const purchaseOrder = (number: string, overrides = {}) => ({
    id: "00000000-0000-7000-8000-000000000e01",
    number,
    supplierId: SUPPLIER_SIGMA_ID,
    supplierName: "Cimenterie Sigma (fictive)",
    orderDate: "2026-11-27",
    lines: [],
    ...overrides,
  });

  type Sent = { siteId: string; body: { clientId: string; supplierId: string; lines: { requestId: string; expectedAmount?: number | null }[] } };

  const openGroup = async (user: ReturnType<typeof userEvent.setup>) => {
    await user.click(await screen.findByRole("checkbox", { name: /DEM-009/ }));
    await user.click(screen.getByRole("checkbox", { name: /DEM-010/ }));
    await user.click(screen.getByRole("button", { name: "Commander chez un fournisseur" }));
    return screen.findByRole("dialog", { name: "Commande groupée" });
  };

  const chooseSigma = async (user: ReturnType<typeof userEvent.setup>, dialog: HTMLElement) => {
    await user.click(within(dialog).getByRole("textbox", { name: /Fournisseur/ }));
    await user.click(await screen.findByRole("option", { name: /Sigma/ }));
  };

  it("envoie un seul bon avec les deux demandes et le prix changé d'une ligne, puis annonce son numéro", async () => {
    mockSession("Achats");
    mockMaterialsReads({ requests: [validated(), second()] });
    const sent: Sent[] = [];
    server.use(
      http.post(apiUrl("/sites/:siteId/purchase-orders"), async ({ request, params }) => {
        sent.push({ siteId: String(params["siteId"]), body: (await request.json()) as Sent["body"] });
        return HttpResponse.json(purchaseOrder("BC-003"), { status: 201 });
      }),
    );
    const user = userEvent.setup();
    renderApp("/materials/to-order");

    const dialog = await openGroup(user);
    expect(within(dialog).getByText(/Un seul bon de commande/)).toBeTruthy();
    await chooseSigma(user, dialog);
    const price = await within(dialog).findByRole("textbox", { name: /Prix unitaire HT — DEM-009/ });
    await user.clear(price);
    await user.type(price, "800");
    expect(await within(dialog).findByText(/Total HT : 474.000,00.DZD/, {}, { timeout: 3000 })).toBeTruthy();
    await user.click(await enabled(dialog, "Commander (2)"));

    expect(await screen.findByText("Bon de commande BC-003 enregistré : DEM-009, DEM-010.")).toBeTruthy();
    const done = await screen.findByRole("dialog", { name: "1 bon de commande créé." });
    await user.click(within(done).getAllByRole("button", { name: "Fermer" }).at(-1) as HTMLElement);
    await waitFor(() => expect(screen.queryByRole("dialog", { name: "1 bon de commande créé." })).toBeNull());
    expect(sent).toHaveLength(1);
    expect(sent[0]?.siteId).toBe(SITE_UV18_ID);
    expect(sent[0]?.body.supplierId).toBe(SUPPLIER_SIGMA_ID);
    expect(sent[0]?.body.lines).toEqual([
      { requestId: REQUEST_DEM009_ID, expectedAmount: 240000, unitPrice: 800 },
      { requestId: second().id, expectedAmount: 234000 },
    ]);
    // Les demandes commandées quittent la sélection.
    await waitFor(() => expect(screen.queryByRole("button", { name: "Commander chez un fournisseur" })).toBeNull());
  });

  it("bon refusé : rien n'est commandé, le motif est sur la ligne, on la retire et on recommence", async () => {
    mockSession("Achats");
    mockMaterialsReads({ requests: [validated(), second()] });
    const sent: Sent["body"][] = [];
    server.use(
      http.post(apiUrl("/sites/:siteId/purchase-orders"), async ({ request }) => {
        const body = (await request.json()) as Sent["body"];
        sent.push(body);
        return body.lines.length === 2
          ? problem(422, "COMMANDE_EXISTANTE", { errors: { [second().id]: ["COMMANDE_EXISTANTE"] } })
          : HttpResponse.json(purchaseOrder("BC-004"), { status: 201 });
      }),
    );
    const user = userEvent.setup();
    renderApp("/materials/to-order");

    const dialog = await openGroup(user);
    await chooseSigma(user, dialog);
    await user.click(await enabled(dialog, "Commander (2)"));

    expect(await within(dialog).findByText("Cette demande est déjà commandée.")).toBeTruthy();
    expect(within(dialog).getByText(/Un bon refusé n'est pas créé du tout/)).toBeTruthy();
    await user.click(within(dialog).getByRole("button", { name: "Retirer les demandes refusées" }));
    await user.click(await enabled(dialog, "Commander (1)"));

    expect(await screen.findByText("Bon de commande BC-004 enregistré : DEM-009.")).toBeTruthy();
    expect(sent[1]?.lines.map((line) => line.requestId)).toEqual([REQUEST_DEM009_ID]);
    // D'autres demandes : un autre bon, donc un autre identifiant.
    expect(sent[1]?.clientId).not.toBe(sent[0]?.clientId);
  });

  it("après une coupure, le renvoi des mêmes demandes garde le même identifiant (un seul bon)", async () => {
    mockSession("Achats");
    mockMaterialsReads({ requests: [validated(), second()] });
    const clientIds: string[] = [];
    server.use(
      http.post(apiUrl("/sites/:siteId/purchase-orders"), async ({ request }) => {
        clientIds.push(((await request.json()) as Sent["body"]).clientId);
        return clientIds.length === 1 ? HttpResponse.error() : HttpResponse.json(purchaseOrder("BC-005"), { status: 200 });
      }),
    );
    const user = userEvent.setup();
    renderApp("/materials/to-order");

    const dialog = await openGroup(user);
    await chooseSigma(user, dialog);
    await user.click(await enabled(dialog, "Commander (2)"));
    expect(await within(dialog).findByRole("alert")).toBeTruthy();
    await user.click(await enabled(dialog, "Commander (2)"));

    expect(await screen.findByText(/Bon de commande BC-005 enregistré/)).toBeTruthy();
    expect(clientIds[1]).toBe(clientIds[0]);
  });

  it("deux chantiers : un bon par chantier, annoncé avant l'envoi", async () => {
    mockSession("Achats");
    mockMaterialsReads({ requests: [validated(), second({ siteId: SITE_OL40_ID, siteCode: "CH-LOG-OL40" })] });
    const sites: string[] = [];
    server.use(
      http.post(apiUrl("/sites/:siteId/purchase-orders"), ({ params }) => {
        sites.push(String(params["siteId"]));
        return HttpResponse.json(purchaseOrder("BC-001"), { status: 201 });
      }),
    );
    const user = userEvent.setup();
    renderApp("/materials/to-order");

    const dialog = await openGroup(user);
    expect(within(dialog).getByText("Un bon de commande par chantier : 2 bons seront créés.")).toBeTruthy();
    await chooseSigma(user, dialog);
    await user.click(await enabled(dialog, "Commander (2)"));

    await waitFor(() => expect(sites).toEqual([SITE_UV18_ID, SITE_OL40_ID]));
  });

  it("propose le dernier fournisseur utilisé pour ces produits", async () => {
    mockSession("Achats");
    const productId = validated().product.productId as string;
    mockMaterialsReads({ requests: [validated(), second()], lastSuppliers: [{ productId, supplierId: SUPPLIER_SIGMA_ID }] });
    const sent: Sent["body"][] = [];
    server.use(
      http.post(apiUrl("/sites/:siteId/purchase-orders"), async ({ request }) => {
        sent.push((await request.json()) as Sent["body"]);
        return HttpResponse.json(purchaseOrder("BC-006"), { status: 201 });
      }),
    );
    const user = userEvent.setup();
    renderApp("/materials/to-order");

    const dialog = await openGroup(user);
    expect(await within(dialog).findByText("Dernier fournisseur utilisé pour ces produits.")).toBeTruthy();
    // Re-choisir le fournisseur déjà proposé le garde (il ne se désélectionne pas).
    await chooseSigma(user, dialog);
    await user.click(await enabled(dialog, "Commander (2)"));

    await waitFor(() => expect(sent[0]?.supplierId).toBe(SUPPLIER_SIGMA_ID));
  });
});

describe("Numéro de bon de commande (BC)", () => {
  it("est visible du chef de chantier dans la liste et la fiche, sans prix", async () => {
    mockSession("ChefChantier");
    const order = makeOrder({ number: "BC-003", commercial: undefined });
    mockMaterialsReads({ requests: [makeRequest({ status: "Ordered", order })], detail: orderedDetail({ order }) });
    renderApp(`/materials/requests/${SITE_UV18_ID}/${REQUEST_DEM009_ID}?view=expected`);

    const drawer = await screen.findByRole("dialog", { name: "Demande DEM-009" });
    const summary = await within(drawer).findByRole("group", { name: "Commande" });
    expect(within(summary).getByText("Bon de commande")).toBeTruthy();
    expect(within(summary).getByText("BC-003")).toBeTruthy();
    expect(drawer.textContent).not.toMatch(/DZD|Référence externe/);
    await waitFor(() => expect(screen.getAllByText("BC-003").length).toBeGreaterThan(1));
  });

  it("est annoncé à la commande d'une seule demande", async () => {
    mockSession("Achats");
    mockMaterialsReads({ requests: [validated()] });
    capturePurchaseOrders(() => HttpResponse.json(created("BC-007"), { status: 201 }));
    const user = userEvent.setup();
    renderApp("/materials/to-order");

    await user.click(await screen.findByRole("button", { name: "Commander DEM-009" }));
    const dialog = await screen.findByRole("dialog", { name: "Commander DEM-009" });
    await waitFor(() => expect((within(dialog).getAllByRole("textbox", { name: /^Fournisseur/ })[0] as HTMLInputElement).value).not.toBe(""));
    await user.click(await enabled(dialog, "Commander"));

    expect(await screen.findByText("Bon de commande BC-007 enregistré : DEM-009.")).toBeTruthy();
  });
});

import { screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { http, HttpResponse } from "msw";

import type { PurchaseOrderDetailResponse, RequestTemplateResponse } from "@chantier-frontend/api-core";
import {
  PRODUCT_CEMENT_ID,
  PRODUCT_SAND_ID,
  REQUEST_DEM009_ID,
  SITE_UV18_ID,
  SUPPLIER_SIGMA_ID,
  apiUrl,
  makeDeliveryDetail,
  makeOrder,
  makeRequest,
  makeRequestDetail,
  makeSite,
  makeSupplier,
  server,
  setupMockServer,
} from "@chantier-frontend/testing";

import { mockMaterialsReads } from "../../testing/materialsMocks";
import { mockSession, renderApp } from "../../testing/renderApp";
import { whatsappNumber } from "./types/purchaseOrder";

setupMockServer();

afterEach(() => {
  document.documentElement.removeAttribute("lang");
  document.documentElement.removeAttribute("dir");
  vi.restoreAllMocks();
});

const ORDER_ID = "00000000-0000-7000-8000-000000000e01";
const SECOND_ID = "00000000-0000-7000-8000-000000000d10";
const OTHER_SUPPLIER_ID = "00000000-0000-7000-8000-0000000000f2";

const orderedLine = (overrides = {}) =>
  makeRequest({
    status: "Ordered",
    remainingQuantity: { value: 300, unit: "sac" },
    order: makeOrder({ number: "BC-003", purchaseOrderId: ORDER_ID }),
    ...overrides,
  });

const purchaseOrder = (overrides: Partial<PurchaseOrderDetailResponse> = {}): PurchaseOrderDetailResponse => ({
  id: ORDER_ID,
  number: "BC-003",
  orderDate: "2026-11-27",
  supplierId: SUPPLIER_SIGMA_ID,
  supplierName: "Cimenterie Sigma (fictive)",
  supplierPhone: "0550 00 00 21",
  siteId: SITE_UV18_ID,
  siteCode: "CH-ECO-UV18",
  siteName: "École UV18",
  lines: [orderedLine()],
  commercial: { total: 234000, unpricedLineCount: 0 },
  ...overrides,
});

const orderPage = `/materials/purchase-orders/${SITE_UV18_ID}/${ORDER_ID}`;

const mockOrder = (order: PurchaseOrderDetailResponse) =>
  server.use(http.get(apiUrl("/sites/:siteId/purchase-orders/:purchaseOrderId"), () => HttpResponse.json(order)));

describe("Page d'un bon de commande (ADR 0021)", () => {
  it("montre le bon, ses lignes avec unité et le total du serveur, et propose de l'imprimer ou de l'envoyer", async () => {
    mockSession("Achats");
    mockMaterialsReads();
    mockOrder(purchaseOrder());
    const print = vi.spyOn(window, "print").mockImplementation(() => undefined);
    const user = userEvent.setup();
    renderApp(orderPage);

    expect(await screen.findByRole("heading", { name: "Bon de commande BC-003" })).toBeTruthy();
    const table = screen.getByRole("table");
    expect(within(table).getByText("DEM-009")).toBeTruthy();
    expect(table.textContent).toMatch(/300\s*sacs/);
    expect(screen.getByRole("heading", { name: /Total HT : 234\s000,00\sDZD/ })).toBeTruthy();
    const whatsapp = screen.getByRole("link", { name: "Envoyer par WhatsApp" });
    expect(whatsapp.getAttribute("href")).toContain("https://wa.me/213550000021?text=");
    expect(decodeURIComponent(whatsapp.getAttribute("href") ?? "")).not.toContain("DZD");

    // Document remis au fournisseur : en arabe, sans les prix.
    await user.click(within(screen.getByRole("radiogroup", { name: "Langue du document" })).getByRole("radio", { name: "العربية" }));
    await user.click(screen.getByRole("checkbox", { name: "Avec les prix" }));
    await user.click(screen.getByRole("button", { name: "Imprimer" }));

    await waitFor(() => expect(print).toHaveBeenCalled());
    const sheet = document.querySelector(".print-sheet") as HTMLElement;
    expect(sheet.getAttribute("dir")).toBe("rtl");
    expect(sheet.textContent).toContain("سند الطلبية BC-003");
    expect(sheet.textContent).not.toContain("DZD");
  });

  it("« Tout livré » préremplit le reste de chaque ligne et enregistre une livraison par demande", async () => {
    mockSession("Achats");
    mockMaterialsReads({ sites: [makeSite()], detail: makeRequestDetail(orderedLine()) });
    mockOrder(
      purchaseOrder({
        lines: [
          orderedLine({ remainingQuantity: { value: 120, unit: "sac" }, status: "PartiallyDelivered" }),
          orderedLine({ id: SECOND_ID, number: "DEM-010", status: "Delivered", remainingQuantity: { value: 0, unit: "sac" } }),
        ],
      }),
    );
    const bodies: { requestId?: string; supplierId?: string; quantity: unknown }[] = [];
    server.use(
      http.post(apiUrl("/sites/:siteId/deliveries"), async ({ request }) => {
        bodies.push((await request.json()) as (typeof bodies)[number]);
        return HttpResponse.json(makeDeliveryDetail(), { status: 201 });
      }),
    );
    const user = userEvent.setup();
    renderApp(orderPage);

    await user.click(await screen.findByRole("button", { name: "Tout livré" }));
    const dialog = await screen.findByRole("dialog", { name: "Tout livré : bon BC-003" });
    expect((within(dialog).getByRole("textbox", { name: /^Quantité/ }) as HTMLInputElement).value).toBe("120");
    await user.click(within(dialog).getByRole("button", { name: "Enregistrer (1)" }));

    await waitFor(() => expect(bodies).toHaveLength(1));
    expect(bodies[0]).toMatchObject({ requestId: REQUEST_DEM009_ID, supplierId: SUPPLIER_SIGMA_ID, quantity: { value: 120, unit: "sac" } });
  });

  it("après « Tout livré », demande si la demande livrée est à réceptionner ; « Plus tard » ne réceptionne rien", async () => {
    mockSession("ChefChantier");
    mockMaterialsReads({ sites: [makeSite()], detail: makeRequestDetail({ status: "Delivered" }) });
    mockOrder(purchaseOrder({ lines: [orderedLine({ remainingQuantity: { value: 120, unit: "sac" }, status: "PartiallyDelivered" })] }));
    const received: unknown[] = [];
    server.use(
      http.post(apiUrl("/sites/:siteId/deliveries"), () => HttpResponse.json(makeDeliveryDetail(), { status: 201 })),
      http.post(apiUrl("/sites/:siteId/requests/:requestId/receive"), () => {
        received.push(true);
        return HttpResponse.json(makeRequestDetail({ status: "Received" }));
      }),
    );
    const user = userEvent.setup();
    renderApp(orderPage);

    await user.click(await screen.findByRole("button", { name: "Tout livré" }));
    const dialog = await screen.findByRole("dialog", { name: "Tout livré : bon BC-003" });
    await user.click(within(dialog).getByRole("button", { name: "Enregistrer (1)" }));

    const prompt = await screen.findByRole("dialog", { name: "DEM-009 est livrée. Réceptionner maintenant ?" });
    await user.click(within(prompt).getByRole("button", { name: "Plus tard" }));
    await waitFor(() => expect(screen.queryByRole("dialog", { name: "DEM-009 est livrée. Réceptionner maintenant ?" })).toBeNull());
    expect(received).toHaveLength(0);
  });

  it("sans droit de livrer ni prix, la page se lit seulement", async () => {
    mockSession("ChefEquipe");
    mockMaterialsReads();
    mockOrder(purchaseOrder({ commercial: undefined, supplierPhone: undefined }));
    renderApp(orderPage);

    expect(await screen.findByRole("heading", { name: "Bon de commande BC-003" })).toBeTruthy();
    expect(screen.queryByRole("button", { name: "Tout livré" })).toBeNull();
    expect(screen.queryByRole("link", { name: "Envoyer par WhatsApp" })).toBeNull();
    expect(screen.queryByRole("checkbox", { name: "Avec les prix" })).toBeNull();
    expect(document.body.textContent).not.toContain("DZD");
  });

  it("met un numéro local au format international", () => {
    expect(whatsappNumber("0550 00 00 21")).toBe("213550000021");
    expect(whatsappNumber("+213 550 00 00 21")).toBe("213550000021");
    expect(whatsappNumber("00213550000021")).toBe("213550000021");
    expect(whatsappNumber("poste 12")).toBeNull();
    expect(whatsappNumber(null)).toBeNull();
  });
});

describe("Répartir par fournisseur habituel (ADR 0021)", () => {
  it("crée un bon par fournisseur, en demandant celui des produits sans habitude", async () => {
    mockSession("Achats");
    const cement = makeRequest({ status: "Validated" });
    const sand = makeRequest({
      id: SECOND_ID,
      number: "DEM-010",
      status: "Validated",
      product: { productId: PRODUCT_SAND_ID, name: "Sable 0/4", nameAr: null, freeName: null },
      quantity: { value: 12, unit: "m3" },
    });
    mockMaterialsReads({
      requests: [cement, sand],
      suppliers: [makeSupplier(), makeSupplier({ id: OTHER_SUPPLIER_ID, name: "Carrière Atlas (fictive)" })],
      lastSuppliers: [{ productId: PRODUCT_CEMENT_ID, supplierId: SUPPLIER_SIGMA_ID }],
    });
    const sent: { supplierId: string; lines: { requestId: string }[] }[] = [];
    server.use(
      http.post(apiUrl("/sites/:siteId/purchase-orders"), async ({ request }) => {
        sent.push((await request.json()) as (typeof sent)[number]);
        return HttpResponse.json(purchaseOrder({ number: `BC-00${sent.length}` }), { status: 201 });
      }),
    );
    const user = userEvent.setup();
    renderApp("/materials/to-order");

    await user.click(await screen.findByRole("checkbox", { name: /DEM-009/ }));
    await user.click(screen.getByRole("checkbox", { name: /DEM-010/ }));
    await user.click(screen.getByRole("button", { name: "Répartir par fournisseur habituel" }));
    const dialog = await screen.findByRole("dialog", { name: "Commander par fournisseur habituel" });
    expect(await within(dialog).findByText("2 bons de commande seront créés : un par fournisseur et par chantier.")).toBeTruthy();
    expect(within(dialog).getByText("À choisir")).toBeTruthy();

    await waitFor(() => expect((within(dialog).getByRole("button", { name: "Créer 2 bons" }) as HTMLButtonElement).disabled).toBe(false));
    await user.click(within(dialog).getByRole("button", { name: "Créer 2 bons" }));
    expect(await within(dialog).findByText("Choisissez un fournisseur.")).toBeTruthy();
    expect(sent).toHaveLength(0);

    await user.click(within(dialog).getByRole("textbox", { name: /^Fournisseur des produits sans habitude/ }));
    await user.click(await screen.findByRole("option", { name: /Atlas/ }));
    await user.click(within(dialog).getByRole("button", { name: "Créer 2 bons" }));

    await waitFor(() => expect(sent).toHaveLength(2));
    expect(sent.map((body) => [body.supplierId, body.lines.map((line) => line.requestId)])).toEqual([
      [SUPPLIER_SIGMA_ID, [REQUEST_DEM009_ID]],
      [OTHER_SUPPLIER_ID, [SECOND_ID]],
    ]);
  });
});

describe("Modèles et copie d'une demande (ADR 0021)", () => {
  const TEMPLATE: RequestTemplateResponse = {
    id: "00000000-0000-7000-8000-0000000007a1",
    name: "Coulage de dalle",
    lines: [
      { product: { productId: PRODUCT_CEMENT_ID, name: "Ciment CPJ 42,5", nameAr: null, freeName: null }, quantity: { value: 120, unit: "sac" }, productActive: true },
      { product: { productId: null, name: null, nameAr: null, freeName: "Cales béton" }, quantity: { value: 200, unit: "u" }, productActive: true },
      { product: { productId: PRODUCT_SAND_ID, name: "Ancien sable", nameAr: null, freeName: null }, quantity: { value: 3, unit: "m3" }, productActive: false },
    ],
  };

  const captureGroups = () => {
    const bodies: { lines: unknown[] }[] = [];
    server.use(
      http.post(apiUrl("/sites/:siteId/request-groups"), async ({ request }) => {
        bodies.push((await request.json()) as { lines: unknown[] });
        return HttpResponse.json({ id: "00000000-0000-7000-8000-0000000000f9", number: "DEM-020", note: null, lines: [makeRequest()] }, { status: 201 });
      }),
    );
    return bodies;
  };

  it("ajoute les produits d'un modèle à la demande, sauf ceux qui sont désactivés", async () => {
    mockSession("ChefChantier");
    mockMaterialsReads({ sites: [makeSite()], requests: [] });
    server.use(http.get(apiUrl("/request-templates"), () => HttpResponse.json([TEMPLATE])));
    const bodies = captureGroups();
    const user = userEvent.setup();
    renderApp("/materials/requests");
    await user.click(await screen.findByRole("button", { name: "Nouvelle demande" }));
    const dialog = await screen.findByRole("dialog", { name: "Nouvelle demande" });

    await user.click(await within(dialog).findByRole("textbox", { name: "Partir d'un modèle" }));
    await user.click(await screen.findByRole("option", { name: "Coulage de dalle" }));
    expect(await screen.findByText("1 produit désactivé n'a pas été ajouté.")).toBeTruthy();
    await user.click(within(dialog).getByRole("button", { name: "Créer la demande (2 produits)" }));

    await waitFor(() => expect(bodies).toHaveLength(1));
    expect(bodies[0]?.lines).toMatchObject([
      { productId: PRODUCT_CEMENT_ID, quantity: { value: 120, unit: "sac" } },
      { productId: null, freeProductName: "Cales béton", quantity: { value: 200, unit: "u" } },
    ]);
  });

  it("enregistre la saisie comme modèle sans envoyer la demande", async () => {
    mockSession("ChefChantier");
    mockMaterialsReads({ sites: [makeSite()], requests: [] });
    const saved: unknown[] = [];
    const bodies = captureGroups();
    server.use(
      http.post(apiUrl("/request-templates"), async ({ request }) => {
        saved.push(await request.json());
        return HttpResponse.json(TEMPLATE, { status: 201 });
      }),
    );
    const user = userEvent.setup();
    renderApp("/materials/requests");
    await user.click(await screen.findByRole("button", { name: "Nouvelle demande" }));
    const dialog = await screen.findByRole("dialog", { name: "Nouvelle demande" });
    await user.click(within(dialog).getByRole("radio", { name: "Autre produit (hors catalogue)" }));
    await user.type(within(dialog).getByRole("textbox", { name: /^Nom du produit/ }), "Cales béton");
    await user.type(within(dialog).getByRole("textbox", { name: /^Quantité/ }), "200");
    await user.click(within(dialog).getByRole("textbox", { name: /^Unité/ }));
    await user.click(await screen.findByRole("option", { name: "Pièce" }));

    await user.click(await within(dialog).findByRole("button", { name: "Enregistrer comme modèle" }));
    const naming = await screen.findByRole("dialog", { name: "Nouveau modèle de demande" });
    await user.type(within(naming).getByRole("textbox", { name: /^Nom du modèle/ }), "Coulage de dalle{Enter}");

    await waitFor(() =>
      expect(saved).toEqual([{ name: "Coulage de dalle", lines: [{ productId: null, freeProductName: "Cales béton", quantity: { value: 200, unit: "u" } }] }]),
    );
    expect(await screen.findByText("Modèle « Coulage de dalle » enregistré.")).toBeTruthy();
    expect(bodies).toHaveLength(0);
  });

  it("duplique une demande depuis sa fiche : même produit et quantité, nouvelle date de besoin", async () => {
    mockSession("ChefChantier");
    mockMaterialsReads({ sites: [makeSite()], detail: makeRequestDetail({ status: "Received" }) });
    const bodies: { neededBy: string; productId: string }[] = [];
    server.use(
      http.post(apiUrl("/sites/:siteId/requests"), async ({ request }) => {
        bodies.push((await request.json()) as (typeof bodies)[number]);
        return HttpResponse.json(makeRequestDetail({ number: "DEM-021" }), { status: 201 });
      }),
    );
    const user = userEvent.setup();
    renderApp(`/materials/requests/${SITE_UV18_ID}/${REQUEST_DEM009_ID}`);

    await user.click(await screen.findByRole("button", { name: "Dupliquer" }));
    const dialog = await screen.findByRole("dialog", { name: "Copie de DEM-009" });
    await waitFor(() => expect((within(dialog).getByRole("textbox", { name: /^Quantité/ }) as HTMLInputElement).value).toBe("300"));
    await user.click(within(dialog).getByRole("button", { name: "Créer" }));

    await waitFor(() => expect(bodies).toHaveLength(1));
    expect(bodies[0]).toMatchObject({ productId: PRODUCT_CEMENT_ID, quantity: { value: 300, unit: "sac" }, priority: "Blocking" });
    expect(bodies[0]?.neededBy).not.toBe("2026-11-28");
  });
});

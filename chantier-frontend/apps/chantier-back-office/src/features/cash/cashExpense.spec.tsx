import { createHash } from "node:crypto";

import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { http, HttpResponse } from "msw";

import { todayDateOnly } from "@chantier-frontend/i18n";
import {
  BOX_K1_ID,
  CASH_PHOTO_ID,
  CATEGORY_ADVANCE_ID,
  CATEGORY_MATERIALS_ID,
  CHEF2_ID,
  DIRECTION_ID,
  EXPENSE_DEC002_ID,
  SITE_UV18_ID,
  apiUrl,
  makeCashBox,
  makeCashBoxDetail,
  makeCashCategories,
  makeCashExpense,
  makeCashExpenseDetail,
  makeCashLedgerLine,
  makeCashSettings,
  problem,
  server,
  setupMockServer,
} from "@chantier-frontend/testing";

import { JPEG_BYTES, mockCashReads } from "../../testing/cashMocks";
import { mockSession, renderApp } from "../../testing/renderApp";

setupMockServer();

const minePath = "/cash/mine";
const expensePath = `/cash/mine/${BOX_K1_ID}/expenses/${EXPENSE_DEC002_ID}`;

beforeEach(() => {
  mockSession("ChefChantier", { id: CHEF2_ID });
  // jsdom n'a ni URL d'objet ni canvas : doublures simples (la réduction réelle se fait dans le navigateur).
  URL.createObjectURL = vi.fn(() => "blob:test/cash-photo-1");
  URL.revokeObjectURL = vi.fn();
});

afterEach(() => {
  document.documentElement.removeAttribute("lang");
  document.documentElement.removeAttribute("dir");
  vi.restoreAllMocks();
});

const stubCanvas = () => {
  globalThis.createImageBitmap = vi.fn(async () => ({ width: 800, height: 600, close: vi.fn() })) as unknown as typeof createImageBitmap;
  vi.spyOn(HTMLCanvasElement.prototype, "getContext").mockReturnValue({ drawImage: vi.fn() } as unknown as CanvasRenderingContext2D);
  vi.spyOn(HTMLCanvasElement.prototype, "toBlob").mockImplementation((callback) => callback(new Blob([JPEG_BYTES], { type: "image/jpeg" })));
};

const chooseFile = async (scope: HTMLElement) => {
  const input = (await waitFor(() => {
    const found = scope.querySelector('input[type="file"]');
    if (!found) throw new Error("champ fichier absent");
    return found;
  })) as HTMLInputElement;
  fireEvent.change(input, { target: { files: [new File([JPEG_BYTES], "recu.jpg", { type: "image/jpeg", lastModified: 1_700_000_000_000 })] } });
};

const dialogOf = (name: string) => screen.findByRole("dialog", { name });
const amountField = (dialog: HTMLElement) => within(dialog).getByRole("textbox", { name: /^Montant \(en dinars\)/ });
/** Fenêtre de saisie ou de correction : le formulaire n'apparaît qu'une fois les catégories et les réglages lus. */
const expenseDialog = async (name: string) => {
  const dialog = await dialogOf(name);
  await within(dialog).findByRole("textbox", { name: /^Montant \(en dinars\)/ });
  return dialog;
};

const openCreation = async (user: ReturnType<typeof userEvent.setup>, label = "+ Dépense", title = "Nouvelle dépense") => {
  await user.click(await screen.findByRole("button", { name: label }));
  return expenseDialog(title);
};

const created = (overrides = {}) => ({ expense: makeCashExpenseDetail({ number: "DEC-007", ...overrides }), cashBoxes: [makeCashBox()] });

describe("Saisir une dépense (US-CAI-003, 004)", () => {
  it("enregistre : montant, catégorie, photo du reçu ; dépense, métadonnées puis fichier, un seul clientId (CA-CAI-003.1, 004.2)", async () => {
    mockCashReads();
    stubCanvas();
    const expenses: Record<string, unknown>[] = [];
    const metadata: Record<string, unknown>[] = [];
    let uploads = 0;
    server.use(
      http.post(apiUrl("/cash-boxes/:boxId/expenses"), async ({ request }) => {
        expenses.push((await request.json()) as Record<string, unknown>);
        return HttpResponse.json(created(), { status: 201 });
      }),
      http.post(apiUrl("/cash-boxes/:boxId/expenses/:expenseId/photos"), async ({ request }) => {
        metadata.push((await request.json()) as Record<string, unknown>);
        return HttpResponse.json({ id: CASH_PHOTO_ID, contentStatus: "Pending", expenseId: EXPENSE_DEC002_ID, cashBoxId: BOX_K1_ID }, { status: 201 });
      }),
      http.put(apiUrl("/cash-photos/:photoId/content"), () => {
        uploads += 1;
        return HttpResponse.json({ id: CASH_PHOTO_ID, contentStatus: "Uploaded", expenseId: EXPENSE_DEC002_ID, cashBoxId: BOX_K1_ID });
      }),
    );
    const user = userEvent.setup();
    renderApp(minePath);

    const dialog = await openCreation(user);
    // L'en-tête dit sur quelle caisse on dépense : chantier en grand, code et solde.
    expect(within(dialog).getByText("CH-ECO-UV18 · École UV18")).toBeTruthy();
    await user.type(amountField(dialog), "45000");
    expect(within(dialog).getByText(/45\s000,00\sDZD/, { selector: "p bdi" })).toBeTruthy();
    await user.click(await within(dialog).findByRole("radio", { name: "Matériaux" }));
    await chooseFile(dialog);
    await user.click(within(dialog).getByRole("button", { name: "Enregistrer la dépense" }));

    expect(await screen.findByText("DEC-007 enregistrée.")).toBeTruthy();
    expect(await screen.findByText("Photo ajoutée à la dépense DEC-007.")).toBeTruthy();
    expect(expenses[0]).toMatchObject({ amount: 45000, date: todayDateOnly(), categoryId: CATEGORY_MATERIALS_ID, withPhoto: true, noProofReasonCode: null, tierId: null });
    expect(typeof expenses[0]?.["clientId"]).toBe("string");
    // Le chantier, le numéro et le statut ne se saisissent jamais : ils viennent de la caisse et du serveur.
    for (const forbidden of ["siteId", "number", "status", "cashBoxId"]) expect(Object.keys(expenses[0] ?? {})).not.toContain(forbidden);
    expect(metadata[0]).toMatchObject({ contentType: "image/jpeg", sizeBytes: 4, sha256: createHash("sha256").update(JPEG_BYTES).digest("hex") });
    expect(uploads).toBe(1);
  });

  it("accepte « 12500,50 » comme « 12500.50 » et affiche le montant formaté en grand (CA-CAI-003.3)", async () => {
    mockCashReads();
    const user = userEvent.setup();
    renderApp(minePath);

    const dialog = await openCreation(user);
    await user.type(amountField(dialog), "12500.50");
    expect(within(dialog).getByText(/12\s500,50\sDZD/, { selector: "p bdi" })).toBeTruthy();
    await user.clear(amountField(dialog));
    await user.type(amountField(dialog), "12500,50");
    expect(within(dialog).getByText(/12\s500,50\sDZD/, { selector: "p bdi" })).toBeTruthy();
    expect(within(dialog).getByText(/En dinars, pas en centimes/)).toBeTruthy();
  });

  it("sans reçu : un motif de la liste suffit, « Autre » et « Divers » exigent une remarque (CA-CAI-003.5, 004.1)", async () => {
    mockCashReads();
    const bodies: Record<string, unknown>[] = [];
    server.use(
      http.post(apiUrl("/cash-boxes/:boxId/expenses"), async ({ request }) => {
        bodies.push((await request.json()) as Record<string, unknown>);
        return HttpResponse.json(created(), { status: 201 });
      }),
    );
    const user = userEvent.setup();
    renderApp(minePath);

    const dialog = await openCreation(user);
    await user.type(amountField(dialog), "8000");
    await user.click(await within(dialog).findByRole("radio", { name: "Divers" }));
    await user.click(within(dialog).getByText("Sans reçu"));
    await user.click(within(dialog).getByRole("button", { name: "Enregistrer la dépense" }));
    // Ni motif, ni remarque : rien n'est envoyé.
    expect(await within(dialog).findByText("Choisissez un motif.")).toBeTruthy();
    expect(within(dialog).getAllByText("Précisez-le dans la remarque.").length).toBeGreaterThan(0);
    expect(bodies).toHaveLength(0);

    await user.click(within(dialog).getAllByRole("textbox", { name: /^Pourquoi sans reçu/ })[0] as HTMLElement);
    await user.click(await screen.findByRole("option", { name: "Payé en main propre" }));
    await user.type(within(dialog).getByRole("textbox", { name: /^Remarque/ }), "Fil d'attache");
    await user.click(within(dialog).getByRole("button", { name: "Enregistrer la dépense" }));

    await waitFor(() => expect(bodies).toHaveLength(1));
    expect(bodies[0]).toMatchObject({ amount: 8000, withPhoto: false, noProofReasonCode: "PaidInHand", note: "Fil d'attache" });
  });

  it("refuse montant vide, nul ou à trois décimales, catégorie et photo manquantes, avant tout appel (CA-CAI-003.5, 004.1)", async () => {
    mockCashReads();
    let posts = 0;
    server.use(
      http.post(apiUrl("/cash-boxes/:boxId/expenses"), () => {
        posts += 1;
        return problem(500, "ERREUR_INTERNE");
      }),
    );
    const user = userEvent.setup();
    renderApp(minePath);

    const dialog = await openCreation(user);
    await user.click(within(dialog).getByRole("button", { name: "Enregistrer la dépense" }));
    expect(await within(dialog).findByText("Saisissez le montant.")).toBeTruthy();
    expect(within(dialog).getByText("Choisissez une catégorie.")).toBeTruthy();
    expect(within(dialog).getByText(/Choisissez la photo du reçu/)).toBeTruthy();

    await user.type(amountField(dialog), "0");
    await user.click(within(dialog).getByRole("button", { name: "Enregistrer la dépense" }));
    expect(await within(dialog).findByText(/Montant invalide/)).toBeTruthy();
    await user.clear(amountField(dialog));
    await user.type(amountField(dialog), "100,005");
    await user.click(within(dialog).getByRole("button", { name: "Enregistrer la dépense" }));
    expect(await within(dialog).findByText(/Montant invalide/)).toBeTruthy();
    expect(posts).toBe(0);
  });

  it("prévient sans bloquer quand le montant dépasse le disponible, et signale le dépassement accepté (CA-CAI-003.3, 003.4)", async () => {
    mockCashReads({ mine: [makeCashBox({ balance: 5000, available: 5000 })] });
    server.use(
      http.post(apiUrl("/cash-boxes/:boxId/expenses"), () => HttpResponse.json(created({ marks: ["Overdraft"] }), { status: 201 })),
    );
    const user = userEvent.setup();
    renderApp(minePath);

    const dialog = await openCreation(user);
    await user.type(amountField(dialog), "6000");
    expect(await within(dialog).findByText(/Vérifiez le montant : en dinars \?/)).toBeTruthy();
    await user.click(await within(dialog).findByRole("radio", { name: "Matériaux" }));
    await user.click(within(dialog).getByText("Sans reçu"));
    await user.click(within(dialog).getAllByRole("textbox", { name: /^Pourquoi sans reçu/ })[0] as HTMLElement);
    await user.click(await screen.findByRole("option", { name: "Reçu perdu" }));
    await user.click(within(dialog).getByRole("button", { name: "Enregistrer la dépense" }));

    expect(await screen.findByText(/DEC-007 : le solde de la caisse est négatif, la dépense est marquée « Dépassement »\./)).toBeTruthy();
  });

  it("un double appui renvoie le même clientId : une seule dépense, un seul numéro (CA-CAI-003.8)", async () => {
    mockCashReads();
    const clientIds: string[] = [];
    server.use(
      http.post(apiUrl("/cash-boxes/:boxId/expenses"), async ({ request }) => {
        clientIds.push(((await request.json()) as { clientId: string }).clientId);
        return clientIds.length === 1 ? problem(503, "ERREUR_TEMPORAIRE") : HttpResponse.json(created(), { status: 201 });
      }),
    );
    const user = userEvent.setup();
    renderApp(minePath);

    const dialog = await openCreation(user);
    await user.type(amountField(dialog), "3000");
    await user.click(await within(dialog).findByRole("radio", { name: "Matériaux" }));
    await user.click(within(dialog).getByText("Sans reçu"));
    await user.click(within(dialog).getAllByRole("textbox", { name: /^Pourquoi sans reçu/ })[0] as HTMLElement);
    await user.click(await screen.findByRole("option", { name: "Reçu perdu" }));
    await user.click(within(dialog).getByRole("button", { name: "Enregistrer la dépense" }));
    expect(await within(dialog).findByText("La dépense n'a pas pu être enregistrée")).toBeTruthy();
    await user.click(within(dialog).getByRole("button", { name: "Enregistrer la dépense" }));

    expect(await screen.findByText("DEC-007 enregistrée.")).toBeTruthy();
    expect(clientIds).toHaveLength(2);
    expect(clientIds[0]).toBe(clientIds[1]);
  });

  it("garde la dépense quand le fichier ne part pas : « Réessayer l'envoi » reprend la même photo, sans en créer une autre (RQ-06, CA-CAI-004.6)", async () => {
    mockCashReads();
    stubCanvas();
    let expensePosts = 0;
    const photoClientIds: string[] = [];
    let puts = 0;
    server.use(
      http.post(apiUrl("/cash-boxes/:boxId/expenses"), () => {
        expensePosts += 1;
        return HttpResponse.json(created(), { status: 201 });
      }),
      http.post(apiUrl("/cash-boxes/:boxId/expenses/:expenseId/photos"), async ({ request }) => {
        photoClientIds.push(((await request.json()) as { clientId: string }).clientId);
        return HttpResponse.json({ id: CASH_PHOTO_ID, contentStatus: "Pending", expenseId: EXPENSE_DEC002_ID, cashBoxId: BOX_K1_ID }, { status: 201 });
      }),
      http.put(apiUrl("/cash-photos/:photoId/content"), () => {
        puts += 1;
        return puts === 1 ? problem(503, "ERREUR_TEMPORAIRE") : HttpResponse.json({ id: CASH_PHOTO_ID, contentStatus: "Uploaded", expenseId: EXPENSE_DEC002_ID, cashBoxId: BOX_K1_ID });
      }),
    );
    const user = userEvent.setup();
    renderApp(minePath);

    const dialog = await openCreation(user);
    await user.type(amountField(dialog), "45000");
    await user.click(await within(dialog).findByRole("radio", { name: "Matériaux" }));
    await chooseFile(dialog);
    await user.click(within(dialog).getByRole("button", { name: "Enregistrer la dépense" }));

    expect(await within(dialog).findByText(/DEC-007 est enregistrée, mais sa photo n'est pas partie/)).toBeTruthy();
    expect(within(dialog).getByText(/Le serveur est momentanément occupé/)).toBeTruthy();
    await user.click(within(dialog).getByRole("button", { name: "Réessayer l'envoi" }));

    expect(await screen.findByText("Photo ajoutée à la dépense DEC-007.")).toBeTruthy();
    expect(puts).toBe(2);
    expect(photoClientIds).toHaveLength(1);
    expect(expensePosts).toBe(1);
  });

  it("avertit « Déjà saisie ? » sans jamais bloquer, avec le chantier et « C'est une autre dépense » (CA-CAI-003.9)", async () => {
    const calls = mockCashReads({ duplicates: [{ expenseId: EXPENSE_DEC002_ID, cashBoxId: BOX_K1_ID, siteCode: "CH-ECO-UV18", number: "DEC-002", amount: 12500.5, date: "2026-11-26" }] });
    const user = userEvent.setup();
    renderApp(minePath);

    const dialog = await openCreation(user);
    await user.type(amountField(dialog), "12500,50");
    await user.click(await within(dialog).findByRole("radio", { name: "Matériaux" }));
    const alert = await within(dialog).findByRole("status", { name: "Déjà saisie ?" });
    expect(within(alert).getByRole("link", { name: "Voir DEC-002" })).toBeTruthy();
    const check = calls.checks.at(-1);
    expect(check?.searchParams.get("amount")).toBe("12500.5");
    expect(check?.searchParams.get("categoryId")).toBe(CATEGORY_MATERIALS_ID);
    expect(check?.searchParams.get("date")).toBe(todayDateOnly());

    await user.click(within(alert).getByRole("button", { name: "C'est une autre dépense" }));
    expect(within(dialog).queryByText("Déjà saisie ?")).toBeNull();
  });
});

describe("Avance à un ouvrier (US-CAI-005)", () => {
  it("préchoisit « Avance ouvrier », impose une personne de la liste du chantier et rappelle ce qui a déjà été donné (CA-CAI-005.1 à 005.3)", async () => {
    mockCashReads({ advancesThisMonth: 8000, duplicates: [] });
    const bodies: Record<string, unknown>[] = [];
    server.use(
      http.post(apiUrl("/cash-boxes/:boxId/expenses"), async ({ request }) => {
        bodies.push((await request.json()) as Record<string, unknown>);
        return HttpResponse.json(created(), { status: 201 });
      }),
    );
    const user = userEvent.setup();
    renderApp(minePath);

    const dialog = await openCreation(user, "Avance ouvrier", "Avance à un ouvrier");
    expect(within(dialog).getByRole("radio", { name: "Avance ouvrier" }).getAttribute("aria-checked")).toBe("true");
    await user.type(amountField(dialog), "5000");
    await user.click(within(dialog).getByText("Sans reçu"));
    await user.click(within(dialog).getAllByRole("textbox", { name: /^Pourquoi sans reçu/ })[0] as HTMLElement);
    await user.click(await screen.findByRole("option", { name: "Payé en main propre" }));
    await user.click(within(dialog).getByRole("button", { name: "Enregistrer la dépense" }));
    // Pas de nom tapé à la main : la personne se choisit dans la liste.
    expect(await within(dialog).findByText("Choisissez la personne payée.")).toBeTruthy();
    expect(bodies).toHaveLength(0);

    await user.click(within(dialog).getAllByRole("textbox", { name: /^Personne payée/ })[0] as HTMLElement);
    await user.click(await screen.findByRole("option", { name: "Rachid M." }));
    expect(await within(dialog).findByText("Déjà donné ce mois sur vos caisses : 8 000,00 DZD")).toBeTruthy();
    // « Ajouter une personne au chantier » mène à la fiche du chantier de la caisse.
    expect(within(dialog).getByRole("link", { name: "Ajouter une personne au chantier" }).getAttribute("href")).toBe(`/sites/${SITE_UV18_ID}`);
    await user.click(within(dialog).getByRole("button", { name: "Enregistrer la dépense" }));

    await waitFor(() => expect(bodies).toHaveLength(1));
    expect(bodies[0]).toMatchObject({ categoryId: CATEGORY_ADVANCE_ID, tierId: "00000000-0000-7000-8000-0000000000e1", amount: 5000, beneficiaryName: null, noProofReasonCode: "PaidInHand" });
  });
});

describe("Fiche d'une dépense : corriger, annuler, photos (US-CAI-006)", () => {
  it("ouvre la dépense depuis le journal : détail, photo lue avec la session, historique (CA-CAI-006.1, 004.7)", async () => {
    mockCashReads();
    const user = userEvent.setup();
    renderApp(minePath);

    await user.click(await screen.findByRole("link", { name: "Ouvrir la dépense DEC-002" }));
    const drawer = await dialogOf("Dépense DEC-002");
    expect(within(drawer).getByText("Transport et déchargement")).toBeTruthy();
    expect(within(drawer).getByText("Transporteur Kappa")).toBeTruthy();
    const image = await within(drawer).findByRole("img", { name: "Justificatif, photo 1" });
    expect(image.getAttribute("src")).toBe("blob:test/cash-photo-1");
    expect(within(drawer).getByText("Dépense saisie")).toBeTruthy();
    expect(within(drawer).getByRole("button", { name: "Corriger" })).toBeTruthy();
    expect(within(drawer).getByRole("button", { name: "Annuler la dépense" })).toBeTruthy();
  });

  it("corrige avec la version lue : remplacement complet, les photos restent la preuve (CA-CAI-006.1)", async () => {
    mockCashReads();
    const bodies: Record<string, unknown>[] = [];
    server.use(
      http.put(apiUrl("/cash-boxes/:boxId/expenses/:expenseId"), async ({ request }) => {
        bodies.push((await request.json()) as Record<string, unknown>);
        return HttpResponse.json(created({ number: "DEC-002", amount: 13000 }));
      }),
    );
    const user = userEvent.setup();
    renderApp(expensePath);

    const drawer = await dialogOf("Dépense DEC-002");
    await user.click(await within(drawer).findByRole("button", { name: "Corriger" }));
    const dialog = await expenseDialog("Corriger DEC-002");
    expect((amountField(dialog) as HTMLInputElement).value).toBe("12500,5");
    await user.clear(amountField(dialog));
    await user.type(amountField(dialog), "13000");
    await user.click(within(dialog).getByRole("button", { name: "Enregistrer" }));

    expect(await screen.findByText("DEC-002 corrigée.")).toBeTruthy();
    expect(bodies[0]).toMatchObject({ version: "52030", amount: 13000, categoryId: expect.any(String), withPhoto: true, noProofReasonCode: null });
  });

  it("propose de recharger quand la dépense a été modifiée entre-temps (409, CA-CAI-006.5)", async () => {
    mockCashReads();
    server.use(
      http.put(apiUrl("/cash-boxes/:boxId/expenses/:expenseId"), () =>
        problem(409, "CONFLIT_VERSION", { current: makeCashExpense({ amount: 14000, version: "52099", updatedByName: "Karim Z." }) }),
      ),
    );
    const user = userEvent.setup();
    renderApp(expensePath);

    const drawer = await dialogOf("Dépense DEC-002");
    await user.click(await within(drawer).findByRole("button", { name: "Corriger" }));
    const dialog = await expenseDialog("Corriger DEC-002");
    await user.click(within(dialog).getByRole("button", { name: "Enregistrer" }));
    expect(await within(dialog).findByText("Dépense modifiée entre-temps")).toBeTruthy();
    await user.click(within(dialog).getByRole("button", { name: "Recharger la dépense" }));
    await waitFor(() => expect((amountField(dialog) as HTMLInputElement).value).toBe("14000"));
  });

  it("annule avec un motif de la liste ; « Autre » exige une remarque (CA-CAI-006.3)", async () => {
    mockCashReads();
    const bodies: Record<string, unknown>[] = [];
    server.use(
      http.post(apiUrl("/cash-boxes/:boxId/expenses/:expenseId/cancel"), async ({ request }) => {
        bodies.push((await request.json()) as Record<string, unknown>);
        return HttpResponse.json(created({ status: "Cancelled" }));
      }),
    );
    const user = userEvent.setup();
    renderApp(expensePath);

    const drawer = await dialogOf("Dépense DEC-002");
    await user.click(await within(drawer).findByRole("button", { name: "Annuler la dépense" }));
    const dialog = await dialogOf("Annuler DEC-002");
    await user.click(within(dialog).getByRole("button", { name: "Annuler la dépense" }));
    expect(await within(dialog).findByText("Choisissez un motif.")).toBeTruthy();
    await user.click(within(dialog).getAllByRole("textbox", { name: /^Motif/ })[0] as HTMLElement);
    await user.click(await screen.findByRole("option", { name: "Erreur de saisie" }));
    await user.click(within(dialog).getByRole("button", { name: "Annuler la dépense" }));

    expect(await screen.findByText("DEC-002 annulée.")).toBeTruthy();
    expect(bodies[0]).toEqual({ reasonCode: "EntryError", reasonNote: null });
  });

  it("ne propose ni correction ni annulation sur une dépense approuvée ; la photo s'y ajoute encore (CA-CAI-006.4, 004.4)", async () => {
    mockCashReads({ expense: makeCashExpenseDetail({ status: "Approved" }) });
    renderApp(expensePath);

    const drawer = await dialogOf("Dépense DEC-002");
    expect(await within(drawer).findByText("Approuvée")).toBeTruthy();
    expect(within(drawer).queryByRole("button", { name: "Corriger" })).toBeNull();
    expect(within(drawer).queryByRole("button", { name: "Annuler la dépense" })).toBeNull();
    expect(within(drawer).queryByRole("button", { name: /^Retirer la photo/ })).toBeNull();
    expect(drawer.querySelector('input[type="file"]')).not.toBeNull();
  });

  it("n'ajoute plus de photo sur une dépense rejetée ou annulée (CA-CAI-004.4)", async () => {
    mockCashReads({ expense: makeCashExpenseDetail({ status: "Rejected" }) });
    renderApp(expensePath);
    const drawer = await dialogOf("Dépense DEC-002");
    await within(drawer).findByText("Rejetée");
    expect(drawer.querySelector('input[type="file"]')).toBeNull();
  });

  it("la direction consulte la dépense sans jamais la modifier (CA-CAI-006.9)", async () => {
    mockSession("Direction", { id: DIRECTION_ID });
    mockCashReads({ details: [makeCashBoxDetail()] });
    renderApp(`/cash/boxes/${BOX_K1_ID}/expenses/${EXPENSE_DEC002_ID}`);

    const drawer = await dialogOf("Dépense DEC-002");
    expect(await within(drawer).findByText("Saisie")).toBeTruthy();
    expect(within(drawer).queryByRole("button", { name: "Corriger" })).toBeNull();
    expect(within(drawer).queryByRole("button", { name: "Annuler la dépense" })).toBeNull();
    expect(drawer.querySelector('input[type="file"]')).toBeNull();
  });

  it("retire une photo après confirmation et bloque l'ajout au maximum de 5 photos (CA-CAI-004.5)", async () => {
    const photos = Array.from({ length: 5 }, (_, index) => ({ id: `00000000-0000-7000-8000-00000000f0${index}`, contentStatus: "Uploaded" as const, sizeBytes: 4, takenAt: "2026-11-26T09:58:00Z", createdAt: "2026-11-26T10:00:00Z", createdByName: "Karim Z." }));
    mockCashReads({ expense: makeCashExpenseDetail({ photos, photoCount: 5 }), settings: makeCashSettings() });
    const deleted: string[] = [];
    server.use(
      http.delete(apiUrl("/cash-boxes/:boxId/expenses/:expenseId/photos/:photoId"), ({ params }) => {
        deleted.push(String(params["photoId"]));
        return new HttpResponse(null, { status: 204 });
      }),
    );
    const user = userEvent.setup();
    renderApp(expensePath);

    const drawer = await dialogOf("Dépense DEC-002");
    expect(await within(drawer).findByText("5 photos au maximum par dépense.")).toBeTruthy();
    expect(drawer.querySelector('input[type="file"]')).toBeNull();
    await user.click(within(drawer).getByRole("button", { name: "Retirer la photo 2" }));
    const confirm = await dialogOf("Retirer la photo");
    await user.click(within(confirm).getByRole("button", { name: "Retirer" }));
    expect(await screen.findByText("Photo 2 retirée.")).toBeTruthy();
    expect(deleted).toEqual(["00000000-0000-7000-8000-00000000f01"]);
  });

  it("affiche le refus du serveur quand on retire la dernière photo d'une dépense sans motif (CA-CAI-004.1)", async () => {
    mockCashReads();
    server.use(http.delete(apiUrl("/cash-boxes/:boxId/expenses/:expenseId/photos/:photoId"), () => problem(422, "JUSTIFICATIF_OU_MOTIF_OBLIGATOIRE")));
    const user = userEvent.setup();
    renderApp(expensePath);

    const drawer = await dialogOf("Dépense DEC-002");
    await user.click(await within(drawer).findByRole("button", { name: "Retirer la photo 1" }));
    const confirm = await dialogOf("Retirer la photo");
    await user.click(within(confirm).getByRole("button", { name: "Retirer" }));
    expect(await screen.findByText("Ajoutez une photo ou un motif.")).toBeTruthy();
  });

  it("signale une photo en attente d'envoi sans l'afficher (CA-CAI-004.2)", async () => {
    mockCashReads({
      expense: makeCashExpenseDetail({
        marks: ["PhotoPending"],
        pendingPhotoCount: 1,
        photoCount: 0,
        photos: [{ id: CASH_PHOTO_ID, contentStatus: "Pending", sizeBytes: 4, takenAt: "2026-11-26T09:58:00Z", createdAt: "2026-11-26T10:00:00Z", createdByName: "Karim Z." }],
      }),
    });
    renderApp(expensePath);
    const drawer = await dialogOf("Dépense DEC-002");
    expect((await within(drawer).findAllByText("Photo en attente")).length).toBeGreaterThan(0);
    expect(within(drawer).queryByRole("img")).toBeNull();
  });
});

describe("Journal d'un chef (CA-CAI-007.7)", () => {
  it("pagine côté serveur : 20 lignes, la page 2 se lit dans l'adresse", async () => {
    const calls = mockCashReads({ ledger: [makeCashLedgerLine()], ledgerTotalCount: 45 });
    const user = userEvent.setup();
    renderApp(minePath);

    await screen.findByRole("list", { name: "Opérations de la caisse, les plus récentes d'abord" });
    expect(calls.ledger[0]?.searchParams.get("pageSize")).toBe("20");
    await user.click(screen.getByRole("button", { name: "Page 2 sur 3" }));
    await waitFor(() => expect(calls.ledger.at(-1)?.searchParams.get("page")).toBe("2"));
  });
});

describe("Arabe (RTL) : saisie d'une dépense", () => {
  it("affiche le formulaire de dépense et la fiche en arabe, montants et numéros de gauche à droite", async () => {
    mockSession("ChefChantier", { id: CHEF2_ID, language: "ar" });
    mockCashReads();
    const user = userEvent.setup();
    renderApp(minePath, "ar");

    await user.click(await screen.findByRole("button", { name: "+ مصروف" }));
    const dialog = await dialogOf("مصروف جديد");
    expect(document.documentElement.dir).toBe("rtl");
    expect(await within(dialog).findByRole("textbox", { name: /^المبلغ \(بالدينار\)/ })).toBeTruthy();
    expect(within(dialog).getByRole("radio", { name: "مواد" })).toBeTruthy();
    expect(within(dialog).getByRole("radio", { name: "تسبيق للعامل" })).toBeTruthy();
    expect(within(dialog).getByText("بدون وصل")).toBeTruthy();
    await user.type(within(dialog).getByRole("textbox", { name: /^المبلغ \(بالدينار\)/ }), "45000");
    const preview = [...dialog.querySelectorAll('bdi[dir="ltr"]')].map((node) => node.textContent);
    expect(preview.some((text) => /45\s000,00\sDZD/.test(text ?? ""))).toBe(true);
  });

  it("affiche la fiche d'une dépense en arabe : statut, catégorie, historique", async () => {
    mockSession("ChefChantier", { id: CHEF2_ID, language: "ar" });
    mockCashReads();
    renderApp(expensePath, "ar");

    const drawer = await screen.findByRole("dialog", { name: /^المصروف/ });
    expect(await within(drawer).findByText("النقل والتفريغ")).toBeTruthy();
    expect(within(drawer).getByText("مسجَّل")).toBeTruthy();
    expect(within(drawer).getByText("تسجيل المصروف")).toBeTruthy();
    expect(within(drawer).getByRole("button", { name: "تصحيح" })).toBeTruthy();
    expect([...drawer.querySelectorAll('bdi[dir="ltr"]')].map((node) => node.textContent)).toContain("CH-ECO-UV18 / DEC-002");
  });
});

describe("Gérer les catégories depuis la saisie d'une dépense", () => {
  it("crée une catégorie (nom français et arabe, personne et remarque) et la choisit d'office", async () => {
    mockCashReads();
    const created: Record<string, unknown>[] = [];
    const newCategory = { id: "00000000-0000-7000-8000-0000000000c9", nameFr: "Carburant", nameAr: "وقود", requiresPerson: false, requiresNote: true, systemCode: null, sortOrder: 11, isActive: true, version: "1" };
    server.use(
      http.post(apiUrl("/cash-categories"), async ({ request }) => {
        created.push((await request.json()) as Record<string, unknown>);
        return HttpResponse.json(newCategory, { status: 201 });
      }),
      http.get(apiUrl("/cash-categories"), () => HttpResponse.json({ items: [...makeCashCategories(), newCategory] })),
    );
    const user = userEvent.setup();
    renderApp(minePath);

    const dialog = await openCreation(user);
    await user.click(within(dialog).getByRole("button", { name: "Nouvelle catégorie" }));
    const form = await screen.findByRole("dialog", { name: "Nouvelle catégorie" });
    await user.click(within(form).getByRole("button", { name: "Créer" }));
    expect(within(form).getByText("Le nom est obligatoire.")).toBeTruthy();
    await user.type(within(form).getByRole("textbox", { name: /Nom en français/ }), "Carburant");
    await user.type(within(form).getByRole("textbox", { name: /Nom en arabe/ }), "وقود");
    await user.click(within(form).getByRole("switch", { name: /remarque/i }));
    await user.click(within(form).getByRole("button", { name: "Créer" }));

    expect(await screen.findByText("Catégorie ajoutée.")).toBeTruthy();
    expect(created[0]).toMatchObject({ nameFr: "Carburant", nameAr: "وقود", requiresPerson: false, requiresNote: true });
    expect((await within(dialog).findByRole("radio", { name: "Carburant" })).getAttribute("aria-checked")).toBe("true");
  });

  it("désactive une catégorie depuis « Gérer les catégories » ; la catégorie du système ne se désactive pas", async () => {
    mockCashReads();
    const calls: string[] = [];
    server.use(
      http.post(apiUrl("/cash-categories/:categoryId/deactivate"), ({ params }) => {
        calls.push(String(params["categoryId"]));
        return HttpResponse.json({ ...makeCashCategories()[0], isActive: false, version: "2" });
      }),
    );
    const user = userEvent.setup();
    renderApp(minePath);

    const dialog = await openCreation(user);
    await user.click(within(dialog).getByRole("button", { name: "Gérer les catégories" }));
    const list = await screen.findByRole("dialog", { name: "Catégories de dépense" });
    const rows = await within(list).findAllByTestId("cash-category-row");
    const advance = rows.find((row) => within(row).queryByText("Avance ouvrier"));
    expect(advance && within(advance).queryByRole("button", { name: "Désactiver" })).toBeNull();
    const materials = rows.find((row) => within(row).queryByText("Matériaux"));
    await user.click(within(materials as HTMLElement).getByRole("button", { name: "Désactiver" }));
    await waitFor(() => expect(calls).toEqual([CATEGORY_MATERIALS_ID]));
  });

  it("ne propose rien à un rôle sans le droit", async () => {
    mockCashReads();
    mockSession("ChefChantier", { id: CHEF2_ID, permissions: ["CashBoxes.View", "CashBoxes.Use"] });
    const user = userEvent.setup();
    renderApp(minePath);

    const dialog = await openCreation(user);
    expect(within(dialog).queryByRole("button", { name: "Nouvelle catégorie" })).toBeNull();
    expect(within(dialog).queryByRole("button", { name: "Gérer les catégories" })).toBeNull();
  });
});

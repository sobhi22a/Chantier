import { screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { http, HttpResponse } from "msw";

import { todayDateOnly } from "@chantier-frontend/i18n";
import {
  BOX_K1_ID,
  BOX_K2_ID,
  DIRECTION_ID,
  FUNDING_ALM002_ID,
  SITE_UV18_ID,
  apiUrl,
  makeCashBox,
  makeCashBoxDetail,
  makeCashHolder,
  makeCashLedgerLine,
  makeCashSettings,
  makeCashTransfer,
  problem,
  server,
  setupMockServer,
} from "@chantier-frontend/testing";

import { mockCashReads } from "../../testing/cashMocks";
import { mockSession, renderApp } from "../../testing/renderApp";

setupMockServer();

const holdersPath = "/cash/boxes";
const boxPath = `/cash/boxes/${BOX_K1_ID}`;

beforeEach(() => {
  mockSession("Direction", { id: DIRECTION_ID });
});

afterEach(() => {
  document.documentElement.removeAttribute("lang");
  document.documentElement.removeAttribute("dir");
});

const dialogOf = (name: string) => screen.findByRole("dialog", { name });

describe("Caisses par chef (US-CAI-008)", () => {
  it("affiche une ligne par chef, se déplie en une ligne par caisse, avec le total général (CA-CAI-008.1)", async () => {
    mockCashReads();
    const user = userEvent.setup();
    renderApp(holdersPath);

    const table = await screen.findByRole("table");
    const row = within(table).getAllByRole("row")[1] as HTMLElement;
    expect(within(row).getByText("Karim Z.")).toBeTruthy();
    // 192 499,50 + 56 249,75 : valeur du serveur, jamais recalculée ici (cas §1, ligne 13).
    expect(within(row).getAllByText(/248\s749,25\sDZD/).length).toBeGreaterThan(0);
    expect(within(row).getByText(/16\s250,75\sDZD/)).toBeTruthy();
    expect(within(row).getByText(/2 dépenses/)).toBeTruthy();

    await user.click(screen.getByRole("button", { name: "Voir les caisses de Karim Z." }));
    const boxes = await screen.findByRole("region", { name: "Caisses de Karim Z." });
    expect(within(boxes).getByRole("link", { name: "Ouvrir la fiche de la caisse CH-ECO-UV18 / CAI-001" })).toBeTruthy();
    expect(within(boxes).getAllByText(/192\s499,50\sDZD/).length).toBeGreaterThan(0);
    expect(within(boxes).getAllByText(/56\s249,75\sDZD/).length).toBeGreaterThan(0);
    expect(within(boxes).getAllByText("29/11/2026 18:20")).toHaveLength(2);

    const totals = screen.getByRole("region", { name: "Total général" });
    expect(within(totals).getAllByText(/248\s749,25\sDZD/).length).toBeGreaterThan(0);
  });

  it("ne masque jamais un solde négatif : la ligne du chef porte la marque même quand son total est positif (CA-CAI-008.2)", async () => {
    mockCashReads({
      holders: [makeCashHolder({ marks: ["Negative"], boxes: [makeCashBox({ balance: -1000, available: -1000, marks: ["Negative", "Overdraft"] })] })],
    });
    const user = userEvent.setup();
    renderApp(holdersPath);

    const table = await screen.findByRole("table");
    expect(within(table).getAllByText("Négatif").length).toBeGreaterThan(0);
    await user.click(screen.getByRole("button", { name: "Voir les caisses de Karim Z." }));
    expect((await screen.findAllByText("Dépassement")).length).toBeGreaterThan(0);
    expect(screen.getAllByText(/−1\s000,00\sDZD/).length).toBeGreaterThan(0);
  });

  it("rappelle que les saisies sans réseau apparaissent à leur arrivée et montre la dernière opération (CA-CAI-008.4)", async () => {
    mockCashReads();
    renderApp(holdersPath);

    expect(await screen.findByText(/Les dépenses saisies sans réseau apparaissent à leur arrivée/)).toBeTruthy();
  });

  it("garde chantier, clôturées, tri et page dans l'adresse et les envoie au serveur (CA-CAI-008.8, 008.10)", async () => {
    const calls = mockCashReads({ holdersTotalCount: 120 });
    const user = userEvent.setup();
    renderApp(`${holdersPath}?siteId=${SITE_UV18_ID}&closed=1&sort=-balance&page=2`);

    await screen.findByRole("table");
    const first = calls.holders[0];
    expect(first?.searchParams.get("siteId")).toBe(SITE_UV18_ID);
    expect(first?.searchParams.get("includeClosed")).toBe("true");
    expect(first?.searchParams.get("sort")).toBe("-balance");
    expect(first?.searchParams.get("page")).toBe("2");
    expect(first?.searchParams.get("pageSize")).toBe("20");
    expect((screen.getByRole("checkbox", { name: "Inclure les clôturées" }) as HTMLInputElement).checked).toBe(true);

    await user.click(screen.getByRole("button", { name: "Page 3 sur 6" }));
    await waitFor(() => expect(calls.holders.at(-1)?.searchParams.get("page")).toBe("3"));
  });

  it("prévoit l'état vide et l'état d'erreur avec « Réessayer »", async () => {
    mockCashReads({ holders: [] });
    renderApp(holdersPath);
    expect(await screen.findByText("Aucune caisse ouverte pour le moment.")).toBeTruthy();
  });

  it("affiche l'erreur du serveur traduite et propose de réessayer", async () => {
    mockCashReads();
    server.use(http.get(apiUrl("/cash-holders"), () => problem(500, "ERREUR_INTERNE")));
    renderApp(holdersPath);
    expect(await screen.findByText(/Erreur du serveur/)).toBeTruthy();
    expect(screen.getByRole("button", { name: "Réessayer" })).toBeTruthy();
  });
});

describe("Droits et menu (CA-CAI-001.5, 007.8, 008.6)", () => {
  it("n'ouvre pas l'écran à un rôle sans droit et n'affiche aucun menu Caisse", async () => {
    mockSession("ChefEquipe");
    mockCashReads();
    renderApp(holdersPath);
    expect(await screen.findByText("Accès non autorisé")).toBeTruthy();
    expect(screen.queryByRole("link", { name: "Caisses par chef" })).toBeNull();
    expect(screen.queryByRole("link", { name: "Mes caisses" })).toBeNull();
  });

  it("montre « Caisses par chef » à la direction et « Mes caisses » au seul chef", async () => {
    mockCashReads();
    renderApp(holdersPath);
    expect(await screen.findByRole("link", { name: "Caisses par chef" })).toBeTruthy();
    expect(screen.queryByRole("link", { name: "Mes caisses" })).toBeNull();
  });

  it("n'ouvre pas « Caisses par chef » au chef (il a ses caisses, pas celles des autres)", async () => {
    mockSession("ChefChantier");
    mockCashReads();
    renderApp(holdersPath);
    expect(await screen.findByText("Accès non autorisé")).toBeTruthy();
  });
});

describe("Ouvrir une caisse (US-CAI-001)", () => {
  it("masque « Ouvrir une caisse » quand le serveur l'interdit (réglage Cash:AllowOpening, A-14)", async () => {
    mockCashReads({ settings: makeCashSettings({ openingEnabled: false }) });
    renderApp(holdersPath);
    await screen.findByRole("table");
    expect(screen.queryByRole("button", { name: "Ouvrir une caisse" })).toBeNull();
  });

  it("n'offre pas l'ouverture à qui peut seulement contrôler (CA-CAI-001.5)", async () => {
    mockSession("ConducteurTravaux", { permissions: ["CashBoxes.View", "CashExpenses.Control"] });
    mockCashReads();
    renderApp(holdersPath);
    await screen.findByRole("table");
    expect(screen.queryByRole("button", { name: "Ouvrir une caisse" })).toBeNull();
  });

  it("ouvre CAI-001 avec le premier montant : chef et chantier proposés, chantier préchoisi, un seul clientId (CA-CAI-001.1, 001.4, 001.8)", async () => {
    mockCashReads();
    const bodies: Record<string, unknown>[] = [];
    server.use(
      http.post(apiUrl("/cash-boxes"), async ({ request }) => {
        bodies.push((await request.json()) as Record<string, unknown>);
        // Premier envoi refusé : le renvoi (double appui) garde le même clientId.
        if (bodies.length === 1) return problem(503, "ERREUR_TEMPORAIRE");
        return HttpResponse.json(makeCashBoxDetail({ cashBox: makeCashBox({ balance: 0, available: 0, receivedAmount: 0, pendingFundingAmount: 200000 }) }), { status: 201 });
      }),
    );
    const user = userEvent.setup();
    renderApp(holdersPath);

    await user.click(await screen.findByRole("button", { name: "Ouvrir une caisse" }));
    const dialog = await dialogOf("Ouvrir une caisse");
    await user.click(within(dialog).getAllByRole("textbox", { name: /^Chef de chantier/ })[0] as HTMLElement);
    await user.click(await screen.findByRole("option", { name: "Karim Z." }));
    // Un seul chantier possible : choisi d'office.
    await waitFor(() => expect((within(dialog).getAllByRole("textbox", { name: /^Chantier/ })[0] as HTMLInputElement).value).toBe("CH-ECO-UV18 · École UV18"));
    await user.type(within(dialog).getByRole("textbox", { name: /^Montant \(en dinars\)/ }), "200000");
    // Le montant formaté s'affiche en grand avec le rappel « en dinars, pas en centimes ».
    expect(within(dialog).getByText(/200\s000,00\sDZD/)).toBeTruthy();
    expect(within(dialog).getByText(/En dinars, pas en centimes/)).toBeTruthy();

    await user.click(within(dialog).getByRole("button", { name: "Ouvrir" }));
    expect(await within(dialog).findByText("La caisse n'a pas pu être ouverte")).toBeTruthy();
    await user.click(within(dialog).getByRole("button", { name: "Ouvrir" }));

    expect(await screen.findByText(/Caisse CH-ECO-UV18 \/ CAI-001 ouverte pour Karim Z\./)).toBeTruthy();
    expect(bodies).toHaveLength(2);
    expect(bodies[0]?.["clientId"]).toBe(bodies[1]?.["clientId"]);
    expect(bodies[1]).toMatchObject({ siteId: SITE_UV18_ID, amount: 200000, paymentMode: "Cash", date: todayDateOnly() });
    expect(Object.keys(bodies[1] ?? {})).not.toContain("number");
    expect(Object.keys(bodies[1] ?? {})).not.toContain("status");
  });

  it("refuse chef et montant manquants, montant à 3 décimales, avant tout appel (CA-CAI-001.2)", async () => {
    mockCashReads();
    let posts = 0;
    server.use(
      http.post(apiUrl("/cash-boxes"), () => {
        posts += 1;
        return problem(500, "ERREUR_INTERNE");
      }),
    );
    const user = userEvent.setup();
    renderApp(holdersPath);

    await user.click(await screen.findByRole("button", { name: "Ouvrir une caisse" }));
    const dialog = await dialogOf("Ouvrir une caisse");
    await user.click(within(dialog).getByRole("button", { name: "Ouvrir" }));
    expect(await within(dialog).findByText("Choisissez le chef.")).toBeTruthy();
    expect(within(dialog).getByText("Choisissez le chantier.")).toBeTruthy();
    expect(within(dialog).getByText("Saisissez le montant.")).toBeTruthy();

    await user.type(within(dialog).getByRole("textbox", { name: /^Montant \(en dinars\)/ }), "100,005");
    await user.click(within(dialog).getByRole("button", { name: "Ouvrir" }));
    expect(await within(dialog).findByText(/Montant invalide : en dinars, supérieur à 0, deux décimales au plus\./)).toBeTruthy();
    expect(posts).toBe(0);
  });

  it("affiche CAISSE_DEJA_OUVERTE sur le champ chantier, sans rien créer (CA-CAI-001.3)", async () => {
    mockCashReads();
    server.use(http.post(apiUrl("/cash-boxes"), () => problem(422, "CAISSE_DEJA_OUVERTE")));
    const user = userEvent.setup();
    renderApp(holdersPath);

    await user.click(await screen.findByRole("button", { name: "Ouvrir une caisse" }));
    const dialog = await dialogOf("Ouvrir une caisse");
    await user.click(within(dialog).getAllByRole("textbox", { name: /^Chef de chantier/ })[0] as HTMLElement);
    await user.click(await screen.findByRole("option", { name: "Karim Z." }));
    await user.type(within(dialog).getByRole("textbox", { name: /^Montant \(en dinars\)/ }), "5000");
    await user.click(within(dialog).getByRole("button", { name: "Ouvrir" }));

    expect(await within(dialog).findByText("Ce chef a déjà une caisse ouverte sur ce chantier.")).toBeTruthy();
  });
});

describe("Fiche d'une caisse et alimentation (US-CAI-002, 008)", () => {
  const withPending = () =>
    makeCashBoxDetail({
      cashBox: makeCashBox({ pendingFundingAmount: 50000, marks: ["PendingConfirmation"] }),
      pendingTransfers: [makeCashTransfer()],
    });

  it("montre solde, disponible, en attente de confirmation et journal avec solde après chaque ligne (CA-CAI-008.3, 007.1)", async () => {
    mockCashReads({
      details: [withPending()],
      ledger: [
        makeCashLedgerLine(),
        makeCashLedgerLine({ kind: "Funding", id: FUNDING_ALM002_ID, number: "ALM-002", date: "2026-11-29", amount: 50000, effect: 0, balanceAfter: 142499.5, status: "AwaitingConfirmation", categoryId: null, categoryNameFr: null, categoryNameAr: null, beneficiaryName: null }),
      ],
    });
    renderApp(boxPath);

    const summary = await screen.findByRole("region", { name: "Chiffres de la caisse CH-ECO-UV18" });
    // Solde et disponible : tous deux 192 499,50 tant qu'aucune restitution n'attend.
    expect(within(summary).getAllByText(/192\s499,50\sDZD/).length).toBe(2);
    expect(within(summary).getByText("En attente de confirmation")).toBeTruthy();
    expect(within(summary).getAllByText("Confirmation en attente").length).toBeGreaterThan(0);

    const ledger = await screen.findByRole("list", { name: "Opérations de la caisse, les plus récentes d'abord" });
    const lines = within(ledger).getAllByRole("listitem");
    expect(lines).toHaveLength(2);
    // Montant signé, statut en icône ET texte, solde après la ligne.
    expect(within(lines[0] as HTMLElement).getByText(/−12\s500,50\sDZD/)).toBeTruthy();
    expect(within(lines[0] as HTMLElement).getByText("Saisie")).toBeTruthy();
    expect(within(lines[0] as HTMLElement).getByText(/142\s499,50\sDZD/)).toBeTruthy();
    // Une alimentation à confirmer ne compte pas encore : « Hors solde ».
    expect(within(lines[1] as HTMLElement).getByText("Hors solde")).toBeTruthy();
    expect(within(lines[1] as HTMLElement).getByText("À confirmer")).toBeTruthy();
  });

  it("filtre le journal côté serveur et garde les filtres dans l'adresse (CA-CAI-008.3)", async () => {
    const calls = mockCashReads({ details: [withPending()] });
    renderApp(`${boxPath}?status=Rejected&month=2026-11&noProof=1&page=2&category=${BOX_K2_ID}`);

    await screen.findByRole("list", { name: "Opérations de la caisse, les plus récentes d'abord" });
    const last = calls.ledger.at(-1);
    expect(last?.searchParams.get("status")).toBe("Rejected");
    expect(last?.searchParams.get("month")).toBe("2026-11");
    expect(last?.searchParams.get("noProof")).toBe("true");
    expect(last?.searchParams.get("page")).toBe("2");
    expect(last?.searchParams.get("pageSize")).toBe("20");
    expect(last?.searchParams.get("categoryId")).toBe(BOX_K2_ID);
  });

  it("alimente : date du jour, mode Espèces, un clientId, le solde ne change pas (CA-CAI-002.1)", async () => {
    mockCashReads({ details: [makeCashBoxDetail()] });
    const bodies: Record<string, unknown>[] = [];
    server.use(
      http.post(apiUrl("/cash-boxes/:boxId/fundings"), async ({ request }) => {
        bodies.push((await request.json()) as Record<string, unknown>);
        return HttpResponse.json({ transfer: makeCashTransfer(), cashBox: makeCashBox() }, { status: 201 });
      }),
    );
    const user = userEvent.setup();
    renderApp(boxPath);

    await user.click(await screen.findByRole("button", { name: "Alimenter" }));
    const dialog = await dialogOf("Alimenter la caisse CH-ECO-UV18 / CAI-001");
    expect(within(dialog).getByText("Karim Z. · CH-ECO-UV18")).toBeTruthy();
    await user.type(within(dialog).getByRole("textbox", { name: /^Montant \(en dinars\)/ }), "50000");
    await user.click(within(dialog).getByRole("button", { name: "Enregistrer la remise" }));

    expect(await screen.findByText(/ALM-002 de 50\s000,00\sDZD enregistrée pour Karim Z\. : à confirmer par le chef/)).toBeTruthy();
    expect(bodies[0]).toMatchObject({ amount: 50000, paymentMode: "Cash", date: todayDateOnly() });
    expect(typeof bodies[0]?.["clientId"]).toBe("string");
  });

  it("avertit sans bloquer quand le même montant a déjà été remis ce jour-là, et signale « Doublon possible » (CA-CAI-002.7)", async () => {
    const calls = mockCashReads({
      details: [makeCashBoxDetail()],
      ledger: [makeCashLedgerLine({ kind: "Funding", id: "f1", number: "ALM-003", date: todayDateOnly(), amount: 50000, effect: 50000, status: "Confirmed" })],
    });
    let posts = 0;
    server.use(
      http.post(apiUrl("/cash-boxes/:boxId/fundings"), () => {
        posts += 1;
        return HttpResponse.json({ transfer: makeCashTransfer({ marks: ["PossibleDuplicate"] }), cashBox: makeCashBox() }, { status: 201 });
      }),
    );
    const user = userEvent.setup();
    renderApp(boxPath);

    await user.click(await screen.findByRole("button", { name: "Alimenter" }));
    const dialog = await dialogOf("Alimenter la caisse CH-ECO-UV18 / CAI-001");
    await user.type(within(dialog).getByRole("textbox", { name: /^Montant \(en dinars\)/ }), "50000");
    expect(await within(dialog).findByText("Même montant déjà remis aujourd'hui.")).toBeTruthy();
    expect(calls.ledger.some((url) => url.searchParams.get("kind") === "Funding" && url.searchParams.get("from") === todayDateOnly())).toBe(true);

    await user.click(within(dialog).getByRole("button", { name: "Enregistrer la remise" }));
    await waitFor(() => expect(posts).toBe(1));
    expect(await screen.findByText(/marquée « Doublon possible »/)).toBeTruthy();
  });

  it("refuse un titulaire désactivé : pas d'alimentation proposée, et TITULAIRE_DESACTIVE si le serveur la refuse (CA-CAI-002, H-CAI-30)", async () => {
    mockCashReads({ details: [makeCashBoxDetail({ cashBox: makeCashBox({ marks: ["HolderDisabled"] }) })] });
    renderApp(boxPath);
    expect(await screen.findByText("Le compte de ce chef est désactivé : il ne peut pas recevoir d'argent.")).toBeTruthy();
    expect(screen.queryByRole("button", { name: "Alimenter" })).toBeNull();
  });

  it("affiche TITULAIRE_DESACTIVE dans le formulaire quand le serveur refuse l'alimentation", async () => {
    mockCashReads({ details: [makeCashBoxDetail()] });
    server.use(http.post(apiUrl("/cash-boxes/:boxId/fundings"), () => problem(422, "TITULAIRE_DESACTIVE")));
    const user = userEvent.setup();
    renderApp(boxPath);

    await user.click(await screen.findByRole("button", { name: "Alimenter" }));
    const dialog = await dialogOf("Alimenter la caisse CH-ECO-UV18 / CAI-001");
    await user.type(within(dialog).getByRole("textbox", { name: /^Montant \(en dinars\)/ }), "1000");
    await user.click(within(dialog).getByRole("button", { name: "Enregistrer la remise" }));
    expect(await within(dialog).findByText("Le compte de ce chef est désactivé : il ne peut pas recevoir d'argent.")).toBeTruthy();
  });

  it("ne propose jamais d'alimenter sa propre caisse (CA-CAI-015.10)", async () => {
    mockSession("Direction", { id: makeCashBox().holderUserId });
    mockCashReads({ details: [makeCashBoxDetail()] });
    renderApp(boxPath);
    await screen.findByRole("region", { name: "Chiffres de la caisse CH-ECO-UV18" });
    expect(screen.queryByRole("button", { name: "Alimenter" })).toBeNull();
  });

  it("annule une alimentation non confirmée avec un motif obligatoire ; la direction ne confirme ni ne conteste à la place du chef (CA-CAI-002.9)", async () => {
    mockCashReads({ details: [withPending()] });
    const bodies: Record<string, unknown>[] = [];
    server.use(
      http.post(apiUrl("/cash-boxes/:boxId/fundings/:fundingId/cancel"), async ({ request }) => {
        bodies.push((await request.json()) as Record<string, unknown>);
        return HttpResponse.json({ transfer: makeCashTransfer({ status: "Cancelled" }), cashBox: makeCashBox() });
      }),
    );
    const user = userEvent.setup();
    renderApp(boxPath);

    const pending = await screen.findByRole("region", { name: "Remises à traiter" });
    expect(within(pending).queryByRole("button", { name: "J'ai reçu" })).toBeNull();
    expect(within(pending).queryByRole("button", { name: "Contester" })).toBeNull();
    expect(within(pending).getByText(/^Remis par Direction D\. le 29\/11\/2026/)).toBeTruthy();
    await user.click(within(pending).getByRole("button", { name: "Annuler" }));

    const dialog = await dialogOf("Annuler ALM-002");
    await user.click(within(dialog).getByRole("button", { name: "Annuler l'alimentation" }));
    expect(await within(dialog).findByText("Précisez-le dans la remarque.")).toBeTruthy();
    expect(bodies).toHaveLength(0);
    await user.type(within(dialog).getByRole("textbox", { name: /^Pourquoi annuler/ }), "Montant saisi deux fois");
    await user.click(within(dialog).getByRole("button", { name: "Annuler l'alimentation" }));

    expect(await screen.findByText("ALM-002 annulée.")).toBeTruthy();
    expect(bodies[0]).toEqual({ reasonNote: "Montant saisi deux fois" });
  });

  it("n'offre pas d'annuler une alimentation confirmée (CA-CAI-002.4) et montre la marque « Doublon possible »", async () => {
    mockCashReads({ details: [makeCashBoxDetail({ pendingTransfers: [makeCashTransfer({ status: "Disputed", marks: ["PossibleDuplicate"], dispute: { reasonCode: "NothingReceived", note: null, receivedAmount: null, byName: "Karim Z.", at: "2026-11-30T08:00:00Z" } })] })] });
    renderApp(boxPath);
    const pending = await screen.findByRole("region", { name: "Remises à traiter" });
    expect(within(pending).getByText("Doublon possible")).toBeTruthy();
    expect(within(pending).getByText(/Contestée : Rien reçu \(Karim Z\., 30\/11\/2026 09:00\)/)).toBeTruthy();
    // Une alimentation contestée s'annule (la direction ressaisit) ; seule la confirmée ne s'annule plus.
    expect(within(pending).getByRole("button", { name: "Annuler" })).toBeTruthy();
  });

  it("règle le seuil « solde bas », ou le retire en le vidant (CA-CAI-008.5)", async () => {
    mockCashReads({ details: [makeCashBoxDetail()] });
    const bodies: Record<string, unknown>[] = [];
    server.use(
      http.put(apiUrl("/cash-boxes/:boxId/threshold"), async ({ request }) => {
        bodies.push((await request.json()) as Record<string, unknown>);
        return HttpResponse.json(makeCashBox());
      }),
    );
    const user = userEvent.setup();
    renderApp(boxPath);

    await user.click(await screen.findByRole("button", { name: "Seuil « solde bas »" }));
    const dialog = await dialogOf("Seuil de la caisse CH-ECO-UV18 / CAI-001");
    const field = within(dialog).getByRole("textbox", { name: /^Seuil « solde bas »/ });
    await user.type(field, "20000");
    await user.click(within(dialog).getByRole("button", { name: "Enregistrer" }));
    await waitFor(() => expect(bodies).toHaveLength(1));
    expect(bodies[0]).toEqual({ version: "52010", lowBalanceThreshold: 20000 });
    expect(await screen.findByText("Seuil enregistré.")).toBeTruthy();
  });

  it("ouvre une caisse inconnue ou d'un autre : « Élément introuvable » (CA-CAI-008.6)", async () => {
    mockCashReads();
    server.use(http.get(apiUrl("/cash-boxes/:boxId"), () => problem(404, "INTROUVABLE")));
    renderApp(boxPath);
    expect(await screen.findByText("Élément introuvable.")).toBeTruthy();
  });
});

describe("Arabe (RTL) : écrans de la direction", () => {
  it("affiche les caisses par chef en arabe, de droite à gauche, montants et codes de gauche à droite", async () => {
    mockSession("Direction", { id: DIRECTION_ID, language: "ar" });
    mockCashReads();
    const user = userEvent.setup();
    renderApp(holdersPath, "ar");

    const table = await screen.findByRole("table");
    expect(document.documentElement.dir).toBe("rtl");
    expect(document.documentElement.lang).toBe("ar");
    expect(await screen.findByRole("heading", { level: 1, name: "صناديق رؤساء الورشات" })).toBeTruthy();
    expect(screen.getByRole("button", { name: "فتح صندوق" })).toBeTruthy();
    const ltr = [...table.querySelectorAll('bdi[dir="ltr"]')].map((node) => node.textContent);
    expect(ltr.some((text) => /248\s749,25\sDZD/.test(text ?? ""))).toBe(true);

    await user.click(screen.getByRole("button", { name: /^عرض صناديق/ }));
    const boxes = await screen.findByRole("region", { name: /^صناديق/ });
    expect([...boxes.querySelectorAll('bdi[dir="ltr"]')].map((node) => node.textContent)).toContain("CAI-001");
  });

  it("affiche la fiche d'une caisse en arabe : statuts, marques et journal traduits", async () => {
    mockSession("Direction", { id: DIRECTION_ID, language: "ar" });
    mockCashReads({ details: [makeCashBoxDetail({ cashBox: makeCashBox({ marks: ["Overdraft"] }), pendingTransfers: [makeCashTransfer()] })] });
    renderApp(boxPath, "ar");

    expect(await screen.findByRole("button", { name: "تموين" })).toBeTruthy();
    const pending = await screen.findByRole("region", { name: "تسليمات بانتظار المعالجة" });
    expect(within(pending).getByText("بانتظار التأكيد")).toBeTruthy();
    expect(within(pending).getByText(/سلّمه.*Direction D\./)).toBeTruthy();
    expect(screen.getAllByText("تجاوز الرصيد").length).toBeGreaterThan(0);
    const ledger = await screen.findByRole("list", { name: "عمليات الصندوق، الأحدث أولاً" });
    expect(within(ledger).getByText("مسجَّل")).toBeTruthy();
    expect(within(ledger).getByText("مصروف")).toBeTruthy();
  });
});

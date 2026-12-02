import { screen, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { http, HttpResponse } from "msw";

import {
  BOX_K1_ID,
  CHEF2_ID,
  DIRECTION_ID,
  EXPENSE_DEC002_ID,
  apiUrl,
  makeCashBox,
  makeCashBoxDetail,
  makeCashExpense,
  makeCashExpenseDetail,
  makeCashTransfer,
  server,
  setupMockServer,
} from "@chantier-frontend/testing";

import { mockCashReads } from "../../testing/cashMocks";
import { mockSession, renderApp } from "../../testing/renderApp";

setupMockServer();

const expensePath = `/cash/boxes/${BOX_K1_ID}/expenses/${EXPENSE_DEC002_ID}`;
const DEC003_ID = "00000000-0000-7000-8000-000000000d03";

const dialogOf = (name: string) => screen.findByRole("dialog", { name });

afterEach(() => {
  document.documentElement.removeAttribute("lang");
  document.documentElement.removeAttribute("dir");
});

describe("Dépenses à contrôler (US-CAI-009)", () => {
  beforeEach(() => {
    mockSession("Direction", { id: DIRECTION_ID });
  });

  it("liste les dépenses les plus anciennes d'abord et approuve par lot avec la version lue ; un refus n'empêche pas les autres (CA-CAI-009.1, 009.8)", async () => {
    mockCashReads();
    const urls: URL[] = [];
    const bodies: unknown[] = [];
    server.use(
      http.get(apiUrl("/cash-expenses"), ({ request }) => {
        urls.push(new URL(request.url));
        return HttpResponse.json({
          items: [makeCashExpense(), makeCashExpense({ id: DEC003_ID, number: "DEC-003", amount: 8000, version: "52031" })],
          page: 1,
          pageSize: 20,
          totalCount: 2,
        });
      }),
      http.post(apiUrl("/cash-expenses/approve"), async ({ request }) => {
        bodies.push(await request.json());
        return HttpResponse.json({
          results: [
            { expenseId: EXPENSE_DEC002_ID, status: "applied", code: null },
            { expenseId: DEC003_ID, status: "rejected", code: "CONFLIT_VERSION" },
          ],
        });
      }),
    );
    const user = userEvent.setup();
    renderApp("/cash/to-control");

    const table = await screen.findByRole("table", { name: "Dépenses à contrôler" });
    expect(within(table).getByText(/DEC-002/)).toBeTruthy();
    expect(within(table).getByText(/DEC-003/)).toBeTruthy();
    expect(urls[0]?.searchParams.get("status")).toBe("Submitted");
    expect(urls[0]?.searchParams.get("sort")).toBe("date");
    expect((screen.getByRole("button", { name: "Approuver la sélection (0)" }) as HTMLButtonElement).disabled).toBe(true);

    await user.click(screen.getByRole("checkbox", { name: "Tout choisir" }));
    await user.click(await screen.findByRole("button", { name: "Approuver la sélection (2)" }));

    expect(await screen.findByText("1 approuvées, 1 refusées : ouvrez-les pour voir pourquoi.")).toBeTruthy();
    expect(bodies[0]).toEqual({
      items: [
        { expenseId: EXPENSE_DEC002_ID, version: "52030" },
        { expenseId: DEC003_ID, version: "52031" },
      ],
    });
  });

  it("n'offre aucune sélection pour les dépenses déjà contrôlées", async () => {
    mockCashReads();
    server.use(
      http.get(apiUrl("/cash-expenses"), () =>
        HttpResponse.json({ items: [makeCashExpense({ status: "Approved" })], page: 1, pageSize: 20, totalCount: 1 }),
      ),
    );
    renderApp("/cash/to-control?status=Approved");

    const table = await screen.findByRole("table", { name: "Dépenses à contrôler" });
    expect(within(table).queryByRole("checkbox", { name: /Choisir DEC-002/ })).toBeNull();
    expect((within(table).getByRole("checkbox", { name: "Tout choisir" }) as HTMLInputElement).disabled).toBe(true);
  });

  it("approuve depuis le tiroir avec la version lue (CA-CAI-009.2)", async () => {
    mockCashReads();
    const bodies: unknown[] = [];
    server.use(
      http.post(apiUrl("/cash-boxes/:boxId/expenses/:expenseId/approve"), async ({ request }) => {
        bodies.push(await request.json());
        return HttpResponse.json({ expense: makeCashExpenseDetail({ status: "Approved" }), cashBoxes: [makeCashBox()] });
      }),
    );
    const user = userEvent.setup();
    renderApp(expensePath);

    const drawer = await dialogOf("Dépense DEC-002");
    const actions = await within(drawer).findByRole("group", { name: "Contrôle de la dépense" });
    expect(within(actions).getByRole("button", { name: "Demander un complément" })).toBeTruthy();
    await user.click(within(actions).getByRole("button", { name: "Approuver" }));

    expect(await screen.findByText("DEC-002 approuvée.")).toBeTruthy();
    expect(bodies[0]).toEqual({ version: "52030" });
  });

  it("rejette avec un motif de la liste : le montant revient au solde du chef (CA-CAI-009.3)", async () => {
    mockCashReads();
    const bodies: unknown[] = [];
    server.use(
      http.post(apiUrl("/cash-boxes/:boxId/expenses/:expenseId/reject"), async ({ request }) => {
        bodies.push(await request.json());
        return HttpResponse.json({ expense: makeCashExpenseDetail({ status: "Rejected" }), cashBoxes: [makeCashBox()] });
      }),
    );
    const user = userEvent.setup();
    renderApp(expensePath);

    const drawer = await dialogOf("Dépense DEC-002");
    await user.click(await within(drawer).findByRole("button", { name: "Rejeter" }));
    const dialog = await dialogOf("Rejeter DEC-002");
    await user.click(within(dialog).getByRole("button", { name: "Rejeter" }));
    expect(bodies).toHaveLength(0);
    await user.click(within(dialog).getAllByRole("textbox", { name: /^Motif/ })[0] as HTMLElement);
    await user.click(await screen.findByRole("option", { name: "Non justifiée" }));
    await user.click(within(dialog).getByRole("button", { name: "Rejeter" }));

    expect(await screen.findByText("DEC-002 rejetée : le montant revient au solde du chef.")).toBeTruthy();
    expect(bodies[0]).toEqual({ version: "52030", reasonCode: "Unjustified", reasonNote: null });
  });

  it("demande un complément avec une remarque obligatoire (CA-CAI-009.5)", async () => {
    mockCashReads();
    const bodies: unknown[] = [];
    server.use(
      http.post(apiUrl("/cash-boxes/:boxId/expenses/:expenseId/request-info"), async ({ request }) => {
        bodies.push(await request.json());
        return HttpResponse.json({ expense: makeCashExpenseDetail({ status: "NeedsInfo" }), cashBoxes: [makeCashBox()] });
      }),
    );
    const user = userEvent.setup();
    renderApp(expensePath);

    const drawer = await dialogOf("Dépense DEC-002");
    await user.click(await within(drawer).findByRole("button", { name: "Demander un complément" }));
    const dialog = await dialogOf("Demander un complément pour DEC-002");
    await user.click(within(dialog).getByRole("button", { name: "Demander un complément" }));
    expect(bodies).toHaveLength(0);
    await user.type(within(dialog).getByRole("textbox", { name: /^Que faut-il compléter/ }), "Photo illisible");
    await user.click(within(dialog).getByRole("button", { name: "Demander un complément" }));

    expect(await screen.findByText("Complément demandé pour DEC-002.")).toBeTruthy();
    expect(bodies[0]).toEqual({ version: "52030", reasonNote: "Photo illisible" });
  });

  it("propose d'annuler un contrôle sur une dépense approuvée, et plus d'approuver (CA-CAI-009.7)", async () => {
    mockCashReads({ expense: makeCashExpenseDetail({ status: "Approved" }) });
    renderApp(expensePath);

    const drawer = await dialogOf("Dépense DEC-002");
    expect(await within(drawer).findByRole("button", { name: "Annuler le contrôle" })).toBeTruthy();
    expect(within(drawer).queryByRole("button", { name: "Approuver" })).toBeNull();
  });
});

describe("Dépense à compléter, côté chef (US-CAI-009)", () => {
  beforeEach(() => {
    mockSession("ChefChantier", { id: CHEF2_ID });
  });

  it("renvoie la dépense avec une réponse facultative, sans aucune action de contrôle (CA-CAI-009.6)", async () => {
    mockCashReads({
      expense: makeCashExpenseDetail({
        status: "NeedsInfo",
        review: { reasonCode: null, note: "Photo illisible", byName: "Direction D.", at: "2026-11-28T10:00:00Z" },
      }),
    });
    const bodies: unknown[] = [];
    server.use(
      http.post(apiUrl("/cash-boxes/:boxId/expenses/:expenseId/resubmit"), async ({ request }) => {
        bodies.push(await request.json());
        return HttpResponse.json({ expense: makeCashExpenseDetail(), cashBoxes: [makeCashBox()] });
      }),
    );
    const user = userEvent.setup();
    renderApp(`/cash/mine/${BOX_K1_ID}/expenses/${EXPENSE_DEC002_ID}`);

    const drawer = await dialogOf("Dépense DEC-002");
    expect(within(drawer).queryByRole("group", { name: "Contrôle de la dépense" })).toBeNull();
    await user.click(await within(drawer).findByRole("button", { name: "Renvoyer" }));
    const dialog = await dialogOf("Renvoyer DEC-002");
    expect(within(dialog).getByText("Photo illisible")).toBeTruthy();
    await user.type(within(dialog).getByRole("textbox", { name: /^Votre réponse/ }), "Photo refaite");
    await user.click(within(dialog).getByRole("button", { name: "Renvoyer" }));

    expect(await screen.findByText("DEC-002 renvoyée à la direction.")).toBeTruthy();
    expect(bodies[0]).toEqual({ reply: "Photo refaite" });
  });
});

describe("Restitution et clôture (US-CAI-010, 013)", () => {
  it("le chef rend tout le disponible : « Tout rendre » reprend le montant du serveur (CA-CAI-010.1)", async () => {
    mockSession("ChefChantier", { id: CHEF2_ID });
    mockCashReads({ mine: [makeCashBox({ available: 192499.5 })] });
    const bodies: Record<string, unknown>[] = [];
    server.use(
      http.post(apiUrl("/cash-boxes/:boxId/returns"), async ({ request }) => {
        bodies.push((await request.json()) as Record<string, unknown>);
        return HttpResponse.json({ transfer: makeCashTransfer({ kind: "Return", number: "RET-001", amount: 192499.5 }), cashBox: makeCashBox() }, { status: 201 });
      }),
    );
    const user = userEvent.setup();
    renderApp("/cash/mine");

    await user.click(await screen.findByRole("button", { name: "Rendre de l'argent" }));
    const dialog = await dialogOf("Rendre de l'argent · CH-ECO-UV18 / CAI-001");
    await user.click(within(dialog).getByRole("button", { name: "Tout rendre" }));
    expect((within(dialog).getByRole("textbox", { name: /^Montant/ }) as HTMLInputElement).value).toBe("192499,5");
    await user.click(within(dialog).getByRole("button", { name: "Rendre" }));

    expect(await screen.findByText(/RET-001 : .* rendus\. La direction doit confirmer la réception\./)).toBeTruthy();
    expect(bodies[0]).toMatchObject({ amount: 192499.5, paymentMode: "Cash" });
    expect(typeof bodies[0]?.["clientId"]).toBe("string");
  });

  it("la direction confirme la restitution du chef, jamais la sienne (CA-CAI-010.2)", async () => {
    mockSession("Direction", { id: DIRECTION_ID });
    mockCashReads({
      details: [makeCashBoxDetail({ pendingTransfers: [makeCashTransfer({ id: "r1", kind: "Return", number: "RET-001", amount: 20000 })] })],
    });
    const calls: string[] = [];
    server.use(
      http.post(apiUrl("/cash-boxes/:boxId/returns/:returnId/confirm"), ({ params }) => {
        calls.push(String(params["returnId"]));
        return HttpResponse.json({ transfer: makeCashTransfer({ id: "r1", kind: "Return", status: "Confirmed" }), cashBox: makeCashBox() });
      }),
    );
    const user = userEvent.setup();
    renderApp(`/cash/boxes/${BOX_K1_ID}`);

    const pending = await screen.findByRole("region", { name: "Remises à traiter" });
    expect(within(pending).getByText(/^Rendu par/)).toBeTruthy();
    expect(within(pending).queryByRole("button", { name: "J'ai reçu" })).toBeNull();
    await user.click(within(pending).getByRole("button", { name: "Confirmer la réception" }));
    const dialog = await dialogOf("Confirmer RET-001");
    await user.click(within(dialog).getByRole("button", { name: "Confirmer la réception" }));

    expect(await screen.findByText(/RET-001 confirmée/)).toBeTruthy();
    expect(calls).toEqual(["r1"]);
  });

  it("dit ce qui empêche de clôturer et garde le bouton fermé (CA-CAI-013.2)", async () => {
    mockSession("Direction", { id: DIRECTION_ID });
    mockCashReads({
      details: [makeCashBoxDetail({ closureBlockers: { balance: 192499.5, pendingTransfers: ["ALM-002"], expensesToControl: ["DEC-002", "DEC-003"] } })],
    });
    const user = userEvent.setup();
    renderApp(`/cash/boxes/${BOX_K1_ID}`);

    await user.click(await screen.findByRole("button", { name: "Clôturer la caisse" }));
    const dialog = await dialogOf("Clôturer CH-ECO-UV18 / CAI-001");
    expect(within(dialog).getByText(/Solde restant :/)).toBeTruthy();
    expect(within(dialog).getByText("ALM-002")).toBeTruthy();
    expect(within(dialog).getByText("DEC-002, DEC-003")).toBeTruthy();
    expect((within(dialog).getByRole("button", { name: "Clôturer" }) as HTMLButtonElement).disabled).toBe(true);
  });

  it("clôture une caisse réglée (CA-CAI-013.1)", async () => {
    mockSession("Direction", { id: DIRECTION_ID });
    mockCashReads({ details: [makeCashBoxDetail({ closureBlockers: { balance: 0, pendingTransfers: [], expensesToControl: [] } })] });
    const calls: string[] = [];
    server.use(
      http.post(apiUrl("/cash-boxes/:boxId/close"), ({ params }) => {
        calls.push(String(params["boxId"]));
        return HttpResponse.json(makeCashBox({ status: "Closed", closedAt: "2026-12-01T10:00:00Z" }));
      }),
    );
    const user = userEvent.setup();
    renderApp(`/cash/boxes/${BOX_K1_ID}`);

    await user.click(await screen.findByRole("button", { name: "Clôturer la caisse" }));
    const dialog = await dialogOf("Clôturer CH-ECO-UV18 / CAI-001");
    await user.click(within(dialog).getByRole("button", { name: "Clôturer" }));

    expect(await screen.findByText("CH-ECO-UV18 / CAI-001 clôturée.")).toBeTruthy();
    expect(calls).toEqual([BOX_K1_ID]);
  });
});

describe("Avances aux personnes (US-CAI-005)", () => {
  it("montre le total par personne et par chantier, les rejetées à part, sans rien retenir seul (CA-CAI-005.4)", async () => {
    mockSession("Direction", { id: DIRECTION_ID });
    mockCashReads();
    const urls: URL[] = [];
    server.use(
      http.get(apiUrl("/cash-advances"), ({ request }) => {
        urls.push(new URL(request.url));
        return HttpResponse.json({
          month: "2026-12",
          total: 9500,
          rejectedTotal: 4500,
          items: [
            {
              tierId: "t1",
              fullName: "Rachid M.",
              total: 9500,
              rejectedTotal: 4500,
              sites: [{ siteId: "s1", siteCode: "CH-ECO-UV18", total: 9500, rejectedTotal: 4500 }],
            },
          ],
        });
      }),
    );
    renderApp("/cash/advances?month=2026-12");

    const table = await screen.findByRole("table", { name: "Avances aux personnes" });
    expect(within(table).getByText("Rachid M.")).toBeTruthy();
    expect(within(table).getAllByText(/9\s500,00\sDZD/).length).toBeGreaterThan(0);
    expect(within(table).getAllByText(/4\s500,00\sDZD/).length).toBeGreaterThan(0);
    expect(urls[0]?.searchParams.get("month")).toBe("2026-12");
  });
});

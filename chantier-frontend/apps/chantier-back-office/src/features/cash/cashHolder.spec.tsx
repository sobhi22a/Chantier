import { screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { http, HttpResponse } from "msw";

import {
  BOX_K2_ID,
  CHEF2_ID,
  FUNDING_ALM002_ID,
  apiUrl,
  makeCashBox,
  makeCashBoxDetail,
  makeCashBoxK2,
  makeCashExpense,
  makeCashTransfer,
  problem,
  server,
  setupMockServer,
} from "@chantier-frontend/testing";

import { mockCashReads } from "../../testing/cashMocks";
import { mockSession, renderApp } from "../../testing/renderApp";

setupMockServer();

const minePath = "/cash/mine";

beforeEach(() => {
  mockSession("ChefChantier", { id: CHEF2_ID });
});

afterEach(() => {
  document.documentElement.removeAttribute("lang");
  document.documentElement.removeAttribute("dir");
});

const dialogOf = (name: string) => screen.findByRole("dialog", { name });

describe("Mes caisses (US-CAI-007)", () => {
  it("montre une pastille par caisse (code du chantier et solde) et le total de mes caisses (CA-CAI-007.9)", async () => {
    mockCashReads();
    const user = userEvent.setup();
    renderApp(minePath);

    const pills = await screen.findByRole("group", { name: "Mes caisses par chantier" });
    const buttons = within(pills).getAllByRole("button");
    expect(buttons.map((button) => button.textContent)).toEqual([expect.stringMatching(/CH-ECO-UV18.*192\s499,50\sDZD/), expect.stringMatching(/CH-LOG-OL40.*56\s249,75\sDZD/)]);
    // 192 499,50 + 56 249,75 : valeur du serveur ; une information, jamais une caisse où dépenser.
    expect(screen.getByText(/Total de mes caisses :/).textContent).toMatch(/248\s749,25\sDZD/);
    expect(buttons[0]?.getAttribute("aria-pressed")).toBe("true");

    // La caisse choisie s'affiche, puis l'autre en un geste.
    expect(await screen.findByRole("region", { name: "Chiffres de la caisse CH-ECO-UV18" })).toBeTruthy();
    await user.click(buttons[1] as HTMLElement);
    expect(await screen.findByRole("region", { name: "Chiffres de la caisse CH-LOG-OL40" })).toBeTruthy();
  });

  it("n'affiche pas de total avec une seule caisse", async () => {
    mockCashReads({ mine: [makeCashBox()] });
    renderApp(minePath);
    await screen.findByRole("region", { name: "Chiffres de la caisse CH-ECO-UV18" });
    expect(screen.queryByText(/Total de mes caisses/)).toBeNull();
  });

  it("dit en toutes lettres qu'un solde négatif est à rembourser, jamais le seul signe moins (CA-CAI-007.2)", async () => {
    mockCashReads({ mine: [makeCashBox({ balance: -1000, available: -1000, marks: ["Negative", "Overdraft"] })] });
    renderApp(minePath);
    expect(await screen.findByText(/−1\s000,00\sDZD\s: à vous rembourser \(à vérifier\)\./)).toBeTruthy();
    expect(screen.getAllByText("Négatif").length).toBeGreaterThan(0);
  });

  it("met en tête les alimentations à confirmer, les dépenses à compléter et les rejetées avec leur motif (CA-CAI-007.1)", async () => {
    mockCashReads({
      mine: [makeCashBox({ pendingFundingAmount: 50000 })],
      details: [
        makeCashBoxDetail({
          cashBox: makeCashBox({ pendingFundingAmount: 50000 }),
          pendingTransfers: [makeCashTransfer()],
          expensesToComplete: [makeCashExpense({ id: "x1", number: "DEC-005", status: "NeedsInfo", review: { reasonCode: null, note: "Photo illisible", byName: "Direction D.", at: "2026-11-28T10:00:00Z" } })],
          recentlyRejected: [makeCashExpense({ id: "x2", number: "DEC-003", amount: 8000, status: "Rejected", review: { reasonCode: "Unjustified", note: null, byName: "Direction D.", at: "2026-11-29T10:00:00Z" } })],
        }),
      ],
    });
    renderApp(minePath);

    const pending = await screen.findByRole("region", { name: "Remises à traiter" });
    expect(within(pending).getByRole("button", { name: "J'ai reçu" })).toBeTruthy();
    const toComplete = screen.getByRole("region", { name: "Dépenses à compléter" });
    expect(within(toComplete).getByText("DEC-005")).toBeTruthy();
    expect(within(toComplete).getByText("Photo illisible")).toBeTruthy();
    expect(within(toComplete).getByText("À compléter")).toBeTruthy();
    const rejected = screen.getByRole("region", { name: "Dépenses rejetées récemment" });
    expect(within(rejected).getByText(/Non justifiée/)).toBeTruthy();
    expect(within(rejected).getByText("Rejetée")).toBeTruthy();
  });

  it("ne propose ni dépense ni pastille sans caisse ouverte : « Aucune caisse ouverte. » (CA-CAI-003.10)", async () => {
    mockCashReads({ mine: [] });
    renderApp(minePath);
    expect(await screen.findByText("Aucune caisse ouverte.")).toBeTruthy();
    expect(screen.queryByRole("button", { name: "+ Dépense" })).toBeNull();
  });

  it("garde les caisses clôturées en lecture seule quand on les demande (CA-CAI-007.5)", async () => {
    const calls = mockCashReads({ mine: [makeCashBox({ status: "Closed", closedAt: "2026-12-01T10:00:00Z" })] });
    const user = userEvent.setup();
    renderApp(minePath);

    await screen.findByRole("region", { name: "Chiffres de la caisse CH-ECO-UV18" });
    expect(calls.mine[0]?.searchParams.get("includeClosed")).toBeNull();
    await user.click(screen.getByRole("checkbox", { name: "Afficher aussi mes caisses clôturées" }));
    await waitFor(() => expect(calls.mine.at(-1)?.searchParams.get("includeClosed")).toBe("true"));
    expect(await screen.findByText("Cette caisse est clôturée : lecture seule.")).toBeTruthy();
    expect(screen.queryByRole("button", { name: "+ Dépense" })).toBeNull();
    expect(screen.queryByRole("button", { name: "Avance ouvrier" })).toBeNull();
  });

  it("n'ouvre « Mes caisses » qu'à un titulaire : la direction n'y a pas accès et n'y saisit pas de dépense (CA-CAI-003.10)", async () => {
    mockSession("Direction");
    mockCashReads();
    renderApp(minePath);
    expect(await screen.findByText("Accès non autorisé")).toBeTruthy();
  });

  it("n'offre ni alimentation, ni seuil au titulaire : il saisit et confirme, la direction alimente (CA-CAI-002.9)", async () => {
    mockCashReads();
    renderApp(minePath);
    expect(await screen.findByRole("button", { name: "+ Dépense" })).toBeTruthy();
    expect(screen.getByRole("button", { name: "Avance ouvrier" })).toBeTruthy();
    expect(screen.queryByRole("button", { name: "Alimenter" })).toBeNull();
    expect(screen.queryByRole("button", { name: "Seuil « solde bas »" })).toBeNull();
  });

  it("la caisse d'un collègue est « introuvable » (CA-CAI-007.4)", async () => {
    mockCashReads();
    server.use(http.get(apiUrl("/cash-boxes/:boxId"), () => problem(404, "INTROUVABLE")));
    renderApp(`/cash/boxes/${BOX_K2_ID}`);
    expect(await screen.findByText("Élément introuvable.")).toBeTruthy();
  });
});

describe("Confirmer ou contester une alimentation (US-CAI-002)", () => {
  const withPending = () => {
    const box = makeCashBox({ pendingFundingAmount: 50000, marks: ["PendingConfirmation"] });
    return { mine: [box], details: [makeCashBoxDetail({ cashBox: box, pendingTransfers: [makeCashTransfer()] })] };
  };

  it("« J'ai reçu » : montant et chantier en grand avec « Remis par », puis confirmation en deux gestes (CA-CAI-002.2)", async () => {
    mockCashReads(withPending());
    let confirms = 0;
    server.use(
      http.post(apiUrl("/cash-boxes/:boxId/fundings/:fundingId/confirm"), ({ params }) => {
        confirms += 1;
        expect(params["fundingId"]).toBe(FUNDING_ALM002_ID);
        return HttpResponse.json({ transfer: makeCashTransfer({ status: "Confirmed" }), cashBox: makeCashBox({ balance: 242499.5 }) });
      }),
    );
    const user = userEvent.setup();
    renderApp(minePath);

    await user.click(await screen.findByRole("button", { name: "J'ai reçu" }));
    const dialog = await dialogOf("Confirmer la réception");
    expect(within(dialog).getByText(/50\s000,00\sDZD/)).toBeTruthy();
    expect(within(dialog).getByText("CH-ECO-UV18 · École UV18")).toBeTruthy();
    expect(within(dialog).getByText("Remis par Direction D. le 29/11/2026")).toBeTruthy();
    expect(confirms).toBe(0);
    await user.click(within(dialog).getByRole("button", { name: "Confirmer : j'ai reçu ce montant" }));

    expect(await screen.findByText(/ALM-002 confirmée : 50\s000,00\sDZD ajoutés à la caisse\./)).toBeTruthy();
    expect(confirms).toBe(1);
  });

  it("« Contester » exige un motif ; « Montant différent » exige le montant reçu, « Autre » une remarque (CA-CAI-002.3)", async () => {
    mockCashReads(withPending());
    const bodies: Record<string, unknown>[] = [];
    server.use(
      http.post(apiUrl("/cash-boxes/:boxId/fundings/:fundingId/dispute"), async ({ request }) => {
        bodies.push((await request.json()) as Record<string, unknown>);
        return HttpResponse.json({ transfer: makeCashTransfer({ status: "Disputed" }), cashBox: makeCashBox() });
      }),
    );
    const user = userEvent.setup();
    renderApp(minePath);

    await user.click(await screen.findByRole("button", { name: "Contester" }));
    const dialog = await dialogOf("Contester ALM-002");
    await user.click(within(dialog).getByRole("button", { name: "Contester" }));
    expect(await within(dialog).findByText("Choisissez un motif.")).toBeTruthy();

    await user.click(within(dialog).getAllByRole("textbox", { name: /^Motif/ })[0] as HTMLElement);
    await user.click(await screen.findByRole("option", { name: "Autre" }));
    await user.click(within(dialog).getByRole("button", { name: "Contester" }));
    expect(await within(dialog).findByText("Précisez-le dans la remarque.")).toBeTruthy();

    await user.click(within(dialog).getAllByRole("textbox", { name: /^Motif/ })[0] as HTMLElement);
    await user.click(await screen.findByRole("option", { name: "Montant différent" }));
    await user.click(within(dialog).getByRole("button", { name: "Contester" }));
    expect(await within(dialog).findByText("Saisissez le montant réellement reçu.")).toBeTruthy();
    expect(bodies).toHaveLength(0);

    await user.type(within(dialog).getByRole("textbox", { name: /^Montant réellement reçu/ }), "45000");
    await user.click(within(dialog).getByRole("button", { name: "Contester" }));
    expect(await screen.findByText(/ALM-002 contestée/)).toBeTruthy();
    expect(bodies[0]).toEqual({ reasonCode: "WrongAmount", reasonNote: null, receivedAmount: 45000 });
  });

  it("affiche l'erreur du serveur quand la confirmation est refusée (alimentation annulée entre-temps)", async () => {
    mockCashReads(withPending());
    server.use(http.post(apiUrl("/cash-boxes/:boxId/fundings/:fundingId/confirm"), () => problem(422, "TRANSITION_INTERDITE")));
    const user = userEvent.setup();
    renderApp(minePath);

    await user.click(await screen.findByRole("button", { name: "J'ai reçu" }));
    const dialog = await dialogOf("Confirmer la réception");
    await user.click(within(dialog).getByRole("button", { name: "Confirmer : j'ai reçu ce montant" }));
    expect(await screen.findByText("Ce changement de statut n'est pas autorisé.")).toBeTruthy();
  });
});

describe("Arabe (RTL) : Mes caisses", () => {
  it("affiche mes caisses en arabe : pastilles, total, actions et alimentation à confirmer, montants de gauche à droite", async () => {
    mockSession("ChefChantier", { id: CHEF2_ID, language: "ar" });
    const box = makeCashBox({ pendingFundingAmount: 50000 });
    mockCashReads({ mine: [box, makeCashBoxK2()], details: [makeCashBoxDetail({ cashBox: box, pendingTransfers: [makeCashTransfer()] }), makeCashBoxDetail({ cashBox: makeCashBoxK2() })] });
    renderApp(minePath, "ar");

    expect(await screen.findByRole("heading", { level: 1, name: "صناديقي" })).toBeTruthy();
    expect(document.documentElement.dir).toBe("rtl");
    expect(await screen.findByRole("button", { name: "+ مصروف" })).toBeTruthy();
    expect(screen.getByRole("button", { name: "تسبيق للعامل" })).toBeTruthy();
    expect(screen.getByText(/مجموع صناديقي/).textContent).toMatch(/248\s749,25\sDZD/);
    const pending = await screen.findByRole("region", { name: "تسليمات بانتظار المعالجة" });
    expect(within(pending).getByRole("button", { name: "استلمت المبلغ" })).toBeTruthy();
    expect(within(pending).getByRole("button", { name: "اعتراض" })).toBeTruthy();
    const ltr = [...pending.querySelectorAll('bdi[dir="ltr"]')].map((node) => node.textContent);
    expect(ltr.some((text) => /50\s000,00\sDZD/.test(text ?? ""))).toBe(true);
    expect(ltr).toContain("CH-ECO-UV18 / ALM-002");
  });

  it("confirme la réception en arabe : montant, chantier et « سلّمه » lisibles", async () => {
    mockSession("ChefChantier", { id: CHEF2_ID, language: "ar" });
    const box = makeCashBox({ pendingFundingAmount: 50000 });
    mockCashReads({ mine: [box], details: [makeCashBoxDetail({ cashBox: box, pendingTransfers: [makeCashTransfer()] })] });
    const user = userEvent.setup();
    renderApp(minePath, "ar");

    await user.click(await screen.findByRole("button", { name: "استلمت المبلغ" }));
    const dialog = await dialogOf("تأكيد الاستلام");
    expect(within(dialog).getByText(/سلّمه/)).toBeTruthy();
    expect(within(dialog).getByRole("button", { name: "تأكيد: استلمت هذا المبلغ" })).toBeTruthy();
  });
});

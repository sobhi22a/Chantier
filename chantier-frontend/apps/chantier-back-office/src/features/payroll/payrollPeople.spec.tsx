import { screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { http, HttpResponse } from "msw";

import { apiUrl, setupMockServer } from "@chantier-frontend/testing";

import { mockSession, renderApp } from "../../testing/renderApp";

const server = setupMockServer();

const USER_ID = "00000000-0000-7000-8000-000000000f01";

const SLIP = {
  id: "00000000-0000-7000-8000-000000000f02",
  tierId: USER_ID,
  fullName: "Compte Fictif",
  month: "2026-10",
  mode: "Monthly",
  baseSalary: 60000,
  absenceDays: 0,
  absenceAmount: 0,
  taskAmount: 0,
  bonus: 0,
  deduction: 0,
  netAmount: 60000,
  note: null,
  isPaid: false,
  paidOn: null,
  paidByName: null,
  lines: [],
  version: "AAAAAAAAB9E=",
  createdAt: "2026-11-01T08:00:00Z",
  createdByName: "Admin Fictif",
  updatedAt: null,
  updatedByName: null,
};

const MONTH = {
  month: "2026-10",
  total: 60000,
  paid: 0,
  remaining: 60000,
  unpaidCount: 1,
  rows: [
    {
      tierId: USER_ID,
      kind: "User",
      fullName: "Compte Fictif",
      isActive: true,
      mode: "Monthly",
      monthlySalary: 60000,
      pendingTaskCount: 0,
      pendingAmount: 0,
      missingRateCount: 0,
      cashAdvanceAmount: 8500,
      attendanceAbsenceDays: 0,
      payslip: SLIP,
    },
  ],
};

describe("paie : utilisateurs, fichiers et prix par unité", () => {
  afterEach(() => vi.restoreAllMocks());

  it("filtre sur les utilisateurs et télécharge le classeur du même filtre", async () => {
    mockSession("Admin");
    const kinds: (string | null)[] = [];
    let exported: string | undefined;
    server.use(
      http.get(apiUrl("/payroll"), ({ request }) => {
        kinds.push(new URL(request.url).searchParams.get("kind"));
        return HttpResponse.json(MONTH);
      }),
      http.get(apiUrl("/payroll/export"), ({ request }) => {
        exported = new URL(request.url).search;
        return new HttpResponse(new Uint8Array([80, 75]), {
          headers: { "Content-Type": "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" },
        });
      }),
    );
    URL.createObjectURL = vi.fn(() => "blob:paie");
    URL.revokeObjectURL = vi.fn();
    const click = vi.spyOn(HTMLAnchorElement.prototype, "click").mockImplementation(() => undefined);
    const user = userEvent.setup();
    renderApp("/team/payroll?month=2026-10&people=User");

    expect(await screen.findByText("Utilisateur")).toBeTruthy();
    expect(kinds).toContain("User");

    await user.click(screen.getByRole("button", { name: "Excel du mois" }));
    await waitFor(() => expect(click).toHaveBeenCalled());
    expect(exported).toBe("?month=2026-10&kind=User");
    expect(URL.revokeObjectURL).toHaveBeenCalledWith("blob:paie");
  });

  it("montre les avances payées par les caisses dans la liste de paie", async () => {
    mockSession("Admin");
    server.use(http.get(apiUrl("/payroll"), () => HttpResponse.json(MONTH)));
    renderApp("/team/payroll?month=2026-10");

    expect(await screen.findByRole("columnheader", { name: "Avances caisse" })).toBeTruthy();
    const row = (await screen.findByText("Compte Fictif")).closest("tr")!;
    expect(within(row).getByText(/8\s?500/)).toBeTruthy();
  });

  it("imprime la fiche en PDF avec son détail", async () => {
    mockSession("Admin");
    server.use(http.get(apiUrl("/payroll"), () => HttpResponse.json(MONTH)));
    const print = vi.fn();
    window.print = print;
    const user = userEvent.setup();
    renderApp("/team/payroll?month=2026-10");

    await user.click(await screen.findByRole("button", { name: "PDF — Compte Fictif" }));

    await waitFor(() => expect(print).toHaveBeenCalled());
    const sheet = document.querySelector<HTMLElement>(".print-sheet")!;
    expect(within(sheet).getByText("Fiche de paie — 10/2026")).toBeTruthy();
    expect(document.title).toBe("paie-2026-10-Compte Fictif");

    window.dispatchEvent(new Event("afterprint"));
    await waitFor(() => expect(document.querySelector(".print-sheet")).toBeNull());
  });

  it("ajoute le prix par défaut d'une unité", async () => {
    mockSession("Admin");
    let sent: unknown;
    server.use(
      http.get(apiUrl("/payroll/unit-rates"), () =>
        HttpResponse.json({ items: [{ id: USER_ID, unit: "m2", unitPrice: 350, version: "AAAAAAAAB9E=" }] }),
      ),
      http.post(apiUrl("/payroll/unit-rates"), async ({ request }) => {
        sent = await request.json();
        return HttpResponse.json({ id: SLIP.id, unit: "ml", unitPrice: 150.5, version: "AAAAAAAAB9I=" }, { status: 201 });
      }),
    );
    const user = userEvent.setup();
    renderApp("/team/unit-prices");

    await user.click(await screen.findByRole("button", { name: "Ajouter un prix" }));
    const dialog = await screen.findByRole("dialog");
    await user.click(within(dialog).getByRole("textbox", { name: /Unité/ }));
    await user.click(await screen.findByRole("option", { name: /linéaire/i }));
    await user.type(within(dialog).getByRole("textbox", { name: /Prix d’une unité/ }), "150,5");
    await user.click(within(dialog).getByRole("button", { name: "Créer" }));

    await waitFor(() => expect(sent).toEqual({ unit: "ml", unitPrice: 150.5 }));
  });
});

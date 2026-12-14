import { screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { http, HttpResponse } from "msw";

import { apiUrl, setupMockServer } from "@chantier-frontend/testing";

import { mockSession, renderApp } from "../../testing/renderApp";

const server = setupMockServer();

const TIER_ID = "00000000-0000-7000-8000-000000000c02";
const TRADE_ID = "00000000-0000-7000-8000-000000000c03";
const SLIP_ID = "00000000-0000-7000-8000-000000000d01";

const SLIP = {
  id: SLIP_ID,
  tierId: TIER_ID,
  fullName: "Ouvrier Fictif",
  month: "2026-10",
  mode: "PerTask",
  baseSalary: 0,
  absenceDays: 0,
  absenceAmount: 0,
  taskAmount: 17001.68,
  bonus: 0,
  deduction: 0,
  netAmount: 17001.68,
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

const month = (payslip: unknown) => ({
  month: "2026-10",
  total: payslip ? 17001.68 : 0,
  paid: 0,
  remaining: payslip ? 17001.68 : 0,
  unpaidCount: payslip ? 1 : 0,
  rows: [
    {
      kind: "Worker",
      tierId: TIER_ID,
      fullName: "Ouvrier Fictif",
      isActive: true,
      mode: "PerTask",
      monthlySalary: null,
      pendingTaskCount: payslip ? 0 : 1,
      pendingAmount: payslip ? 0 : 17001.68,
      missingRateCount: 0,
      cashAdvanceAmount: 0,
      attendanceAbsenceDays: 0,
      payslip,
    },
  ],
});

const TASK_ID = "00000000-0000-7000-8000-000000000c04";

const TASK = {
  taskId: TASK_ID,
  taskNumber: "T-001",
  siteId: "00000000-0000-7000-8000-000000000a01",
  siteName: "École Fictive",
  zone: { id: "00000000-0000-7000-8000-000000000b01", block: "RDC", elevation: null, roomType: "Classroom", roomNumber: 1, roomLabel: null, area: 48.5 },
  tradeId: TRADE_ID,
  tradeNameFr: "Maçon",
  tradeNameAr: null,
  quantity: { value: 48.5, unit: "m2" },
  status: "InProgress",
  progress: 60,
  completedOn: null,
  paidPercent: 20,
  isPaid: false,
  otherPercent: 20,
  suggestedUnitPrice: 350,
  onPayslip: null,
  history: [
    { payslipId: SLIP_ID, month: "2026-09", progress: 30, percent: 20, unitPrice: 350, amount: 3395, paidOn: "2026-10-01", paidByName: "Admin Fictif" },
  ],
};

beforeEach(() => {
  server.use(
    http.get(apiUrl("/trades"), () => HttpResponse.json({ items: [{ id: TRADE_ID, nameFr: "Maçon", nameAr: "بنّاء", isActive: true }] })),
    http.get(apiUrl("/payroll/workers/:tierId/tasks"), () =>
      HttpResponse.json({ tierId: TIER_ID, month: "2026-10", slipVersion: null, slipIsPaid: false, items: [TASK] }),
    ),
  );
});

describe("paie des ouvriers", () => {
  it("paie la fiche avec la version lue et la date du paiement", async () => {
    mockSession("Admin");
    let sent: unknown;
    server.use(
      http.get(apiUrl("/payroll"), () => HttpResponse.json(month(SLIP))),
      http.post(apiUrl("/payroll/payslips/:payslipId/pay"), async ({ request }) => {
        sent = await request.json();
        return HttpResponse.json({ ...SLIP, isPaid: true, paidOn: "2026-11-01" });
      }),
    );
    const user = userEvent.setup();
    renderApp("/team/payroll?month=2026-10");

    await user.click(await screen.findByRole("button", { name: "Payer — Ouvrier Fictif" }));
    await user.click(within(await screen.findByRole("dialog")).getByRole("button", { name: "Marquer payée" }));

    await waitFor(() => expect(sent).toBeTruthy());
    expect(sent).toMatchObject({ version: SLIP.version });
  });

  it("règle un prix par métier pour une personne payée à la tâche", async () => {
    mockSession("Admin");
    let sent: unknown;
    server.use(
      http.get(apiUrl("/payroll"), () => HttpResponse.json(month(null))),
      http.get(apiUrl("/payroll/workers/:tierId"), () =>
        HttpResponse.json({
          tierId: TIER_ID,
          fullName: "Ouvrier Fictif",
          mode: "PerTask",
          monthlySalary: null,
          taskPayFrom: "2026-10-01",
          rates: [],
          missingRates: [{ tradeId: TRADE_ID, tradeNameFr: "Maçon", tradeNameAr: null, unit: "m2" }],
          version: "AAAAAAAAB9E=",
        }),
      ),
      http.put(apiUrl("/payroll/workers/:tierId"), async ({ request }) => {
        sent = await request.json();
        return HttpResponse.json({ tierId: TIER_ID, fullName: "Ouvrier Fictif", mode: "PerTask", monthlySalary: null, taskPayFrom: "2026-10-01", rates: [], missingRates: [], version: "AAAAAAAAB9I=" });
      }),
    );
    const user = userEvent.setup();
    renderApp("/team/payroll?month=2026-10");

    await user.click(await screen.findByRole("button", { name: "Régler la paie — Ouvrier Fictif" }));
    const dialog = await screen.findByRole("dialog");
    await user.type(await within(dialog).findByRole("textbox", { name: "Prix (DZD) 1" }), "350,50");
    await user.click(within(dialog).getByRole("button", { name: "Enregistrer" }));

    await waitFor(() => expect(sent).toBeTruthy());
    expect(sent).toMatchObject({ mode: "PerTask", taskPayFrom: "2026-10-01", rates: [{ tradeId: TRADE_ID, unit: "m2", unitPrice: 350.5 }] });
  });

  it("met une tâche sur la fiche avec son prix, son avancement et la part à payer", async () => {
    mockSession("Admin");
    let sent: unknown;
    const settings = {
      tierId: TIER_ID,
      fullName: "Ouvrier Fictif",
      mode: "PerTask",
      monthlySalary: null,
      taskPayFrom: "2026-10-01",
      rates: [],
      missingRates: [],
      version: "AAAAAAAAB9E=",
    };
    server.use(
      http.get(apiUrl("/payroll"), () => HttpResponse.json(month(null))),
      http.get(apiUrl("/payroll/workers/:tierId"), () => HttpResponse.json(settings)),
      http.put(apiUrl("/payroll/workers/:tierId"), async ({ request }) => {
        sent = await request.json();
        return HttpResponse.json(settings);
      }),
    );
    const user = userEvent.setup();
    renderApp("/team/payroll?month=2026-10");

    await user.click(await screen.findByRole("button", { name: "Régler la paie — Ouvrier Fictif" }));
    const dialog = await screen.findByRole("dialog");
    expect(await within(dialog).findByText("Payée à 20 %")).toBeTruthy();
    expect(within(dialog).getByText(/09\/2026 : 20 %/)).toBeTruthy();
    await user.click(within(dialog).getByRole("checkbox", { name: "Payer T-001" }));

    const progress = within(dialog).getByRole("textbox", { name: "Avancement (%) — T-001" });
    await user.clear(progress);
    await user.type(progress, "80");
    const percent = within(dialog).getByRole("textbox", { name: "Salaire à payer (%) — T-001" });
    expect((percent as HTMLInputElement).value).toBe("60");
    await user.clear(percent);
    await user.type(percent, "90");
    await user.click(within(dialog).getByRole("button", { name: "Enregistrer" }));
    expect(await within(dialog).findByText("De 1 à 60 % (selon l’avancement).")).toBeTruthy();
    expect(sent).toBeUndefined();

    await user.clear(percent);
    await user.type(percent, "50");
    await user.click(within(dialog).getByRole("button", { name: "Enregistrer" }));

    await waitFor(() => expect(sent).toBeTruthy());
    expect(sent).toMatchObject({
      mode: "PerTask",
      payment: { month: "2026-10", slipVersion: null, tasks: [{ taskId: TASK_ID, unitPrice: 350, progress: 80, percent: 50 }] },
    });
  });

  it("ne s'ouvre pas à un chef de chantier", async () => {
    mockSession("ChefChantier");
    renderApp("/team/payroll");

    expect(await screen.findByRole("heading", { name: /accès/i })).toBeTruthy();
  });
});

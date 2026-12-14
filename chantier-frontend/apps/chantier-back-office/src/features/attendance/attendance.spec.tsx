import { screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { http, HttpResponse } from "msw";

import { apiUrl, setupMockServer } from "@chantier-frontend/testing";

import { mockSession, renderApp } from "../../testing/renderApp";

const server = setupMockServer();

const WORKER_ID = "00000000-0000-7000-8000-000000000a01";

const MONTH = {
  month: "2026-10",
  today: "2026-12-14",
  rows: [
    {
      tierId: WORKER_ID,
      kind: "Worker",
      fullName: "Ouvrier Fictif",
      isActive: true,
      absenceDays: 0,
      lateCount: 0,
      marks: [],
    },
  ],
};

describe("pointage mensuel", () => {
  it("signale l'absence d'une personne à la date touchée", async () => {
    mockSession("Admin");
    let sent: { url: string; body: unknown } | undefined;
    server.use(
      http.get(apiUrl("/attendance"), () => HttpResponse.json(MONTH)),
      http.put(apiUrl(`/attendance/${WORKER_ID}/2026-10-05`), async ({ request }) => {
        sent = { url: request.url, body: await request.json() };
        return HttpResponse.json({ date: "2026-10-05", type: "Absent", note: null, recordedByName: null, recordedAt: "2026-10-05T08:00:00Z" });
      }),
    );
    const user = userEvent.setup();
    renderApp("/team/attendance?month=2026-10");

    await user.click(await screen.findByRole("button", { name: "Ouvrier Fictif, 05/10/2026 : présent" }));
    const dialog = await screen.findByRole("dialog");
    await user.click(within(dialog).getByRole("button", { name: "Enregistrer" }));

    await waitFor(() => expect(sent?.body).toEqual({ type: "Absent", note: null }));
  });
});

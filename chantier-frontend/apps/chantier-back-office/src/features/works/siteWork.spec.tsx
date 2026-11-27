import { screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { http, HttpResponse } from "msw";

import { apiUrl, makeSite, makeZone, setupMockServer, SITE_UV18_ID } from "@chantier-frontend/testing";

import { mockSession, renderApp } from "../../testing/renderApp";

const server = setupMockServer();

const TIER_ID = "00000000-0000-7000-8000-000000000c02";
const TRADE_ID = "00000000-0000-7000-8000-000000000c03";
const OTHER_TIER_ID = "00000000-0000-7000-8000-000000000c04";
const TASK_ID = "00000000-0000-7000-8000-000000000c05";
const ZONE_A = makeZone({ id: "00000000-0000-7000-8000-0000000000b1", block: "RDC", elevation: null, roomNumber: 1, area: 48.5 });
const ZONE_B = makeZone({ id: "00000000-0000-7000-8000-0000000000b2", block: "RDC", elevation: null, roomNumber: 2, area: 50 });

beforeEach(() => {
  server.use(
    http.get(apiUrl("/sites/:siteId"), () => HttpResponse.json(makeSite())),
    http.get(apiUrl("/sites/:siteId/zones"), () => HttpResponse.json({ items: [ZONE_A, ZONE_B], nextCursor: null })),
    http.get(apiUrl("/sites/:siteId/tasks"), () => HttpResponse.json({ items: [], page: 1, pageSize: 50, totalCount: 0 })),
    http.get(apiUrl("/tiers"), () =>
      HttpResponse.json({
        items: [
          {
            id: OTHER_TIER_ID,
            fullName: "Peintre Fictif",
            trades: [{ tradeId: TRADE_ID, nameFr: "Maçon", nameAr: "بنّاء" }],
            isActive: true,
          },
        ],
        page: 1,
        pageSize: 50,
        totalCount: 1,
      }),
    ),
    http.get(apiUrl("/sites/:siteId/tiers"), () =>
      HttpResponse.json({
        items: [
          {
            tierId: TIER_ID,
            fullName: "Ouvrier Fictif",
            trades: [{ tradeId: TRADE_ID, nameFr: "Maçon", nameAr: "بنّاء" }],
            isActive: true,
            assignedAt: "2026-11-26T08:00:00Z",
          },
        ],
      }),
    ),
  );
});

describe("travaux d'un chantier", () => {
  it("propose la superficie de la zone comme quantité et l'envoie avec l'ouvrier et son métier", async () => {
    mockSession("ChefChantier");
    let sent: unknown;
    server.use(
      http.post(apiUrl("/sites/:siteId/tasks"), async ({ request }) => {
        sent = await request.json();
        return HttpResponse.json({ items: [] });
      }),
    );
    const user = userEvent.setup();
    renderApp(`/sites/${SITE_UV18_ID}/work?zone=${ZONE_A.id}`);

    await user.click(await screen.findByRole("button", { name: "Nouvelle tâche" }));
    const dialog = await screen.findByRole("dialog");
    await user.click(within(dialog).getAllByLabelText(/^Ouvrier/)[0] as HTMLElement);
    await user.click(await screen.findByRole("option", { name: "Ouvrier Fictif" }));
    expect(await within(dialog).findByDisplayValue("48,5")).toBeTruthy();
    await user.click(within(dialog).getByRole("button", { name: "Créer" }));

    await waitFor(() => expect(sent).toBeTruthy());
    expect(sent).toMatchObject({
      tierId: TIER_ID,
      tradeId: TRADE_ID,
      unit: "m2",
      completedOn: null,
      lines: [{ zoneId: ZONE_A.id, quantity: 48.5 }],
    });
  });

  it("propose les ouvriers de la liste et annonce leur ajout au chantier", async () => {
    mockSession("ChefChantier");
    let sent: unknown;
    server.use(
      http.post(apiUrl("/sites/:siteId/tasks"), async ({ request }) => {
        sent = await request.json();
        return HttpResponse.json({ items: [] });
      }),
    );
    const user = userEvent.setup();
    renderApp(`/sites/${SITE_UV18_ID}/work?zone=${ZONE_A.id}`);

    await user.click(await screen.findByRole("button", { name: "Nouvelle tâche" }));
    const dialog = await screen.findByRole("dialog");
    await user.click(within(dialog).getAllByLabelText(/^Ouvrier/)[0] as HTMLElement);
    await user.click(await screen.findByRole("option", { name: "Peintre Fictif" }));
    expect(await within(dialog).findByText("Cette personne sera ajoutée à ce chantier.")).toBeTruthy();
    await user.click(within(dialog).getByRole("button", { name: "Créer" }));

    await waitFor(() => expect(sent).toBeTruthy());
    expect(sent).toMatchObject({ tierId: OTHER_TIER_ID, tradeId: TRADE_ID });
  });

  it("enregistre le pourcentage d'avancement saisi par le chef de chantier", async () => {
    mockSession("ChefChantier");
    let sent: unknown;
    server.use(
      http.get(apiUrl("/sites/:siteId/tasks"), () =>
        HttpResponse.json({
          items: [
            {
              id: TASK_ID,
              number: "T-001",
              zone: { zoneId: ZONE_A.id, block: "RDC", elevation: null, roomType: null, roomNumber: 1, roomLabel: null, area: 48.5 },
              tierId: TIER_ID,
              workerName: "Ouvrier Fictif",
              tradeId: TRADE_ID,
              tradeNameFr: "Maçon",
              tradeNameAr: null,
              quantity: { value: 48.5, unit: "m2" },
              plannedDate: "2026-11-01",
              completedOn: null,
              status: "InProgress",
              progress: 20,
              inPayslip: false,
              cancelReason: null,
            },
          ],
          page: 1,
          pageSize: 50,
          totalCount: 1,
        }),
      ),
      http.post(apiUrl("/sites/:siteId/tasks/:taskId/progress"), async ({ request }) => {
        sent = await request.json();
        return HttpResponse.json({});
      }),
    );
    const user = userEvent.setup();
    renderApp(`/sites/${SITE_UV18_ID}/work`);

    await user.click(await screen.findByRole("button", { name: "Avancement T-001" }));
    const dialog = await screen.findByRole("dialog");
    await user.click(within(dialog).getByRole("button", { name: "50 %" }));
    await user.click(within(dialog).getByRole("button", { name: "Enregistrer" }));

    await waitFor(() => expect(sent).toEqual({ progress: 50 }));
  });

  it("affiche le travail de chaque ouvrier calculé par le serveur", async () => {
    mockSession("ConducteurTravaux");
    server.use(
      http.get(apiUrl("/sites/:siteId/work-report"), () =>
        HttpResponse.json({
          siteId: SITE_UV18_ID,
          month: null,
          workers: [
            {
              tierId: TIER_ID,
              fullName: "Ouvrier Fictif",
              taskCount: 2,
              zoneCount: 2,
              lines: [
                {
                  tradeId: TRADE_ID,
                  tradeNameFr: "Maçon",
                  tradeNameAr: null,
                  quantity: { value: 98.5, unit: "m2" },
                  acceptedQuantity: { value: 0, unit: "m2" },
                  taskCount: 2,
                  zoneCount: 2,
                },
              ],
              totals: [{ value: 98.5, unit: "m2" }],
            },
          ],
          totals: [{ value: 98.5, unit: "m2" }],
        }),
      ),
    );
    renderApp(`/sites/${SITE_UV18_ID}/work?tab=report&period=all`);

    const section = await screen.findByRole("region", { name: "Ouvrier Fictif" });

    expect(within(section).getByText("Maçon")).toBeTruthy();
    expect(within(section).getAllByText("98,5").length).toBeGreaterThan(0);
  });
});

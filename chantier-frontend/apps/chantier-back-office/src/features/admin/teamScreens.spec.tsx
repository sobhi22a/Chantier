import { screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { http, HttpResponse } from "msw";

import { apiUrl, setupMockServer } from "@chantier-frontend/testing";

import { mockSession, renderApp } from "../../testing/renderApp";

const server = setupMockServer();

const USER = {
  id: "00000000-0000-7000-8000-000000000c01",
  userName: "fictif.chef",
  fullName: "Chef Fictif",
  role: "ChefChantier",
  language: "fr",
  phone: "0550 00 00 31",
  isActive: true,
  deactivatedAt: null,
  mustChangePassword: false,
  version: "v1",
  createdAt: null,
  createdByName: null,
  updatedAt: null,
  updatedByName: null,
};

const TIER = {
  id: "00000000-0000-7000-8000-000000000c02",
  fullName: "Ouvrier Fictif",
  address: null,
  note: null,
  trades: [
    { tradeId: "00000000-0000-7000-8000-000000000c03", nameFr: "Maçon", nameAr: "بنّاء" },
    { tradeId: "00000000-0000-7000-8000-000000000c04", nameFr: "Peintre", nameAr: "دهّان" },
  ],
  isActive: true,
  deactivatedAt: null,
  version: "10",
  createdAt: "2026-11-26T08:00:00Z",
  createdByName: null,
  updatedAt: null,
  updatedByName: null,
};

const page = (items: unknown[]) => HttpResponse.json({ items, page: 1, pageSize: 20, totalCount: items.length });

beforeEach(() => {
  server.use(
    http.get(apiUrl("/users"), () => page([USER])),
    http.get(apiUrl("/roles"), () => HttpResponse.json({ items: [] })),
    http.get(apiUrl("/tiers"), () => page([TIER])),
    http.get(apiUrl("/trades"), () => HttpResponse.json({ items: [] })),
  );
});

describe("comptes et ouvriers", () => {
  it("montre le mot de passe provisoire après une réinitialisation", async () => {
    mockSession("Admin");
    server.use(
      http.post(apiUrl("/users/:userId/reset-password"), () => HttpResponse.json({ user: USER, temporaryPassword: "abcdef2345" })),
    );
    const user = userEvent.setup();
    renderApp("/admin/users");

    await user.click(await screen.findByRole("button", { name: "Nouveau mot de passe pour Chef Fictif" }));
    await user.click(await screen.findByRole("button", { name: "Confirmer" }));

    expect(await screen.findByText("abcdef2345")).toBeTruthy();
    await user.click(screen.getByRole("button", { name: "J’ai noté le mot de passe" }));
    await waitFor(() => expect(screen.queryByText("abcdef2345")).toBeNull());
  });

  it("refuse la page des comptes à un chef de chantier", async () => {
    mockSession("ChefChantier");
    const { router } = renderApp("/admin/users");

    await waitFor(() => expect(router.state.location.pathname).toBe("/unauthorized"));
  });

  it("liste les ouvriers avec tous leurs métiers", async () => {
    mockSession("ChefChantier");
    renderApp("/team/workers");

    const row = (await screen.findByText("Ouvrier Fictif")).closest("tr") as HTMLElement;

    expect(within(row).getByText("Maçon")).toBeTruthy();
    expect(within(row).getByText("Peintre")).toBeTruthy();
  });
});

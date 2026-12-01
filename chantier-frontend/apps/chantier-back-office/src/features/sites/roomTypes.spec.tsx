import { screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { http, HttpResponse } from "msw";

import { apiUrl, setupMockServer } from "@chantier-frontend/testing";

import { mockSession, renderApp } from "../../testing/renderApp";

const server = setupMockServer();

const type = (changes: Record<string, unknown> = {}) => ({
  id: "00000000-0000-7000-8000-000000000e01",
  code: "Classroom",
  nameFr: "Classe",
  nameAr: "قسم",
  isSystem: true,
  isActive: true,
  version: "AAAAAAAAB9E=",
  ...changes,
});

const LAB = type({ id: "00000000-0000-7000-8000-000000000e02", code: "Laboratoire", nameFr: "Laboratoire", nameAr: null, isSystem: false });

describe("types de local", () => {
  it("ajoute un type et ne propose la suppression que pour les types ajoutés", async () => {
    mockSession("ConducteurTravaux");
    let sent: unknown;
    server.use(
      http.get(apiUrl("/room-types"), () => HttpResponse.json({ items: [type(), LAB] })),
      http.post(apiUrl("/room-types"), async ({ request }) => {
        sent = await request.json();
        return HttpResponse.json(LAB, { status: 201 });
      }),
    );
    const user = userEvent.setup();
    renderApp("/room-types");

    expect(await screen.findByRole("button", { name: "Supprimer Laboratoire" })).toBeTruthy();
    expect(screen.queryByRole("button", { name: "Supprimer Classe" })).toBeNull();

    await user.click(screen.getByRole("button", { name: "Nouveau type" }));
    const dialog = await screen.findByRole("dialog");
    await user.type(within(dialog).getByRole("textbox", { name: /Nom en français/ }), "Atelier");
    await user.click(within(dialog).getByRole("button", { name: "Créer" }));

    await waitFor(() => expect(sent).toEqual({ nameFr: "Atelier", nameAr: null }));
  });

  it("n'est pas proposé au menu d'un chef de chantier", async () => {
    mockSession("ChefChantier");
    renderApp("/room-types");

    expect(await screen.findByRole("navigation", { name: "Menu principal" })).toBeTruthy();
    expect(screen.queryByRole("link", { name: "Types de local" })).toBeNull();
    expect(screen.queryByRole("button", { name: "Nouveau type" })).toBeNull();
  });
});

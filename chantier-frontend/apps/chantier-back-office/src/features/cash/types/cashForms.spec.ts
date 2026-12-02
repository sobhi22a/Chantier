import { todayDateOnly } from "@chantier-frontend/i18n";
import { makeCashCategories, CATEGORY_ADVANCE_ID, CATEGORY_MATERIALS_ID, CATEGORY_MISC_ID } from "@chantier-frontend/testing";

import { emptyExpenseFormValues, expenseFormSchema, openBoxFormSchema, emptyOpenBoxFormValues, toCreateExpenseRequest } from "./cashForms.zod";
import { dateDaysBefore, parseDinars } from "./cashTypes";

const categories = makeCashCategories();
const schema = expenseFormSchema(categories);
const messages = (values: Parameters<typeof emptyExpenseFormValues>[0]) => {
  const result = schema.safeParse(emptyExpenseFormValues(values));
  return result.success ? [] : result.error.issues.map((issue) => `${issue.path.join(".")}:${issue.message}`);
};
const withSomeFile = new File([new Uint8Array([1])], "recu.jpg", { type: "image/jpeg" });

describe("Montant en dinars (CA-CAI-003.3, 003.5)", () => {
  it("lit la virgule et le point, avec espaces, jusqu'à deux décimales", () => {
    expect(parseDinars("12500,50")).toBe(12500.5);
    expect(parseDinars("12500.50")).toBe(12500.5);
    expect(parseDinars("12 500,5")).toBe(12500.5);
    expect(parseDinars("5000")).toBe(5000);
  });

  it("refuse vide, 0, négatif, trois décimales, texte et montant démesuré (jamais d'arrondi silencieux)", () => {
    for (const bad of ["", "0", "0,00", "-5", "100,005", "12,5,3", "abc", "1000000000000"]) expect(parseDinars(bad)).toBeNull();
  });
});

describe("Date d'une dépense (CA-CAI-003.6)", () => {
  it("compte 7 jours en arrière : le 01/12 le 24/11 passe, le 23/11 est signalé", () => {
    expect(dateDaysBefore("2026-12-01", 7)).toBe("2026-11-24");
    expect("2026-11-23" < dateDaysBefore("2026-12-01", 7)).toBe(true);
    expect("2026-11-24" < dateDaysBefore("2026-12-01", 7)).toBe(false);
  });
});

describe("Règles de saisie d'une dépense (US-CAI-003 à 005)", () => {
  const complete = { amount: "45000", categoryId: CATEGORY_MATERIALS_ID, photo: withSomeFile };

  it("accepte montant, catégorie et photo", () => {
    expect(messages(complete)).toEqual([]);
  });

  it("exige un justificatif : photo ou motif « sans reçu » (CA-CAI-004.1)", () => {
    expect(messages({ ...complete, photo: null })).toEqual(["photo:cash:form.photoRequired"]);
    expect(messages({ ...complete, photo: null, proofMode: "reason" })).toEqual(["noProofReasonCode:cash:form.reasonRequired"]);
    expect(messages({ ...complete, photo: null, proofMode: "reason", noProofReasonCode: "ReceiptLost" })).toEqual([]);
  });

  it("« Autre » et la catégorie « Divers » exigent une remarque (CA-CAI-003.5)", () => {
    expect(messages({ ...complete, photo: null, proofMode: "reason", noProofReasonCode: "Other" })).toEqual(["note:cash:form.noteRequired"]);
    expect(messages({ ...complete, categoryId: CATEGORY_MISC_ID })).toEqual(["note:cash:form.noteRequired"]);
    expect(messages({ ...complete, categoryId: CATEGORY_MISC_ID, note: "Fil d'attache" })).toEqual([]);
  });

  it("« Avance ouvrier » exige une personne choisie (CA-CAI-005.2)", () => {
    expect(messages({ ...complete, categoryId: CATEGORY_ADVANCE_ID })).toEqual(["tierId:cash:form.personRequired"]);
    expect(messages({ ...complete, categoryId: CATEGORY_ADVANCE_ID, tierId: "t1" })).toEqual([]);
  });

  it("refuse une date future ou absente, un montant faux et l'absence de catégorie", () => {
    expect(messages({ ...complete, date: "2999-01-01" })).toEqual(["date:cash:form.dateFuture"]);
    expect(messages({ ...complete, date: null })).toEqual(expect.arrayContaining([expect.stringContaining("date:cash:form.dateRequired")]));
    expect(messages({ ...complete, amount: "100,005" })).toEqual(["amount:cash:form.amountInvalid"]);
    expect(messages({ ...complete, amount: "" })).toEqual(["amount:cash:form.amountRequired"]);
    expect(messages({ ...complete, categoryId: "" })).toEqual(["categoryId:cash:form.categoryRequired"]);
  });

  it("n'envoie que ce que le serveur attend : jamais chantier, numéro ni statut ; la personne remplace le texte libre", () => {
    const body = toCreateExpenseRequest(emptyExpenseFormValues({ ...complete, categoryId: CATEGORY_ADVANCE_ID, tierId: "t1", beneficiaryName: "Tapé à la main", date: todayDateOnly() }), categories, "client-1");
    expect(body).toEqual({
      clientId: "client-1",
      amount: 45000,
      date: todayDateOnly(),
      categoryId: CATEGORY_ADVANCE_ID,
      tierId: "t1",
      beneficiaryName: null,
      note: null,
      noProofReasonCode: null,
      withPhoto: true,
    });
  });
});

describe("Ouverture d'une caisse (CA-CAI-001.2)", () => {
  it("exige chef, chantier et montant ; refuse une date future", () => {
    const result = openBoxFormSchema.safeParse(emptyOpenBoxFormValues({ date: "2999-01-01" }));
    expect(result.success).toBe(false);
    const paths = result.success ? [] : result.error.issues.map((issue) => issue.path.join("."));
    expect(paths).toEqual(expect.arrayContaining(["holderUserId", "siteId", "amount", "date"]));
    expect(openBoxFormSchema.safeParse(emptyOpenBoxFormValues({ holderUserId: "h", siteId: "s", amount: "200000" })).success).toBe(true);
  });
});

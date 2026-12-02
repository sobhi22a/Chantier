import { http, HttpResponse } from "msw";

import type {
  CashBoxDetailResponse,
  CashBoxResponse,
  CashEligibleHolder,
  CashExpenseDetailResponse,
  CashHolderResponse,
  CashLedgerLine,
  CashSettingsResponse,
  SiteTierResponse,
} from "@chantier-frontend/api-core";
import {
  BOX_K1_ID,
  EXPENSE_DEC002_ID,
  SITE_OL40_ID,
  SITE_UV18_ID,
  apiUrl,
  makeCashBox,
  makeCashBoxDetail,
  makeCashBoxK2,
  makeCashCategories,
  makeCashExpenseDetail,
  makeCashHolder,
  makeCashLedgerLine,
  makeCashSettings,
  server,
} from "@chantier-frontend/testing";

export interface CashMockOptions {
  holders?: CashHolderResponse[];
  holdersTotalCount?: number;
  /** Détail renvoyé pour chaque caisse (par identifiant) ; défaut : K1 puis K2. */
  details?: CashBoxDetailResponse[];
  mine?: CashBoxResponse[];
  ledger?: CashLedgerLine[];
  ledgerTotalCount?: number;
  expense?: CashExpenseDetailResponse;
  eligible?: CashEligibleHolder[];
  settings?: CashSettingsResponse;
  people?: SiteTierResponse[];
  duplicates?: { expenseId: string; cashBoxId: string; siteCode: string; number: string; amount: number; date: string }[];
  advancesThisMonth?: number | null;
}

export interface CashMockCalls {
  holders: URL[];
  ledger: URL[];
  mine: URL[];
  checks: URL[];
}

const JPEG_BYTES = new Uint8Array([0xff, 0xd8, 0xff, 0xd9]);

/** Lectures communes des écrans de la caisse (ADR 0023 à 0025) ; les écritures se posent test par test avec `server.use`. */
export const mockCashReads = (options: CashMockOptions = {}): CashMockCalls => {
  const calls: CashMockCalls = { holders: [], ledger: [], mine: [], checks: [] };
  const holders = options.holders ?? [makeCashHolder()];
  const boxes = options.mine ?? [makeCashBox(), makeCashBoxK2()];
  const details = options.details ?? boxes.map((box) => makeCashBoxDetail({ cashBox: box }));

  server.use(
    http.get(apiUrl("/cash-holders"), ({ request }) => {
      const url = new URL(request.url);
      calls.holders.push(url);
      const totals = holders.reduce(
        (sum, holder) => ({
          openBoxCount: sum.openBoxCount + holder.openBoxCount,
          receivedAmount: sum.receivedAmount + holder.receivedAmount,
          returnedAmount: sum.returnedAmount + holder.returnedAmount,
          spentAmount: sum.spentAmount + holder.spentAmount,
          balance: sum.balance + holder.balance,
          available: sum.available + holder.available,
          toControlCount: sum.toControlCount + holder.toControlCount,
          toControlAmount: sum.toControlAmount + holder.toControlAmount,
          rejectedAmount: sum.rejectedAmount + holder.rejectedAmount,
        }),
        { openBoxCount: 0, receivedAmount: 0, returnedAmount: 0, spentAmount: 0, balance: 0, available: 0, toControlCount: 0, toControlAmount: 0, rejectedAmount: 0 },
      );
      return HttpResponse.json({
        items: holders,
        page: Number(url.searchParams.get("page") ?? 1),
        pageSize: Number(url.searchParams.get("pageSize") ?? 20),
        totalCount: options.holdersTotalCount ?? holders.length,
        totals,
      });
    }),
    http.get(apiUrl("/cash-boxes/filters"), () =>
      HttpResponse.json({
        holders: holders.map((holder) => ({ userId: holder.holderUserId, fullName: holder.holderName })),
        sites: [
          { siteId: SITE_UV18_ID, code: "CH-ECO-UV18", name: "École UV18", nameAr: null },
          { siteId: SITE_OL40_ID, code: "CH-LOG-OL40", name: "40 logements", nameAr: null },
        ],
      }),
    ),
    http.get(apiUrl("/cash-boxes/eligible-holders"), () =>
      HttpResponse.json({
        items: options.eligible ?? [
          { userId: "00000000-0000-7000-8000-0000000000c2", fullName: "Karim Z.", sites: [{ siteId: SITE_UV18_ID, code: "CH-ECO-UV18", name: "École UV18", nameAr: null }] },
        ],
      }),
    ),
    http.get(apiUrl("/cash-boxes/mine"), ({ request }) => {
      calls.mine.push(new URL(request.url));
      return HttpResponse.json({ items: boxes, totalBalance: boxes.reduce((sum, box) => sum + box.balance, 0) });
    }),
    http.get(apiUrl("/cash-boxes/:boxId/ledger"), ({ request }) => {
      const url = new URL(request.url);
      calls.ledger.push(url);
      const items = options.ledger ?? [makeCashLedgerLine()];
      return HttpResponse.json({ items, page: Number(url.searchParams.get("page") ?? 1), pageSize: Number(url.searchParams.get("pageSize") ?? 20), totalCount: options.ledgerTotalCount ?? items.length });
    }),
    http.get(apiUrl("/cash-boxes/:boxId/expenses/:expenseId"), () => HttpResponse.json(options.expense ?? makeCashExpenseDetail())),
    http.get(apiUrl("/cash-boxes/:boxId"), ({ params }) => {
      const found = details.find((detail) => detail.cashBox.id === params["boxId"]) ?? details[0];
      return found ? HttpResponse.json(found) : new HttpResponse(null, { status: 404 });
    }),
    http.get(apiUrl("/cash-categories"), () => HttpResponse.json({ items: makeCashCategories() })),
    http.get(apiUrl("/settings/cash"), () => HttpResponse.json(options.settings ?? makeCashSettings())),
    http.get(apiUrl("/cash-expenses/check"), ({ request }) => {
      calls.checks.push(new URL(request.url));
      return HttpResponse.json({ duplicates: options.duplicates ?? [], advancesThisMonth: options.advancesThisMonth ?? null });
    }),
    http.get(apiUrl("/sites/:siteId/tiers"), () =>
      HttpResponse.json({
        items: options.people ?? [{ tierId: "00000000-0000-7000-8000-0000000000e1", fullName: "Rachid M.", trades: [], isActive: true, assignedAt: "2026-11-01T08:00:00Z" }],
      }),
    ),
    http.get(apiUrl("/cash-photos/:photoId/content"), () => new HttpResponse(JPEG_BYTES, { headers: { "Content-Type": "image/jpeg" } })),
  );
  return calls;
};

export { BOX_K1_ID, EXPENSE_DEC002_ID, JPEG_BYTES };

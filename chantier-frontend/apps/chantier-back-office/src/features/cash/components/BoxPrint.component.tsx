import { Stack, Text, Title } from "@mantine/core";
import { useEffect, useRef } from "react";
import { createPortal } from "react-dom";
import { useTranslation } from "react-i18next";

import type { CashBoxResponse, CashLedgerLine } from "@chantier-frontend/api-core";
import { formatDateOnly, todayDateOnly } from "@chantier-frontend/i18n";

import { BoxSummary } from "./BoxSummary.component";
import { LedgerList } from "./LedgerList.component";

export interface BoxPrintProps {
  box: CashBoxResponse;
  /** Lignes du journal à imprimer : les plus récentes d'abord, filtres de l'écran compris. */
  lines: readonly CashLedgerLine[];
  /** Le journal complet ne tient pas dans la feuille : on l'indique plutôt que de le laisser croire complet. */
  truncated: boolean;
  onDone: () => void;
}

/**
 * Fiche d'une caisse en PDF ou sur papier A4 : une feuille visible à l'impression seulement (comme la fiche de paie), puis la
 * fenêtre d'impression du navigateur, qui écrit correctement le français et l'arabe. Le titre sert de nom de fichier.
 */
export const BoxPrint = ({ box, lines, truncated, onDone }: BoxPrintProps) => {
  const { t } = useTranslation("cash");
  const done = useRef(onDone);
  done.current = onDone;

  useEffect(() => {
    const previous = document.title;
    document.title = `${box.siteCode}-${box.number}`;
    const finished = () => done.current();
    window.addEventListener("afterprint", finished);
    // Après l'affichage de la feuille.
    const timer = window.setTimeout(() => window.print(), 0);
    return () => {
      window.clearTimeout(timer);
      window.removeEventListener("afterprint", finished);
      document.title = previous;
    };
  }, [box.siteCode, box.number]);

  return createPortal(
    <div className="print-sheet">
      <Stack gap="md">
        <Title order={1} size="h2">
          {t("print.title", { box: `${box.siteCode} / ${box.number}` })}
        </Title>
        <BoxSummary box={box} viewer="direction" headingOrder={3} />
        <LedgerList lines={lines} />
        {truncated ? <Text size="sm">{t("print.truncated", { count: lines.length })}</Text> : null}
        <Text size="sm">{t("print.printedOn", { date: formatDateOnly(todayDateOnly()) ?? "" })}</Text>
      </Stack>
    </div>,
    document.body,
  );
};

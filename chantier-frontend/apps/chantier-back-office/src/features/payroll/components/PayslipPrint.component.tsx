import { Group, Stack, Text, Title } from "@mantine/core";
import { useEffect, useRef } from "react";
import { createPortal } from "react-dom";
import { useTranslation } from "react-i18next";

import type { PayslipResponse } from "@chantier-frontend/api-core";
import { formatDateOnly, todayDateOnly } from "@chantier-frontend/i18n";

import { PayslipDetail } from "./PayslipDetail.component";

export interface PayslipPrintProps {
  payslip: PayslipResponse;
  onDone: () => void;
}

/**
 * Fiche de paie en PDF : une feuille visible à l'impression seulement, puis la fenêtre d'impression du navigateur
 * (« Enregistrer au format PDF »), qui écrit correctement le français et l'arabe. Le titre sert de nom de fichier.
 */
export const PayslipPrint = ({ payslip, onDone }: PayslipPrintProps) => {
  const { t } = useTranslation("team");
  const done = useRef(onDone);
  done.current = onDone;

  useEffect(() => {
    const previous = document.title;
    document.title = `paie-${payslip.month}-${payslip.fullName}`;
    const finished = () => done.current();
    window.addEventListener("afterprint", finished);
    // Après l'affichage de la feuille.
    const timer = window.setTimeout(() => window.print(), 0);
    return () => {
      window.clearTimeout(timer);
      window.removeEventListener("afterprint", finished);
      document.title = previous;
    };
  }, [payslip]);

  const month = `${payslip.month.slice(5)}/${payslip.month.slice(0, 4)}`;

  return createPortal(
    <div className="print-sheet">
      <Stack gap="md">
        <Title order={1} size="h2">
          {t("payroll.print.title", { month })}
        </Title>
        <Group justify="space-between">
          <Text fw={700} size="lg">
            <bdi>{payslip.fullName}</bdi>
          </Text>
          <Text>{t(`payroll.mode.${payslip.mode}`)}</Text>
        </Group>
        <PayslipDetail payslip={payslip} />
        <Text size="sm">{t("payroll.print.printedOn", { date: formatDateOnly(todayDateOnly()) })}</Text>
        <Group justify="space-between" mt="xl" align="flex-start">
          <Text>{t("payroll.print.employer")}</Text>
          <Text>{t("payroll.print.employee")}</Text>
        </Group>
      </Stack>
    </div>,
    document.body,
  );
};

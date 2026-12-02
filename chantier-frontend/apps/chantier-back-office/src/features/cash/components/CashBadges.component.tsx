import { Badge, Group } from "@mantine/core";
import {
  IconAlertOctagon,
  IconAlertTriangle,
  IconBan,
  IconCircleCheck,
  IconClock,
  IconCopy,
  IconHistory,
  IconMessageQuestion,
  IconPencil,
  IconPhotoQuestion,
  IconReceiptOff,
  IconUserOff,
  IconX,
  IconCoins,
} from "@tabler/icons-react";
import type { ReactNode } from "react";
import { useTranslation } from "react-i18next";

import type { CashBoxMark, CashExpenseMark, CashExpenseStatus, CashTransferMark, CashTransferStatus } from "@chantier-frontend/api-core";

import { isExpenseStatus, isTransferStatus } from "../types/cashTypes";

// Rouge = urgent ou bloqué, orange = en retard ou à surveiller, vert = terminé. Toujours doublé d'une icône ET d'un libellé.
interface Style {
  color: string;
  icon: ReactNode;
}

const BOX_MARK_STYLE: Record<CashBoxMark, Style> = {
  Negative: { color: "red", icon: <IconAlertOctagon size={14} aria-hidden /> },
  Overdraft: { color: "orange", icon: <IconAlertTriangle size={14} aria-hidden /> },
  LowBalance: { color: "orange", icon: <IconCoins size={14} aria-hidden /> },
  PendingConfirmation: { color: "blue", icon: <IconClock size={14} aria-hidden /> },
  HolderDisabled: { color: "gray", icon: <IconUserOff size={14} aria-hidden /> },
};

const EXPENSE_MARK_STYLE: Record<CashExpenseMark | CashTransferMark, Style> = {
  Overdraft: { color: "orange", icon: <IconAlertTriangle size={14} aria-hidden /> },
  LargeAmount: { color: "orange", icon: <IconCoins size={14} aria-hidden /> },
  NoProof: { color: "orange", icon: <IconReceiptOff size={14} aria-hidden /> },
  PhotoPending: { color: "blue", icon: <IconPhotoQuestion size={14} aria-hidden /> },
  PossibleDuplicate: { color: "orange", icon: <IconCopy size={14} aria-hidden /> },
  Old: { color: "gray", icon: <IconHistory size={14} aria-hidden /> },
};

const TRANSFER_STATUS_STYLE: Record<CashTransferStatus, Style> = {
  AwaitingConfirmation: { color: "blue", icon: <IconClock size={14} aria-hidden /> },
  Confirmed: { color: "green", icon: <IconCircleCheck size={14} aria-hidden /> },
  Disputed: { color: "red", icon: <IconAlertOctagon size={14} aria-hidden /> },
  Cancelled: { color: "gray", icon: <IconBan size={14} aria-hidden /> },
};

const EXPENSE_STATUS_STYLE: Record<CashExpenseStatus, Style> = {
  Submitted: { color: "blue", icon: <IconPencil size={14} aria-hidden /> },
  NeedsInfo: { color: "orange", icon: <IconMessageQuestion size={14} aria-hidden /> },
  Approved: { color: "green", icon: <IconCircleCheck size={14} aria-hidden /> },
  Rejected: { color: "red", icon: <IconX size={14} aria-hidden /> },
  Cancelled: { color: "gray", icon: <IconBan size={14} aria-hidden /> },
};

/** Marques d'une caisse : « Négatif », « Dépassement », « Solde bas », « Confirmation en attente » (CA-CAI-008.1, 008.2). */
export const BoxMarkBadges = ({ marks }: { marks: readonly CashBoxMark[] }) => {
  const { t } = useTranslation("cash");
  if (marks.length === 0) return null;
  return (
    <Group gap={6}>
      {marks.map((mark) => (
        <Badge key={mark} color={BOX_MARK_STYLE[mark].color} variant="light" size="lg" tt="none" leftSection={BOX_MARK_STYLE[mark].icon}>
          {t(`boxMarks.${mark}`)}
        </Badge>
      ))}
    </Group>
  );
};

/** Marques d'une dépense ou d'une alimentation : « Sans reçu », « Photo en attente », « Doublon possible », « Dépassement »… */
export const ExpenseMarkBadges = ({ marks }: { marks: readonly (CashExpenseMark | CashTransferMark)[] }) => {
  const { t } = useTranslation("cash");
  if (marks.length === 0) return null;
  return (
    <Group gap={6}>
      {marks.map((mark) => (
        <Badge key={mark} color={EXPENSE_MARK_STYLE[mark].color} variant="light" size="md" tt="none" leftSection={EXPENSE_MARK_STYLE[mark].icon}>
          {t(`expenseMarks.${mark}`)}
        </Badge>
      ))}
    </Group>
  );
};

export const TransferStatusBadge = ({ status }: { status: CashTransferStatus }) => {
  const { t } = useTranslation("cash");
  const style = TRANSFER_STATUS_STYLE[status];
  return (
    <Badge color={style.color} variant="light" size="lg" tt="none" leftSection={style.icon}>
      {t(`transferStatus.${status}`)}
    </Badge>
  );
};

export const ExpenseStatusBadge = ({ status }: { status: CashExpenseStatus }) => {
  const { t } = useTranslation("cash");
  const style = EXPENSE_STATUS_STYLE[status];
  return (
    <Badge color={style.color} variant="light" size="lg" tt="none" leftSection={style.icon}>
      {t(`expenseStatus.${status}`)}
    </Badge>
  );
};

/** Statut d'une ligne de journal : un transfert ou une dépense selon la ligne ; une valeur inconnue du client s'affiche telle quelle. */
export const LedgerStatusBadge = ({ status }: { status: string }) => {
  const { t } = useTranslation("cash");
  if (isTransferStatus(status)) return <TransferStatusBadge status={status} />;
  if (isExpenseStatus(status)) return <ExpenseStatusBadge status={status} />;
  return (
    <Badge color="gray" variant="light" size="lg" tt="none">
      {t("unknownStatus", { status })}
    </Badge>
  );
};

import { Group, Pagination, Text } from "@mantine/core";
import { useTranslation } from "react-i18next";

export interface PagedFooterProps {
  totalCount: number;
  pageSize: number;
  page: number;
  onChange: (page: number) => void;
}

/** Total et pagination d'une liste du back-office. */
export const PagedFooter = ({ totalCount, pageSize, page, onChange }: PagedFooterProps) => {
  const { t } = useTranslation("common");
  const totalPages = Math.max(1, Math.ceil(totalCount / pageSize));

  return (
    <Group justify="space-between">
      <Text size="sm" c="dimmed">
        {t("pagination.total", { count: totalCount })}
      </Text>
      {totalPages > 1 ? (
        <Pagination
          total={totalPages}
          value={page}
          onChange={onChange}
          getControlProps={(control) => ({
            "aria-label": control === "previous" ? t("actions.previous") : control === "next" ? t("actions.next") : undefined,
          })}
          getItemProps={(item) => ({ "aria-label": t("pagination.page", { page: item, total: totalPages }) })}
        />
      ) : null}
    </Group>
  );
};

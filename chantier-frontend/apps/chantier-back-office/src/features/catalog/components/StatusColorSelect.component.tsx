import { ColorSwatch, Group, Select, Text, useMantineTheme } from "@mantine/core";
import { useTranslation } from "react-i18next";

import { STATUS_COLORS } from "../../materials/types/statusColors";

/** Choix d'une couleur par son nom, avec un aperçu : la couleur n'est jamais la seule information. */
export const StatusColorSelect = ({
  label,
  value,
  onChange,
  error,
  clearable = false,
}: {
  label: string;
  value: string | null;
  onChange: (color: string | null) => void;
  error?: string;
  clearable?: boolean;
}) => {
  const { t } = useTranslation("materials");
  const theme = useMantineTheme();
  const swatch = (color: string) => <ColorSwatch color={theme.colors[color]?.[6] ?? color} size={16} />;

  return (
    <Select
      label={label}
      placeholder={t("statusAdmin.defaultColor")}
      clearable={clearable}
      allowDeselect={clearable}
      error={error}
      data={STATUS_COLORS.map((color) => ({ value: color, label: t(`statusAdmin.colors.${color}`) }))}
      value={value}
      onChange={onChange}
      leftSection={value ? swatch(value) : null}
      renderOption={({ option }) => (
        <Group gap="xs">
          {swatch(option.value)}
          <Text size="sm">{option.label}</Text>
        </Group>
      )}
    />
  );
};

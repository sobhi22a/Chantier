import { Button, Group, Select } from "@mantine/core";
import { useState } from "react";
import { useTranslation } from "react-i18next";

export interface AssignPickerProps {
  label: string;
  /** Personnes proposées (déjà affectées exclues). */
  options: ReadonlyArray<{ value: string; label: string }>;
  /** La recherche part au serveur : la liste complète peut être longue. */
  onSearch: (text: string) => void;
  loading: boolean;
  /** Renvoie `true` si l'affectation a réussi (le champ se vide). */
  onAssign: (id: string) => Promise<boolean>;
}

/** Choisir une personne puis l'affecter au chantier. */
export const AssignPicker = ({ label, options, onSearch, loading, onAssign }: AssignPickerProps) => {
  const { t } = useTranslation("team");
  const [selected, setSelected] = useState<string | null>(null);
  const [search, setSearch] = useState("");

  const assign = async () => {
    if (!selected) return;
    if (await onAssign(selected)) {
      setSelected(null);
      setSearch("");
      onSearch("");
    }
  };

  return (
    <Group align="flex-end" wrap="wrap" mt="md">
      <Select
        label={label}
        placeholder={t("site.search")}
        nothingFoundMessage={t("site.nothing")}
        searchable
        clearable
        data={[...options]}
        // Le filtrage est fait par le serveur.
        filter={({ options: items }) => items}
        searchValue={search}
        onSearchChange={(text) => {
          setSearch(text);
          // Le libellé de la personne choisie n'est pas une recherche.
          onSearch(options.some((option) => option.label === text) ? "" : text);
        }}
        value={selected}
        onChange={setSelected}
        miw={260}
      />
      <Button onClick={() => void assign()} disabled={!selected} loading={loading}>
        {t("site.assign")}
      </Button>
    </Group>
  );
};

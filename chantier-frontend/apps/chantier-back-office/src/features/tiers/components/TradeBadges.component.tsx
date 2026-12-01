import { Badge, Group } from "@mantine/core";

import type { TierTradeResponse } from "@chantier-frontend/api-core";
import { pickLocalizedName, useLanguage } from "@chantier-frontend/i18n";

/** Métiers d'une personne, dans la langue de l'écran. */
export const TradeBadges = ({ trades }: { trades: readonly TierTradeResponse[] }) => {
  const { language } = useLanguage();
  return (
    <Group gap={4}>
      {trades.map((trade) => (
        <Badge key={trade.tradeId} variant="light" size="lg" tt="none">
          {pickLocalizedName({ name: trade.nameFr, nameAr: trade.nameAr }, language)}
        </Badge>
      ))}
    </Group>
  );
};

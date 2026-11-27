import {
  createTheme,
  defaultVariantColorsResolver,
  type CSSVariablesResolver,
  type MantineColorsTuple,
  type VariantColorsResolver,
} from "@mantine/core";

// Palette « industrielle » : noir et gris acier pour la structure, jaune (environ 10 %) pour les actions et l'élément actif.
export const PALETTE = {
  ink: "#111111",
  steel: "#8a939b",
  // Gris acier foncé : texte secondaire sur blanc (plus de 7:1), le gris acier seul n'atteint que 3:1.
  steelDark: "#454d54",
  accent: "#ffc300",
} as const;

// La teinte 7 est le jaune de la palette. Jamais de texte jaune sur fond blanc (1,6:1) : le jaune sert de fond.
const accentColor: MantineColorsTuple = [
  "#fff8e0",
  "#fff0b8",
  "#ffe68a",
  "#ffdc5c",
  "#ffd333",
  "#ffcd1f",
  "#ffc814",
  PALETTE.accent,
  "#e6af00",
  "#8a6900",
];

const steelColor: MantineColorsTuple = [
  "#f5f6f7",
  "#eaecee",
  "#dde0e3",
  "#ced2d6",
  "#b3b9bf",
  "#9ca4ab",
  PALETTE.steel,
  PALETTE.steelDark,
  "#32383d",
  "#1f2327",
];

/** Les variantes du jaune sans fond plein écrivent en noir ; `chrome` est le bouton posé sur une barre noire. */
const variantColorResolver: VariantColorsResolver = (input) => {
  const resolved = defaultVariantColorsResolver(input);
  if (input.variant === "chrome") {
    return {
      background: "transparent",
      hover: "rgba(255, 255, 255, 0.12)",
      color: "#ffffff",
      border: `1px solid ${PALETTE.steel}`,
    };
  }
  if ((input.color || input.theme.primaryColor) !== "primary") return resolved;

  switch (input.variant) {
    case "filled":
      return { ...resolved, color: PALETTE.ink };
    case "light":
      return { ...resolved, background: accentColor[1], hover: accentColor[2], color: PALETTE.ink };
    case "outline":
      return { ...resolved, hover: steelColor[0], color: PALETTE.ink, border: `1px solid ${PALETTE.steel}` };
    case "subtle":
      return { ...resolved, hover: steelColor[1], color: PALETTE.ink };
    case "transparent":
      return { ...resolved, color: PALETTE.ink };
    default:
      return resolved;
  }
};

/** Variables Mantine lues directement par les composants (liens, texte secondaire, variantes). */
export const mantineCssVariables: CSSVariablesResolver = () => ({
  variables: {},
  light: {
    "--mantine-color-anchor": PALETTE.ink,
    "--mantine-color-dimmed": PALETTE.steelDark,
    "--mantine-color-primary-light-color": PALETTE.ink,
    "--mantine-color-primary-outline": PALETTE.ink,
  },
  dark: {},
});

export const mantineTheme = createTheme({
  // Cairo couvre l'arabe et le latin ; fichiers hébergés localement (@fontsource), pas de CDN.
  fontFamily: "Cairo, system-ui, sans-serif",
  headings: { fontFamily: "Cairo, system-ui, sans-serif" },
  colors: {
    primary: accentColor,
    gray: steelColor,
    // Les informations (« blue ») restent dans les gris de la palette.
    blue: steelColor,
  },
  primaryColor: "primary",
  primaryShade: { light: 7, dark: 7 },
  // Texte noir sur les fonds clairs (jaune), blanc sur les fonds foncés.
  autoContrast: true,
  variantColorResolver,
  // Texte noir franc plutôt que le gris par défaut.
  black: PALETTE.ink,
  defaultRadius: "md",
  // Anneau de focus visible au clavier (WCAG 2.4.7), pas au clic.
  focusRing: "auto",
  components: {
    // Un lien n'est plus signalé par la couleur : il est toujours souligné.
    Anchor: { defaultProps: { underline: "always" } },
    // Indicateurs fins sur fond blanc : noir, le jaune y serait invisible.
    Loader: { defaultProps: { color: PALETTE.ink } },
    Progress: { defaultProps: { color: PALETTE.ink } },
    Table: {
      defaultProps: {
        withTableBorder: true,
        withRowBorders: true,
        withColumnBorders: true,
        striped: true,
        highlightOnHover: true,
      },
    },
    // Cibles tactiles d'au moins 36 px (WCAG 2.5.8 demande 24 px).
    Button: { defaultProps: { size: "md" } },
    TextInput: { defaultProps: { size: "md" } },
    PasswordInput: { defaultProps: { size: "md" } },
    Select: { defaultProps: { size: "md" } },
    NumberInput: { defaultProps: { size: "md" } },
    ActionIcon: { defaultProps: { size: "lg" } },
  },
});

/** Couleurs proposées pour un statut ou un sous-statut (mêmes noms que le serveur et le mobile). */
export const STATUS_COLORS = ["gray", "blue", "cyan", "teal", "green", "yellow", "orange", "red", "grape", "violet"] as const;
export type StatusColor = (typeof STATUS_COLORS)[number];

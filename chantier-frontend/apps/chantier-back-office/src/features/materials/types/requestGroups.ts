import type { MaterialRequestResponse } from "@chantier-frontend/api-core";

/** Lignes d'une même demande présentes dans la page affichée. */
export interface RequestGroupRows {
  groupId: string;
  /** Numéro de la demande (`DEM-014`), sans le rang d'une ligne. */
  number: string;
  /** Nombre total de lignes de la demande, affichées ou non. */
  lineCount: number;
  rows: MaterialRequestResponse[];
}

export const groupNumber = (lineNumber: string): string => lineNumber.split("/")[0] ?? lineNumber;

/**
 * Rassemble les lignes d'une demande à la place de la première rencontrée : le tri du serveur décide de l'ordre des demandes,
 * le rang de l'ordre des lignes.
 */
export const groupRequestRows = (requests: readonly MaterialRequestResponse[]): RequestGroupRows[] => {
  const groups = new Map<string, RequestGroupRows>();
  for (const request of requests) {
    const group = groups.get(request.groupId);
    if (group) group.rows.push(request);
    else {
      groups.set(request.groupId, {
        groupId: request.groupId,
        number: groupNumber(request.number),
        lineCount: request.lineCount ?? 1,
        rows: [request],
      });
    }
  }
  for (const group of groups.values()) group.rows.sort((a, b) => a.lineNumber - b.lineNumber);
  return [...groups.values()];
};

import { Navigate, useLocation, useParams } from "react-router-dom";

import { BACK_OFFICE_ROUTES } from "./navigationRoutes";

/**
 * Anciennes adresses « À valider » et « À commander » (favoris, liens partagés) : elles ouvrent l'onglet correspondant de la
 * page « Demandes » en gardant les filtres et la fiche demandée.
 */
export const LegacyRequestsRedirect = ({ view }: { view: "toApprove" | "toOrder" }) => {
  const rest = useParams()["*"];
  const params = new URLSearchParams(useLocation().search);
  params.set("view", view);
  const pathname = rest ? `${BACK_OFFICE_ROUTES.MATERIAL_REQUESTS}/${rest}` : BACK_OFFICE_ROUTES.MATERIAL_REQUESTS;

  return <Navigate replace to={{ pathname, search: `?${params.toString()}` }} />;
};

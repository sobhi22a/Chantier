import type { PayrollPersonKind } from "../generated/chantierApi";
import { ApplicationApiService } from "./ApplicationApi.service";

export interface PayrollFileArg {
  month: string;
  kind?: PayrollPersonKind;
}

/**
 * Classeur Excel de la paie d'un mois : lecture authentifiée, exposée par une URL d'objet locale (`blob:`) que l'appelant libère
 * après le téléchargement. Une mutation : le fichier est refait à chaque demande, jamais gardé en cache.
 */
export const payrollFileApi = ApplicationApiService.injectEndpoints({
  endpoints: (build) => ({
    payrollFile: build.mutation<string, PayrollFileArg>({
      query: ({ month, kind }) => ({
        url: "/api/v1/payroll/export",
        params: kind ? { month, kind } : { month },
        // Un refus reste un Problem Details lisible.
        responseHandler: async (response) =>
          response.ok ? URL.createObjectURL(await response.blob()) : response.json().catch(() => null),
      }),
    }),
  }),
});

export const { usePayrollFileMutation } = payrollFileApi;

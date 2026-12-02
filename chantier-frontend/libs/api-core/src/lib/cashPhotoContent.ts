import { ApplicationApiService } from "./ApplicationApi.service";

export interface CashPhotoContentArg {
  photoId: string;
}

/**
 * Contenu d'un justificatif de dépense (ADR 0025) : lecture authentifiée par le cookie de session, jamais d'URL publique.
 * Comme les photos de bon, le JPEG est lu en binaire puis exposé par une URL d'objet locale (`blob:`), seule valeur gardée dans
 * le cache ; elle est libérée quand la dernière vue qui la lit disparaît. Sans droit sur la caisse, le serveur répond 404.
 */
export const cashPhotoContentApi = ApplicationApiService.injectEndpoints({
  endpoints: (build) => ({
    cashPhotoContent: build.query<string, CashPhotoContentArg>({
      query: ({ photoId }) => ({
        url: `/api/v1/cash-photos/${photoId}/content`,
        responseHandler: async (response) => URL.createObjectURL(await response.blob()),
      }),
      keepUnusedDataFor: 120,
      async onCacheEntryAdded(_arg, { cacheDataLoaded, cacheEntryRemoved }) {
        let url: string | undefined;
        try {
          url = (await cacheDataLoaded).data;
        } catch {
          // Lecture refusée ou échouée : rien à libérer.
        }
        await cacheEntryRemoved;
        if (url) URL.revokeObjectURL(url);
      },
    }),
  }),
});

export const { useCashPhotoContentQuery } = cashPhotoContentApi;

import { useRef, useState } from "react";
import { useTranslation } from "react-i18next";

import { isApiError, useApiErrorMessage, useCashPhotosCreateMutation, useCashPhotosUploadMutation } from "@chantier-frontend/api-core";
import { useNotifications } from "@chantier-frontend/user-interface";

import { PhotoImageError, preparePhoto, type PreparedPhoto } from "../../../shared/photoImage";
import { DEFAULT_MAX_PHOTO_BYTES } from "../types/cashTypes";

/** Dépense à laquelle la photo se rattache : connue après l'enregistrement de la dépense, donc donnée à chaque ajout. */
export interface CashPhotoTarget {
  boxId: string;
  expenseId: string;
  /** Numéro `DEC-nnn`, pour le message de réussite. */
  number: string;
}

export interface CashPhotoUploadOptions {
  /** Taille maximale du JPEG envoyé (réglage du serveur) ; défaut 5 Mo. */
  maxPhotoBytes?: number;
}

/** Envoi interrompu qu'un nouvel essai peut reprendre : on garde le fichier réduit, le `clientId` et la photo déjà déclarée. */
interface Attempt {
  key: string;
  file: File;
  target: CashPhotoTarget;
  clientId: string;
  prepared: PreparedPhoto;
  /** Identifiant de la photo `Pending` créée par le premier essai : le nouvel essai ne refait que le `PUT`. */
  photoId?: string;
}

const fileKey = (file: File, target: CashPhotoTarget): string => `${target.expenseId}:${file.name}:${file.size}:${file.lastModified}`;

/** Panne qu'un nouvel essai peut résoudre (réseau, serveur, `ERREUR_TEMPORAIRE`) ; un refus du serveur (413, 415, 422) ne se rejoue pas. */
const isRecoverable = (error: unknown): boolean => isApiError(error) && (error.status === "NETWORK" || error.status >= 500);

/**
 * Ajout d'un justificatif de dépense (ADR 0025, RQ-06) en deux temps : métadonnées (`POST …/photos`, idempotent par `clientId`)
 * puis fichier (`PUT /cash-photos/{id}/content`). Le JPEG est réduit avant l'envoi. Après un échec reprenable, « Réessayer
 * l'envoi » (ou le même fichier choisi à nouveau) réutilise le même `clientId` et la photo déjà déclarée : jamais une photo en
 * double ni une place perdue. Un refus définitif du serveur abandonne l'essai. Renvoie `true` quand le fichier est reçu.
 */
export const useCashPhotoUpload = ({ maxPhotoBytes = DEFAULT_MAX_PHOTO_BYTES }: CashPhotoUploadOptions = {}) => {
  const { t } = useTranslation("cash");
  const { getMessage } = useApiErrorMessage();
  const { showNotification } = useNotifications();
  const [createPhoto] = useCashPhotosCreateMutation();
  const [uploadPhoto] = useCashPhotosUploadMutation();
  const [uploading, setUploading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [canRetry, setCanRetry] = useState(false);
  const attempt = useRef<Attempt | null>(null);

  const run = async (file: File, target: CashPhotoTarget): Promise<boolean> => {
    setError(null);
    setCanRetry(false);
    setUploading(true);
    try {
      const key = fileKey(file, target);
      if (attempt.current?.key !== key) {
        const prepared = await preparePhoto(file);
        if (prepared.sizeBytes > maxPhotoBytes) {
          attempt.current = null;
          setError(t("photos.tooBig"));
          return false;
        }
        attempt.current = { key, file, target, clientId: crypto.randomUUID(), prepared };
      }
      const current = attempt.current as Attempt;
      if (!current.photoId) {
        const metadata = await createPhoto({
          boxId: target.boxId,
          expenseId: target.expenseId,
          createPhotoRequest: {
            clientId: current.clientId,
            takenAt: new Date(current.file.lastModified || Date.now()).toISOString(),
            contentType: "image/jpeg",
            sizeBytes: current.prepared.sizeBytes,
            sha256: current.prepared.sha256,
          },
        }).unwrap();
        current.photoId = metadata.id;
      }
      try {
        await uploadPhoto({ photoId: current.photoId, body: current.prepared.blob }).unwrap();
      } catch (uploadError) {
        // Fichier déjà reçu (un essai précédent est arrivé jusqu'au bout) : c'est un succès.
        if (!(isApiError(uploadError) && uploadError.code === "PHOTO_DEJA_ENVOYEE")) throw uploadError;
      }
      attempt.current = null;
      showNotification({ type: "success", message: t("photos.sent", { number: target.number }) });
      return true;
    } catch (caught) {
      if (caught instanceof PhotoImageError) {
        attempt.current = null;
        setError(t(caught.code === "notJpeg" ? "photos.notJpeg" : "photos.unreadable"));
      } else {
        const recoverable = isRecoverable(caught);
        if (!recoverable) attempt.current = null;
        setCanRetry(recoverable);
        setError(getMessage(caught));
      }
      return false;
    } finally {
      setUploading(false);
    }
  };

  const retry = (): Promise<boolean> => (attempt.current ? run(attempt.current.file, attempt.current.target) : Promise.resolve(false));

  return { add: run, retry, canRetry, uploading, error };
};

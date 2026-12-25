import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';

/// Traduit une erreur de l'API en texte pour l'utilisateur, **par `code`** (catalogue
/// `docs/api/codes-erreur.md`). Le texte brut du serveur n'est jamais affiche (CA-014.5, M-9).
String apiErrorMessage(AppLocalizations l10n, ApiException error) =>
    errorMessageForCode(l10n, error.code) ?? _fallback(l10n, error);

/// Message d'un code du catalogue ; `null` si le code est inconnu de cette version.
String? errorMessageForCode(AppLocalizations l10n, String? code) =>
    switch (code) {
      'VALIDATION' => l10n.errorValidation,
      'DATE_INVALIDE' => l10n.errorDateInvalide,
      'QUANTITE_INVALIDE' => l10n.errorQuantiteInvalide,
      'CURSEUR_INVALIDE' => l10n.errorCurseurInvalide,
      'NON_AUTHENTIFIE' => l10n.errorNonAuthentifie,
      'IDENTIFIANTS_INVALIDES' => l10n.errorIdentifiantsInvalides,
      'REFRESH_INVALIDE' => l10n.errorRefreshInvalide,
      'ACCES_RETIRE' => l10n.errorAccesRetire,
      'INTERDIT' => l10n.errorInterdit,
      'INTROUVABLE' => l10n.errorIntrouvable,
      'CONFLIT_VERSION' => l10n.errorConflitVersion,
      'LOT_TROP_GRAND' => l10n.errorLotTropGrand,
      'CODE_CHANTIER_EXISTANT' => l10n.errorCodeChantierExistant,
      'ZONE_EXISTANTE' => l10n.errorZoneExistante,
      'ZONE_UTILISEE' => l10n.errorZoneUtilisee,
      'TYPE_LOCAL_EXISTANT' => l10n.errorTypeLocalExistant,
      'UNITE_EXISTANTE' => l10n.errorUniteExistante,
      'CHANTIER_ARCHIVE' => l10n.errorChantierArchive,
      'COMPTE_DESACTIVE' => l10n.errorCompteDesactive,
      'MOT_DE_PASSE_FAIBLE' => l10n.errorMotDePasseFaible,
      'MOT_DE_PASSE_A_CHANGER' => l10n.errorMotDePasseAChanger,
      'ENTITE_NON_SYNCHRONISABLE' => l10n.errorEntiteNonSynchronisable,
      'TROP_D_ESSAIS' => l10n.errorTropDEssais,
      'TROP_DE_REQUETES' => l10n.errorTropDeRequetes,
      'ERREUR_INTERNE' => l10n.errorErreurInterne,
      'ERREUR_TEMPORAIRE' => l10n.errorErreurTemporaire,
      'UNITE_OBLIGATOIRE' => l10n.errorUniteObligatoire,
      'UNITES_INCOMPATIBLES' => l10n.errorUnitesIncompatibles,
      'EXPRESSION_INVALIDE' => l10n.errorExpressionInvalide,
      'TRANSITION_INTERDITE' => l10n.errorTransitionInterdite,
      'DEMANDE_VERROUILLEE' => l10n.errorDemandeVerrouillee,
      'DEMANDE_NON_OUVERTE' => l10n.errorDemandeNonOuverte,
      'COMMANDE_EXISTANTE' => l10n.errorCommandeExistante,
      'BON_DE_COMMANDE_PARTAGE' => l10n.errorBonDeCommandePartage,
      'SOUS_STATUT_EXISTANT' => l10n.errorSousStatutExistant,
      'SOUS_STATUT_UTILISE' => l10n.errorSousStatutUtilise,
      'SOUS_STATUT_INCOMPATIBLE' => l10n.errorSousStatutIncompatible,
      'SOUS_STATUT_INACTIF' => l10n.errorSousStatutInactif,
      'MODELE_EXISTANT' => l10n.errorModeleExistant,
      'PRODUIT_DIFFERENT' => l10n.errorProduitDifferent,
      'QUANTITE_ENTIERE_REQUISE' => l10n.errorQuantiteEntiereRequise,
      'UNITE_NON_AUTORISEE' => l10n.errorUniteNonAutorisee,
      'MASSE_SAC_OBLIGATOIRE' => l10n.errorMasseSacObligatoire,
      'PRODUIT_EXISTANT' => l10n.errorProduitExistant,
      'FOURNISSEUR_EXISTANT' => l10n.errorFournisseurExistant,
      'PRODUIT_INACTIF' => l10n.errorProduitInactif,
      'FOURNISSEUR_INACTIF' => l10n.errorFournisseurInactif,
      'ZONE_HORS_CHANTIER' => l10n.errorZoneHorsChantier,
      'LIVRAISON_DEJA_RATTACHEE' => l10n.errorLivraisonDejaRattachee,
      'PHOTOS_TROP_NOMBREUSES' => l10n.errorPhotosTropNombreuses,
      'PHOTO_DEJA_ENVOYEE' => l10n.errorPhotoDejaEnvoyee,
      'FICHIER_TROP_GROS' => l10n.errorFichierTropGros,
      'TYPE_FICHIER_REFUSE' => l10n.errorTypeFichierRefuse,
      // Caisse par chef de chantier (passe 2, ADR 0026).
      'CAISSE_DEJA_OUVERTE' => l10n.errorCaisseDejaOuverte,
      'CHEF_NON_AFFECTE' => l10n.errorChefNonAffecte,
      'CAISSE_OUVERTE_SUR_CHANTIER' => l10n.errorCaisseOuverteSurChantier,
      'CAISSE_CLOTUREE' => l10n.errorCaisseCloturee,
      'TITULAIRE_DESACTIVE' => l10n.errorTitulaireDesactive,
      'JUSTIFICATIF_OU_MOTIF_OBLIGATOIRE' =>
        l10n.errorJustificatifOuMotifObligatoire,
      'AUTO_CONTROLE_INTERDIT' => l10n.errorAutoControleInterdit,
      'CLOTURE_IMPOSSIBLE' => l10n.errorClotureImpossible,
      'MONTANT_SUPERIEUR_AU_DISPONIBLE' =>
        l10n.errorMontantSuperieurAuDisponible,
      'CATEGORIE_EXISTANTE' => l10n.errorCategorieExistante,
      'CATEGORIE_SYSTEME' => l10n.errorCategorieSysteme,
      _ => null,
    };

/// Code inconnu ou absent : le type d'erreur decide du message.
String _fallback(AppLocalizations l10n, ApiException error) => switch (error) {
  NetworkApiException() => l10n.errorNetwork,
  TimeoutApiException() => l10n.errorTimeout,
  ValidationApiException() => l10n.errorValidation,
  UnauthorizedApiException() => l10n.errorNonAuthentifie,
  ForbiddenApiException() => l10n.errorInterdit,
  NotFoundApiException() => l10n.errorIntrouvable,
  ConflictApiException() => l10n.errorConflitVersion,
  PayloadTooLargeApiException() => l10n.errorLotTropGrand,
  TooManyRequestsApiException() => l10n.errorTropDeRequetes,
  ServerApiException() => l10n.errorErreurInterne,
  BusinessRuleApiException() || UnknownApiException() => l10n.errorUnknown,
};

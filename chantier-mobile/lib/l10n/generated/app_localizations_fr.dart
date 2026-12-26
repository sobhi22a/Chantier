// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Bativa360';

  @override
  String get sitesTitle => 'Mes chantiers';

  @override
  String get languageLabel => 'Langue';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageArabic => 'العربية';

  @override
  String get actionRetry => 'Réessayer';

  @override
  String get errorValidation =>
      'Certaines informations sont invalides. Vérifiez les champs.';

  @override
  String get errorDateInvalide =>
      'Date invalide : le jour, le mois et l\'année sont obligatoires.';

  @override
  String get errorQuantiteInvalide =>
      'La quantité doit être supérieure à zéro.';

  @override
  String get errorCurseurInvalide =>
      'La synchronisation doit repartir de zéro. Vos saisies en attente sont conservées.';

  @override
  String get errorNonAuthentifie => 'Session expirée. Reconnectez-vous.';

  @override
  String get errorIdentifiantsInvalides =>
      'Identifiant ou mot de passe incorrect, ou compte inactif. Contactez votre administrateur.';

  @override
  String get errorRefreshInvalide =>
      'Votre session n\'est plus valide. Reconnectez-vous : vos saisies en attente sont conservées.';

  @override
  String get errorAccesRetire =>
      'Accès retiré, contactez votre administrateur.';

  @override
  String get errorInterdit =>
      'Vous n\'avez pas le droit de faire cette action.';

  @override
  String get errorIntrouvable => 'Élément introuvable.';

  @override
  String get errorConflitVersion =>
      'Cet élément a été modifié entre-temps. Rechargez-le.';

  @override
  String get errorLotTropGrand => 'Envoi trop volumineux.';

  @override
  String get errorCodeChantierExistant => 'Ce code de chantier existe déjà.';

  @override
  String get errorZoneExistante => 'Cette zone existe déjà sur ce chantier.';

  @override
  String get errorChantierArchive =>
      'Ce chantier est archivé : plus aucune saisie n\'est possible.';

  @override
  String get errorCompteDesactive => 'Ce compte est désactivé.';

  @override
  String get errorMotDePasseFaible =>
      'Mot de passe trop faible. Choisissez-en un plus long et plus varié.';

  @override
  String get errorMotDePasseAChanger =>
      'Mot de passe provisoire : choisissez votre mot de passe avant de continuer.';

  @override
  String get errorEntiteNonSynchronisable =>
      'Ce type de saisie ne peut pas encore être envoyé.';

  @override
  String get errorTropDEssais => 'Trop d\'essais, réessayez plus tard.';

  @override
  String get errorTropDeRequetes => 'Trop de requêtes, patientez un instant.';

  @override
  String get errorErreurInterne => 'Erreur du serveur. Réessayez plus tard.';

  @override
  String get errorUniteObligatoire => 'L\'unité est obligatoire.';

  @override
  String get errorUnitesIncompatibles =>
      'Unités incompatibles : impossible de les additionner.';

  @override
  String get errorExpressionInvalide => 'Expression de métré invalide.';

  @override
  String get errorTransitionInterdite =>
      'Ce changement de statut n\'est pas autorisé.';

  @override
  String get errorDemandeVerrouillee =>
      'Demande validée : la quantité et le produit ne se modifient plus. Annulez-la et créez-en une nouvelle.';

  @override
  String get errorDemandeNonOuverte =>
      'Cette demande n\'accepte plus de livraison.';

  @override
  String get errorCommandeExistante => 'Cette demande est déjà commandée.';

  @override
  String get errorBonDeCommandePartage =>
      'Ce bon de commande regroupe d\'autres demandes : son fournisseur ne change pas.';

  @override
  String get errorProduitDifferent =>
      'Le produit de la livraison n\'est pas celui de la demande.';

  @override
  String get errorQuantiteEntiereRequise => 'Nombre entier requis.';

  @override
  String get errorUniteNonAutorisee =>
      'Cette unité n\'est pas autorisée pour ce produit.';

  @override
  String get errorMasseSacObligatoire =>
      'Indiquez la masse d\'un sac pour ce produit.';

  @override
  String get errorProduitExistant => 'Ce produit existe déjà.';

  @override
  String get errorFournisseurExistant => 'Ce fournisseur existe déjà.';

  @override
  String get errorProduitInactif =>
      'Ce produit est désactivé : choisissez-en un autre.';

  @override
  String get errorFournisseurInactif => 'Ce fournisseur est désactivé.';

  @override
  String get errorZoneHorsChantier =>
      'Cette zone n\'appartient pas à ce chantier.';

  @override
  String get errorLivraisonDejaRattachee =>
      'Cette livraison est déjà rattachée à une autre demande.';

  @override
  String get errorPhotosTropNombreuses =>
      'Nombre maximal de photos atteint pour cette livraison.';

  @override
  String get errorPhotoDejaEnvoyee => 'Cette photo a déjà été envoyée.';

  @override
  String get errorFichierTropGros => 'Image trop volumineuse.';

  @override
  String get errorTypeFichierRefuse => 'Seules les images JPEG sont acceptées.';

  @override
  String get errorCaisseDejaOuverte =>
      'Ce chef a déjà une caisse ouverte sur ce chantier.';

  @override
  String get errorChefNonAffecte => 'Ce chef n\'est pas affecté à ce chantier.';

  @override
  String get errorCaisseOuverteSurChantier =>
      'Clôturez d\'abord la caisse ouverte sur ce chantier.';

  @override
  String get errorCaisseCloturee => 'Cette caisse est clôturée.';

  @override
  String get errorTitulaireDesactive =>
      'Le compte de ce chef est désactivé : il ne peut pas recevoir d\'argent.';

  @override
  String get errorJustificatifOuMotifObligatoire =>
      'Ajoutez une photo ou un motif.';

  @override
  String get errorAutoControleInterdit =>
      'Vous ne pouvez pas contrôler ou confirmer votre propre opération.';

  @override
  String get errorClotureImpossible =>
      'Clôture impossible : solde non nul, remise à confirmer ou dépense à contrôler.';

  @override
  String get errorMontantSuperieurAuDisponible =>
      'Le montant dépasse le disponible de cette caisse.';

  @override
  String get errorNetwork =>
      'Pas de réseau. Vos saisies sont conservées et partiront au retour du réseau.';

  @override
  String get errorTimeout =>
      'Le serveur met trop de temps à répondre. Réessayez.';

  @override
  String get errorUnknown => 'Une erreur est survenue. Réessayez.';

  @override
  String get actionCancel => 'Annuler';

  @override
  String get actionConfirm => 'Confirmer';

  @override
  String get actionRefresh => 'Actualiser';

  @override
  String get loginMotto => 'Ce qui n\'est pas écrit n\'existe pas.';

  @override
  String get loginTitle => 'Connexion';

  @override
  String get loginUserName => 'Identifiant';

  @override
  String get loginPassword => 'Mot de passe';

  @override
  String get loginShowPassword => 'Afficher le mot de passe';

  @override
  String get loginHidePassword => 'Masquer le mot de passe';

  @override
  String get loginSubmit => 'Se connecter';

  @override
  String get loginSubmitting => 'Connexion en cours…';

  @override
  String get loginFieldRequired => 'Champ obligatoire';

  @override
  String get loginFirstConnectionTitle =>
      'Première connexion : réseau nécessaire';

  @override
  String get loginFirstConnectionBody =>
      'Connectez-vous à internet pour ouvrir votre session. Vos chantiers seront ensuite disponibles sans réseau.';

  @override
  String get noticeSessionExpired =>
      'Votre session a expiré. Reconnectez-vous : vos saisies en attente sont conservées.';

  @override
  String get passwordChangeTitle => 'Nouveau mot de passe';

  @override
  String get passwordChangeIntro =>
      'Votre mot de passe est provisoire. Choisissez-en un nouveau avant de continuer.';

  @override
  String get passwordCurrent => 'Mot de passe provisoire';

  @override
  String get passwordNew => 'Nouveau mot de passe';

  @override
  String get passwordConfirm => 'Confirmer le nouveau mot de passe';

  @override
  String get passwordMismatch => 'Les deux mots de passe sont différents.';

  @override
  String get passwordChangeSubmit => 'Enregistrer le mot de passe';

  @override
  String get logoutTitle => 'Se déconnecter';

  @override
  String get logoutConfirmBody =>
      'Vous allez fermer votre session. Les données chantier seront effacées de ce téléphone.';

  @override
  String get logoutConfirm => 'Se déconnecter';

  @override
  String logoutPendingTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saisies ne sont pas encore envoyées',
      one: '1 saisie n\'est pas encore envoyée',
    );
    return '$_temp0';
  }

  @override
  String get logoutSendFirst => 'Envoyer d\'abord';

  @override
  String get logoutStay => 'Rester connecté';

  @override
  String get logoutAnyway => 'Se déconnecter quand même';

  @override
  String get logoutAnywayTitle =>
      'Se déconnecter avec des saisies en attente ?';

  @override
  String get logoutAnywayBody =>
      'Elles restent sur ce téléphone, mais ne partiront qu\'après votre reconnexion avec ce même compte.';

  @override
  String get logoutSending => 'Envoi en cours…';

  @override
  String get logoutSendFailed =>
      'L\'envoi n\'a pas abouti. Vos saisies sont conservées.';

  @override
  String get syncUpToDate => 'À jour';

  @override
  String syncUpToDateAt(String when) {
    return 'À jour · $when';
  }

  @override
  String get syncOffline => 'Hors ligne';

  @override
  String syncPending(int count) {
    return '$count à envoyer';
  }

  @override
  String get syncSyncing => 'Synchronisation…';

  @override
  String syncProblem(int count) {
    return '$count à vérifier';
  }

  @override
  String get syncProblemServer => 'Problème de synchronisation';

  @override
  String get syncAuthRequired => 'Reconnexion nécessaire';

  @override
  String syncWhenToday(String time) {
    return 'aujourd\'hui $time';
  }

  @override
  String syncStaleBanner(String when) {
    return 'Données du $when';
  }

  @override
  String get syncNow => 'Synchroniser maintenant';

  @override
  String get syncDetailsHint => 'Voir les envois en attente';

  @override
  String get sitesEmpty =>
      'Aucun chantier ne vous est affecté. Contactez votre administrateur.';

  @override
  String get sitesPreparing => 'Préparation de vos chantiers…';

  @override
  String sitesPreparingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments reçus',
      one: '1 élément reçu',
      zero: 'Aucun élément reçu pour l\'instant',
    );
    return '$_temp0';
  }

  @override
  String get sitesFirstSyncOffline =>
      'Pas de réseau : vos chantiers n\'ont pas encore été reçus. Connectez-vous à internet pour les préparer.';

  @override
  String get sitesSearchHint => 'Rechercher un chantier';

  @override
  String get sitesShowArchived => 'Afficher les archivés';

  @override
  String get sitesNoResult => 'Aucun chantier ne correspond.';

  @override
  String get sitesCurrentBadge => 'Chantier courant';

  @override
  String get sitesArchivedBadge => 'Archivé';

  @override
  String sitesDataFrom(String when) {
    return 'Données du $when';
  }

  @override
  String get sitesChooseTitle => 'Choisir un chantier';

  @override
  String get sitesChooseRequired =>
      'Choisissez votre chantier avant de faire une saisie.';

  @override
  String get sitesCurrentRemoved =>
      'Votre chantier courant ne vous est plus affecté. Choisissez-en un autre.';

  @override
  String get siteInfoTitle => 'Informations';

  @override
  String get siteType => 'Type d\'ouvrage';

  @override
  String get siteTypeSchool => 'École';

  @override
  String get siteTypeHousing => 'Logements';

  @override
  String get siteTypePublicFacility => 'Équipement public';

  @override
  String get siteTypeOther => 'Autre';

  @override
  String get siteWilaya => 'Wilaya';

  @override
  String get siteCommune => 'Commune';

  @override
  String get siteCoordinates => 'Coordonnées GPS';

  @override
  String get siteOwner => 'Maître d\'ouvrage';

  @override
  String get siteContractNumber => 'N° de marché';

  @override
  String get siteContractAmount => 'Montant';

  @override
  String get siteDelay => 'Délai';

  @override
  String siteDelayDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String get siteOds => 'ODS de démarrage';

  @override
  String get siteEndDate => 'Fin contractuelle';

  @override
  String get siteToDefine => 'À définir';

  @override
  String get siteZonesTitle => 'Zones';

  @override
  String get siteNoZones => 'Aucune zone pour ce chantier.';

  @override
  String get siteMembersTitle => 'Personnes affectées';

  @override
  String siteCreatedBy(String name, String when) {
    return 'Créé par $name le $when';
  }

  @override
  String siteUpdatedBy(String name, String when) {
    return 'Modifié par $name le $when';
  }

  @override
  String get siteNotFound => 'Chantier introuvable.';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleDirection => 'Direction';

  @override
  String get roleConducteurTravaux => 'Conducteur de travaux';

  @override
  String get roleAchats => 'Achats';

  @override
  String get roleChefChantier => 'Chef de chantier';

  @override
  String get roleChefEquipe => 'Chef d\'équipe';

  @override
  String get roomTypeClassroom => 'Classe';

  @override
  String get roomTypeCorridor => 'Couloir';

  @override
  String get roomTypeCanteen => 'Cantine';

  @override
  String get roomTypeRefectory => 'Réfectoire';

  @override
  String get roomTypeKitchen => 'Cuisine';

  @override
  String get roomTypeOffice => 'Bureau';

  @override
  String get roomTypeSanitary => 'Sanitaires';

  @override
  String get roomTypeTechnicalRoom => 'Local technique';

  @override
  String get roomTypeFacade => 'Façade';

  @override
  String get roomTypeOther => 'Autre';

  @override
  String get zonePendingBadge => 'En attente d\'envoi';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsAccount => 'Compte';

  @override
  String get siteNewZone => 'Nouvelle zone';

  @override
  String get zoneAddButton => '+ Zone';

  @override
  String get zoneAddTitle => 'Ajouter une zone';

  @override
  String get zoneBlock => 'Bloc';

  @override
  String get zoneBlockNew => 'Nouveau bloc';

  @override
  String get zoneBlockNewLabel => 'Nom du bloc';

  @override
  String get zoneElevation => 'Cote';

  @override
  String get zoneElevationOther => 'Autre cote';

  @override
  String get zoneElevationNone => 'Sans cote';

  @override
  String get zoneElevationUnit => 'en mètres';

  @override
  String get zoneElevationLabel => 'Cote (m)';

  @override
  String zoneElevationHelp(String min, String max) {
    return 'En mètres, de $min à $max.';
  }

  @override
  String get zoneElevationInvalid =>
      'Cote invalide : chiffres seulement (par exemple 3,4).';

  @override
  String zoneElevationOutOfRange(String min, String max) {
    return 'La cote doit être comprise entre $min et $max m.';
  }

  @override
  String get zoneRoomType => 'Type de local';

  @override
  String get zoneRoomNone => 'Aucun local';

  @override
  String get zoneRoomNumber => 'Numéro';

  @override
  String get zoneRoomNumberMore => 'Numéro suivant';

  @override
  String get zoneRoomNumberLess => 'Numéro précédent';

  @override
  String get zoneRoomLabel => 'Libellé du local';

  @override
  String get zoneRoomLabelRequired => 'Précisez le local.';

  @override
  String get zoneBlockRequired => 'Choisissez ou créez un bloc.';

  @override
  String get zoneSave => 'Enregistrer';

  @override
  String get zoneSavedPending => 'Zone enregistrée. En attente d\'envoi.';

  @override
  String get zoneExists => 'Cette zone existe déjà.';

  @override
  String get zoneSearchHint => 'Rechercher (par exemple « cl 02 »)';

  @override
  String get zonePickerTitle => 'Choisir une zone';

  @override
  String get zonePickerConfirm => 'Valider';

  @override
  String get zonePickerNone => 'Non précisée';

  @override
  String get zonePickerNoResult => 'Aucune zone ne correspond.';

  @override
  String get pendingTitle => 'Envois en attente';

  @override
  String get pendingEmpty => 'Rien à envoyer. Tout est à jour.';

  @override
  String pendingSavedAt(String when) {
    return 'Saisi le $when';
  }

  @override
  String get pendingStatusPending => 'En attente d\'envoi';

  @override
  String get pendingStatusSending => 'Envoi en cours';

  @override
  String get pendingStatusToCheck => 'À vérifier';

  @override
  String get pendingEntityZone => 'Zone';

  @override
  String get pendingCorrect => 'Corriger';

  @override
  String get pendingAbandon => 'Abandonner';

  @override
  String get pendingAbandonTitle => 'Abandonner cette saisie ?';

  @override
  String get pendingAbandonBody =>
      'Elle sera supprimée de ce téléphone. Cette action est définitive.';

  @override
  String pendingReason(String reason) {
    return 'Motif : $reason';
  }

  @override
  String get pendingSyncFailed =>
      'La synchronisation n\'a pas abouti. Vos saisies sont conservées.';

  @override
  String get requestStatusRequested => 'Demandée';

  @override
  String get requestStatusValidated => 'Validée';

  @override
  String get requestStatusRejected => 'Refusée';

  @override
  String get requestStatusOrdered => 'Commandée';

  @override
  String get requestStatusPartiallyDelivered => 'Livrée partiellement';

  @override
  String get requestStatusDelivered => 'Livrée';

  @override
  String get requestStatusReceived => 'Réceptionnée';

  @override
  String get requestStatusCancelled => 'Annulée';

  @override
  String get priorityNormal => 'Normale';

  @override
  String get priorityUrgent => 'Urgente';

  @override
  String get priorityBlocking => 'Bloquante';

  @override
  String get deliveryStatusRecorded => 'Enregistrée';

  @override
  String get deliveryStatusCancelled => 'Annulée';

  @override
  String get conformityConform => 'Conforme';

  @override
  String get conformityWithReserve => 'Avec réserve';

  @override
  String get unitPiece => 'u';

  @override
  String get unitLinearMeter => 'ml';

  @override
  String get unitSquareMeter => 'm²';

  @override
  String get unitCubicMeter => 'm³';

  @override
  String get unitKilogram => 'kg';

  @override
  String get unitTonne => 'T';

  @override
  String get unitBag => 'sac';

  @override
  String get unitLiter => 'L';

  @override
  String get unitHour => 'h';

  @override
  String get unitDay => 'j';

  @override
  String get unitManDay => 'pers·j';

  @override
  String get unitLumpSum => 'forfait';

  @override
  String get productCategoryBinders => 'Liants';

  @override
  String get productCategorySteel => 'Acier';

  @override
  String get productCategoryMasonry => 'Maçonnerie';

  @override
  String get productCategoryAggregates => 'Granulats';

  @override
  String get productCategoryAdmixtures => 'Adjuvants';

  @override
  String get productCategoryFinishingWorks => 'Second œuvre';

  @override
  String get productCategoryOther => 'Autre';

  @override
  String get reasonAlreadyOrdered => 'Déjà commandé';

  @override
  String get reasonStockSufficient => 'Stock suffisant sur le chantier';

  @override
  String get reasonQuantityToReview => 'Quantité à revoir';

  @override
  String get reasonOverBudget => 'Hors budget';

  @override
  String get reasonEntryError => 'Erreur de saisie';

  @override
  String get reasonNoLongerNeeded => 'Plus besoin';

  @override
  String get reasonDuplicate => 'Doublon';

  @override
  String get reasonSupplierUnavailable => 'Fournisseur indisponible';

  @override
  String get reasonPriceRefused => 'Prix refusé';

  @override
  String get reasonSupplierWillNotDeliver =>
      'Le fournisseur ne livrera pas le reste';

  @override
  String get reasonQuantitySufficient => 'Quantité suffisante';

  @override
  String get reasonDoubleEntry => 'Saisie en double';

  @override
  String get reasonQuantityError => 'Erreur de quantité';

  @override
  String get reasonRefusedAtReception => 'Refusée à la réception';

  @override
  String get reasonQuantityMissing => 'Quantité manquante';

  @override
  String get reasonDamagedProduct => 'Produit abîmé';

  @override
  String get reasonWrongProduct => 'Mauvais produit';

  @override
  String get reasonOther => 'Autre';

  @override
  String get materialNumberPending => 'Numéro en attente';

  @override
  String get materialToConfirm => 'À confirmer';

  @override
  String materialOverdueDays(String days) {
    return 'En retard de $days j';
  }

  @override
  String get requestsTitle => 'Demandes de matériaux';

  @override
  String get requestNew => 'Nouvelle demande';

  @override
  String get requestNewShort => '+ Demande';

  @override
  String get requestsOpen => 'Demandes';

  @override
  String get approvalsTitle => 'À valider';

  @override
  String get approvalsEmpty => 'Aucune demande à valider.';

  @override
  String get requestsViewToFollow => 'À suivre';

  @override
  String get requestsViewReceived => 'Terminées';

  @override
  String get requestsViewClosed => 'Refusées et annulées';

  @override
  String get requestsViewArchived => 'Archivées';

  @override
  String get requestsMine => 'Mes demandes';

  @override
  String get requestsAll => 'Toutes';

  @override
  String get requestsEmpty => 'Aucune demande ici.';

  @override
  String get requestsSearchHint => 'Rechercher (DEM-014, ciment…)';

  @override
  String get requestPendingSend => 'En attente d\'envoi';

  @override
  String get requestNeedsCheck => 'À vérifier';

  @override
  String requestNeededBy(String date) {
    return 'Pour le $date';
  }

  @override
  String get requestFormProduct => 'Matériau';

  @override
  String get requestFormSearchHint => 'Chercher un matériau';

  @override
  String get requestFormNoProduct => 'Aucun matériau trouvé.';

  @override
  String get requestFormTopProducts => 'Les plus demandés';

  @override
  String get requestFormOtherProduct => 'Autre produit';

  @override
  String get requestFormFreeName => 'Nom du matériau';

  @override
  String get requestFormFreeNameInvalid => 'Entrez 3 à 100 caractères.';

  @override
  String get requestFormQuantity => 'Quantité';

  @override
  String get requestFormUnit => 'Unité';

  @override
  String get requestFormZone => 'Zone';

  @override
  String get requestFormZoneOther => 'Autre zone';

  @override
  String get requestFormNeededBy => 'Pour le';

  @override
  String get requestFormTomorrow => 'Demain';

  @override
  String requestFormInDays(String days) {
    return '+ $days jours';
  }

  @override
  String get requestFormNextWeek => 'Semaine prochaine';

  @override
  String get requestFormOtherDate => 'Autre date';

  @override
  String get requestFormPriority => 'Urgence';

  @override
  String get requestFormNote => 'Remarque (facultatif)';

  @override
  String get requestFormSend => 'Envoyer';

  @override
  String get requestFormSendAnother =>
      'Envoyer et ajouter un produit à la demande';

  @override
  String get requestDetailOtherLines => 'Autres produits de la demande';

  @override
  String get requestFormPastDate => 'Cette date est déjà passée.';

  @override
  String get requestFormSendAnyway => 'Envoyer quand même';

  @override
  String requestFormDuplicate(String number) {
    return '$number est déjà ouverte pour ce matériau et cette zone.';
  }

  @override
  String get requestFormSeeDuplicate => 'Voir la demande';

  @override
  String get requestFormOtherRequest => 'C\'est une autre demande';

  @override
  String get requestSaved => 'Demande enregistrée. En attente d\'envoi.';

  @override
  String get requestEditTitle => 'Corriger la demande';

  @override
  String get requestEditSave => 'Enregistrer';

  @override
  String get requestEditNothing => 'Aucune modification.';

  @override
  String get requestEditProductLocked =>
      'Le matériau ne se corrige pas : annulez la demande puis recréez-la.';

  @override
  String get requestEditBusy =>
      'Cette saisie est en cours d\'envoi. Réessayez dans un instant.';

  @override
  String get requestDetailHistory => 'Historique';

  @override
  String requestDetailRequestedBy(String name) {
    return 'Demandée par $name';
  }

  @override
  String get requestDetailZone => 'Zone';

  @override
  String get requestDetailNote => 'Remarque';

  @override
  String get requestDetailReason => 'Motif';

  @override
  String get requestDetailReceived => 'Reçu';

  @override
  String get requestDetailRemaining => 'Reste';

  @override
  String get requestDetailVariance => 'Écart';

  @override
  String requestDetailDuplicate(String number) {
    return 'Doublon possible de $number';
  }

  @override
  String get requestDetailNotFound =>
      'Cette demande n\'est plus sur ce téléphone.';

  @override
  String requestDetailSavedAt(String when) {
    return 'Saisie le $when';
  }

  @override
  String get requestZoneNone => 'Non précisée';

  @override
  String get requestActionEdit => 'Corriger';

  @override
  String get requestActionCancel => 'Annuler la demande';

  @override
  String get requestCancelTitle => 'Annuler cette demande ?';

  @override
  String get requestCancelConfirm => 'Annuler la demande';

  @override
  String get requestCancelKeep => 'Garder la demande';

  @override
  String get requestReasonTitle => 'Motif';

  @override
  String get requestReasonNoteLabel => 'Précisez le motif';

  @override
  String get requestReasonNoteRequired => 'Précisez le motif (Autre).';

  @override
  String get requestReasonRequired => 'Choisissez un motif.';

  @override
  String get requestActionQueued => 'Enregistré. En attente d\'envoi.';

  @override
  String get requestActionAlreadyQueued =>
      'Une action est déjà en attente d\'envoi pour cette demande.';

  @override
  String get approvalApprove => 'Valider';

  @override
  String get approvalReject => 'Refuser';

  @override
  String get approvalAdjust => 'Autre quantité';

  @override
  String get approvalAdjustTitle => 'Valider avec une autre quantité';

  @override
  String get approvalAdjustConfirm => 'Valider cette quantité';

  @override
  String get approvalPending => 'Validation en attente d\'envoi';

  @override
  String get approvalRejectTitle => 'Refuser la demande';

  @override
  String get approvalRejectConfirm => 'Refuser';

  @override
  String get historyCreated => 'Demande créée';

  @override
  String get historyEdited => 'Demande modifiée';

  @override
  String get historyApproved => 'Validée';

  @override
  String get historyQuantityAdjusted => 'Quantité ajustée';

  @override
  String get historyRejected => 'Refusée';

  @override
  String get historyCancelled => 'Annulée';

  @override
  String get historyReceived => 'Réceptionnée';

  @override
  String historyStatusChange(String fromStatus, String toStatus) {
    return '$fromStatus → $toStatus';
  }

  @override
  String historyBy(String name) {
    return 'par $name';
  }

  @override
  String get fieldQuantity => 'Quantité';

  @override
  String get fieldZone => 'Zone';

  @override
  String get fieldNeededBy => 'Pour le';

  @override
  String get fieldPriority => 'Urgence';

  @override
  String get fieldNote => 'Remarque';

  @override
  String get fieldProduct => 'Matériau';

  @override
  String fieldChange(String field, String newValue, String oldValue) {
    return '$field : $oldValue → $newValue';
  }

  @override
  String get fieldEmpty => 'vide';

  @override
  String get pendingEntityRequest => 'Demande de matériau';

  @override
  String get pendingView => 'Voir';

  @override
  String get conflictTitle => 'À vérifier';

  @override
  String get conflictIntro =>
      'Le serveur garde sa version. Rien n\'est supprimé tant que vous n\'avez pas choisi.';

  @override
  String get conflictYourVersion => 'Votre version';

  @override
  String get conflictServerVersion => 'Version du serveur';

  @override
  String conflictFieldsInDisagreement(String fields) {
    return 'Champs en désaccord : $fields';
  }

  @override
  String conflictYourAction(String action) {
    return 'Votre action : $action';
  }

  @override
  String get conflictActionApprove => 'valider';

  @override
  String get conflictActionReject => 'refuser';

  @override
  String get conflictActionCancel => 'annuler';

  @override
  String get conflictActionReceive => 'réceptionner';

  @override
  String get cashConflictActionResubmit => 'renvoyer';

  @override
  String get cashConflictActionMove => 'mettre sur une autre caisse';

  @override
  String get cashConflictActionConfirm => 'confirmer';

  @override
  String get cashConflictActionDispute => 'contester';

  @override
  String get cashConflictActionRemovePhoto => 'retirer un justificatif';

  @override
  String conflictServerStatus(String status) {
    return 'Statut sur le serveur : $status';
  }

  @override
  String get conflictKeepServer => 'Garder la version du serveur';

  @override
  String get conflictRedo => 'Refaire ma modification';

  @override
  String get conflictCreateNew => 'Créer une nouvelle demande avec mes valeurs';

  @override
  String get conflictCorrect => 'Corriger ma saisie';

  @override
  String get conflictKeepServerTitle => 'Garder la version du serveur ?';

  @override
  String get conflictKeepServerBody =>
      'Votre saisie sera supprimée de ce téléphone. Cette action est définitive.';

  @override
  String get conflictGone => 'Cette saisie n\'est plus à vérifier.';

  @override
  String get deliveriesTitle => 'Livraisons';

  @override
  String get toReceiveTitle => 'À recevoir';

  @override
  String get toReceptionTitle => 'À réceptionner';

  @override
  String get homeDeliveriesTitle => 'Livraisons et réception';

  @override
  String get toReceiveEmpty => 'Aucune commande à recevoir.';

  @override
  String get toReceiveSearchHint =>
      'Rechercher (fournisseur, matériau, DEM-014)';

  @override
  String toReceiveExpectedOn(String date) {
    return 'Prévue le $date';
  }

  @override
  String get toReceiveNoDate => 'Date prévue non indiquée';

  @override
  String toReceiveRemaining(String quantity) {
    return 'Reste : $quantity';
  }

  @override
  String get toReceiveWithoutRequest => 'Livraison sans demande';

  @override
  String get receiveFilterAll => 'Toutes';

  @override
  String get receiveFilterToday => 'Aujourd\'hui';

  @override
  String get receiveFilterWeek => 'Cette semaine';

  @override
  String get receiveFilterLate => 'En retard';

  @override
  String get toReceptionEmpty => 'Aucune demande à réceptionner.';

  @override
  String get toReceptionAction => 'Réceptionner';

  @override
  String receiveNowPrompt(String number) {
    return '$number est livrée. Réceptionner maintenant ?';
  }

  @override
  String get receiveNowYes => 'Réceptionner';

  @override
  String get receiveNowLater => 'Plus tard';

  @override
  String get deliveryNewTitle => 'Recevoir une livraison';

  @override
  String get deliveryNoRequestTitle => 'Livraison sans demande';

  @override
  String get deliveryEditTitle => 'Corriger la livraison';

  @override
  String get deliveryFormSupplier => 'Fournisseur';

  @override
  String get deliveryFormOtherSupplier => 'Autre fournisseur';

  @override
  String get deliveryFormSupplierName => 'Nom du fournisseur';

  @override
  String get deliveryFormSupplierInvalid => 'Entrez 3 à 100 caractères.';

  @override
  String get deliveryFormQuantity => 'Quantité reçue';

  @override
  String get deliveryFormDate => 'Date de livraison';

  @override
  String get deliveryFormToday => 'Aujourd\'hui';

  @override
  String get deliveryFormYesterday => 'Hier';

  @override
  String get deliveryFormOtherDate => 'Autre date';

  @override
  String get deliveryFormNote => 'N° du bon de livraison (facultatif)';

  @override
  String get deliveryFormConformity => 'Conformité';

  @override
  String get deliveryFormReserveReason => 'Motif de la réserve';

  @override
  String get deliveryFormReserveNote => 'Précisez la réserve';

  @override
  String get deliveryFormReserveRequired =>
      'Choisissez le motif de la réserve.';

  @override
  String get deliveryFormPhotos => 'Photos du bon';

  @override
  String get deliveryFormSave => 'Enregistrer la livraison';

  @override
  String get deliveryFormBeforeRequest =>
      'Cette date est antérieure à la demande.';

  @override
  String deliveryAnnouncePartial(String quantity) {
    return 'Livraison partielle : il restera $quantity';
  }

  @override
  String get deliveryAnnounceComplete => 'Livraison complète';

  @override
  String deliveryAnnounceSurplus(String quantity, String percent) {
    return 'Surplus de +$quantity (+$percent %)';
  }

  @override
  String deliveryDuplicateNote(String number) {
    return 'Ce bon est déjà saisi : $number.';
  }

  @override
  String get deliveryDuplicateSee => 'Voir la livraison';

  @override
  String get deliveryDuplicateOther => 'C\'est une autre livraison';

  @override
  String get deliverySaved => 'Livraison enregistrée. En attente d\'envoi.';

  @override
  String get deliveryProductLocked => 'Le matériau est celui de la demande.';

  @override
  String get deliveryProductNeeded => 'Choisissez le matériau.';

  @override
  String get photoAdd => 'Photographier le bon';

  @override
  String get photoRetake => 'Reprendre';

  @override
  String get photoKeep => 'Garder';

  @override
  String photoMax(String max) {
    return '$max photos au maximum.';
  }

  @override
  String photoCountLabel(String count) {
    return 'Photos : $count';
  }

  @override
  String get photoErrorNotImage => 'Ce fichier n\'est pas une image JPEG.';

  @override
  String get photoErrorTooLarge => 'Cette photo est trop lourde. Reprenez-la.';

  @override
  String get photoErrorUnreadable => 'Photo illisible. Reprenez-la.';

  @override
  String get photoErrorNoCamera => 'Aucun appareil photo disponible.';

  @override
  String get photoPendingSend => 'Photo en attente d\'envoi';

  @override
  String photoPendingSendCount(String count) {
    return 'Photo en attente d\'envoi ($count)';
  }

  @override
  String get photoUploaded => 'Envoyée';

  @override
  String get photoShow => 'Afficher la photo';

  @override
  String get photoHide => 'Masquer';

  @override
  String get photoNeedsNetwork => 'Réseau nécessaire pour afficher la photo.';

  @override
  String get photoNotFound => 'Photo introuvable.';

  @override
  String photoFileProblem(String reason) {
    return 'Fichier à vérifier : $reason';
  }

  @override
  String get photoAbandon => 'Abandonner la photo';

  @override
  String get photoAbandonBody =>
      'Cette photo sera supprimée de ce téléphone. Cette action est définitive.';

  @override
  String get deliveriesEmpty => 'Aucune livraison ici.';

  @override
  String get deliveriesSearchHint => 'Rechercher (LIV-006, ciment…)';

  @override
  String get deliveriesFilterAll => 'Toutes';

  @override
  String get deliveriesFilterUnattached => 'Non rattachées';

  @override
  String get deliveriesFilterReserve => 'Avec réserve';

  @override
  String get deliveriesFilterNoteMissing => 'BL manquant';

  @override
  String get deliveryUnattachedBadge => 'Non rattachée';

  @override
  String get deliveryNoteMissingBadge => 'BL manquant';

  @override
  String get deliveryDetailNotFound =>
      'Cette livraison n\'est plus sur ce téléphone.';

  @override
  String get deliveryDetailQuantity => 'Quantité';

  @override
  String get deliveryDetailInRequest => 'Équivalent dans la demande';

  @override
  String get deliveryDetailSupplier => 'Fournisseur';

  @override
  String get deliveryDetailRequest => 'Demande';

  @override
  String get deliveryDetailDate => 'Date de livraison';

  @override
  String get deliveryDetailNote => 'Bon n°';

  @override
  String get deliveryDetailReserve => 'Réserve';

  @override
  String get deliveryDetailCancelReason => 'Motif d\'annulation';

  @override
  String get deliveryDetailUnattachedReason => 'Pourquoi non rattachée';

  @override
  String get deliveryDetailPhotos => 'Photos du bon';

  @override
  String get deliveryDetailNoPhotos => 'Aucune photo.';

  @override
  String deliveryDetailSavedAt(String when) {
    return 'Saisie le $when';
  }

  @override
  String get deliveryActionEdit => 'Corriger';

  @override
  String get deliveryActionCancel => 'Annuler la livraison';

  @override
  String get deliveryCancelTitle => 'Annuler cette livraison ?';

  @override
  String get deliveryCancelConfirm => 'Annuler la livraison';

  @override
  String get deliveryAttachInfo =>
      'Pour rattacher cette livraison à une demande, il faut du réseau : faites-le depuis le bureau ou une fois connecté.';

  @override
  String get unattachedNoRequestChosen => 'Aucune demande choisie';

  @override
  String get unattachedRequestNotOpen => 'La demande n\'était plus ouverte';

  @override
  String get unattachedRequestMissing => 'Demande introuvable';

  @override
  String get requestDetailDeliveries => 'Livraisons';

  @override
  String get requestDetailSupplier => 'Fournisseur';

  @override
  String requestDetailExpected(String date) {
    return 'Livraison prévue le $date';
  }

  @override
  String get requestActionReceive => 'Recevoir une livraison';

  @override
  String get requestActionReception => 'Réceptionner';

  @override
  String get supplierCall => 'Appeler le fournisseur';

  @override
  String get supplierCallNeedsNetwork =>
      'Réseau nécessaire pour afficher le numéro.';

  @override
  String get supplierCallNoNumber =>
      'Aucun numéro enregistré pour ce fournisseur.';

  @override
  String supplierCallTitle(String name) {
    return 'Fournisseur : $name';
  }

  @override
  String get supplierCallDial => 'Appeler';

  @override
  String get supplierCallClose => 'Fermer';

  @override
  String get supplierCallNoApp => 'Impossible d\'ouvrir le téléphone.';

  @override
  String get historyDeliveryRegistered => 'Livraison enregistrée';

  @override
  String get historyDeliveryEdited => 'Livraison corrigée';

  @override
  String get historyDeliveryCancelled => 'Livraison annulée';

  @override
  String get historyDeliveryAttached => 'Livraison rattachée';

  @override
  String get historyStatusRecomputed => 'Statut recalculé';

  @override
  String get historyPhotoAdded => 'Photo ajoutée';

  @override
  String get historyOrdered => 'Commandée';

  @override
  String get fieldDeliveryDate => 'Date de livraison';

  @override
  String get fieldDeliveryNote => 'Bon n°';

  @override
  String get fieldConformity => 'Conformité';

  @override
  String get fieldReserveReason => 'Motif de la réserve';

  @override
  String get fieldReserveNote => 'Remarque de réserve';

  @override
  String get fieldOrderNumber => 'Bon de commande';

  @override
  String get historySubStatusChanged => 'Sous-statut modifié';

  @override
  String get fieldSubStatus => 'Sous-statut';

  @override
  String get errorSousStatutExistant =>
      'Un sous-statut de même nom existe déjà pour ce statut.';

  @override
  String get errorSousStatutUtilise =>
      'Des demandes portent ce sous-statut : désactivez-le.';

  @override
  String get errorSousStatutIncompatible =>
      'Ce sous-statut ne correspond pas au statut de la demande.';

  @override
  String get errorSousStatutInactif => 'Ce sous-statut est désactivé.';

  @override
  String get pendingEntityDelivery => 'Livraison';

  @override
  String get pendingEntityPhoto => 'Photo du bon';

  @override
  String get conflictRequestNotComplete =>
      'La demande n\'est plus complète : votre réception n\'a pas été enregistrée.';

  @override
  String get conflictDeliveryCancelled =>
      'Cette livraison a été annulée entre-temps.';

  @override
  String get conflictDeliveryRequestClosed =>
      'La demande est déjà réceptionnée : ses livraisons ne se modifient plus.';

  @override
  String conflictServerDeliveryStatus(String status) {
    return 'Statut de la livraison sur le serveur : $status';
  }

  @override
  String conflictYourPhoto(String when) {
    return 'Photo du bon prise le $when';
  }

  @override
  String get pendingPhotosTitle => 'Photos à envoyer';

  @override
  String get pendingPhotosRefused => 'Photo refusée par le serveur';

  @override
  String get errorErreurTemporaire =>
      'Le serveur est occupé un instant. Rien n\'a été enregistré : réessayez.';

  @override
  String get historyUnavailableOffline => 'Historique indisponible hors ligne.';

  @override
  String get errorModeleExistant => 'Un modèle de même nom existe déjà.';

  @override
  String allDeliveredAction(String number) {
    return 'Tout livré ($number)';
  }

  @override
  String allDeliveredTitle(String number) {
    return 'Tout livré · $number';
  }

  @override
  String get allDeliveredIntro =>
      'Quantités restantes préremplies : corrigez les écarts et décochez ce qui n\'est pas arrivé. Une réserve se saisit commande par commande.';

  @override
  String allDeliveredSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enregistrer $count livraisons',
      one: 'Enregistrer la livraison',
    );
    return '$_temp0';
  }

  @override
  String allDeliveredSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count livraisons enregistrées. En attente d\'envoi.',
      one: 'Livraison enregistrée. En attente d\'envoi.',
    );
    return '$_temp0';
  }

  @override
  String get requestDetailOrderNumber => 'Bon de commande';

  @override
  String get requestActionDuplicate => 'Dupliquer';

  @override
  String get cashBoxesTitle => 'Mes caisses';

  @override
  String get cashBoxesEmpty => 'Aucune caisse pour le moment.';

  @override
  String get cashBoxStatusOpen => 'Ouverte';

  @override
  String get cashBoxStatusClosed => 'Fermée';

  @override
  String get cashBoxBalanceLabel => 'Solde';

  @override
  String get cashBoxAvailableLabel => 'Disponible';

  @override
  String get cashMarkNegative => 'Solde négatif';

  @override
  String get cashMarkOverdraft => 'Découvert';

  @override
  String get cashMarkLowBalance => 'Solde faible';

  @override
  String get cashMarkPendingConfirmation => 'Remise à confirmer';

  @override
  String get cashMarkHolderDisabled => 'Compte désactivé';

  @override
  String get cashNewExpense => 'Nouvelle dépense';

  @override
  String get cashExpenseStatusSubmitted => 'Envoyée';

  @override
  String get cashExpenseStatusNeedsInfo => 'À corriger';

  @override
  String get cashExpenseStatusApproved => 'Validée';

  @override
  String get cashExpenseStatusRejected => 'Refusée';

  @override
  String get cashExpenseStatusCancelled => 'Annulée';

  @override
  String get cashTransferKindFunding => 'Remise reçue';

  @override
  String get cashTransferKindReturn => 'Restitution';

  @override
  String get cashTransferStatusAwaitingConfirmation => 'À confirmer';

  @override
  String get cashTransferStatusConfirmed => 'Confirmée';

  @override
  String get cashTransferStatusDisputed => 'Contestée';

  @override
  String get cashTransferStatusCancelled => 'Annulée';

  @override
  String get cashReasonVendorWithoutReceipt => 'Fournisseur sans facture';

  @override
  String get cashReasonPrivateTransporter => 'Transporteur privé';

  @override
  String get cashReasonReceiptLost => 'Justificatif perdu';

  @override
  String get cashReasonPaidInHand => 'Payé en main';

  @override
  String get cashReasonEntryError => 'Erreur de saisie';

  @override
  String get cashReasonDuplicate => 'Doublon';

  @override
  String get cashReasonGoodsReturned => 'Marchandise rendue';

  @override
  String get cashReasonWrongBox => 'Mauvaise caisse';

  @override
  String get cashReasonWrongAmount => 'Montant erroné';

  @override
  String get cashReasonNothingReceived => 'Rien reçu';

  @override
  String get cashReasonOther => 'Autre';

  @override
  String get cashBoxDetailExpensesTitle => 'Dépenses';

  @override
  String get cashBoxDetailTransfersTitle => 'Remises et restitutions';

  @override
  String get cashExpensesEmpty => 'Aucune dépense.';

  @override
  String get cashTransfersEmpty => 'Aucune remise.';

  @override
  String get cashExpenseFormTitle => 'Nouvelle dépense';

  @override
  String get cashExpenseFormAmount => 'Montant';

  @override
  String get cashExpenseFormAmountInvalid =>
      'Entrez un montant valide, en DZD.';

  @override
  String get cashExpenseFormDate => 'Date';

  @override
  String get cashExpenseFormCategory => 'Catégorie';

  @override
  String get cashExpenseFormCategoryRequired => 'Choisissez une catégorie.';

  @override
  String get cashExpenseFormBeneficiary => 'Bénéficiaire';

  @override
  String get cashExpenseFormBeneficiaryRequired =>
      'Indiquez la personne payée.';

  @override
  String get cashExpenseFormNote => 'Remarque';

  @override
  String get cashExpenseFormNoteRequired =>
      'Une remarque est obligatoire pour cette catégorie.';

  @override
  String get cashExpenseFormPhotos => 'Justificatif';

  @override
  String get cashExpenseFormTakePhoto => 'Photographier le justificatif';

  @override
  String get cashExpenseFormNoPhoto => 'Sans justificatif';

  @override
  String get cashExpenseFormNoProofReason =>
      'Motif de l\'absence de justificatif';

  @override
  String get cashExpenseFormNoProofReasonRequired =>
      'Ajoutez une photo ou choisissez un motif.';

  @override
  String get cashExpenseFormSave => 'Enregistrer';

  @override
  String get cashExpenseSavedPending =>
      'Dépense enregistrée. En attente d\'envoi.';

  @override
  String get cashExpensePhotoLabel => 'Justificatif de dépense';

  @override
  String cashExpenseTooManyPhotos(int max) {
    return 'Trop de justificatifs ($max au maximum).';
  }

  @override
  String get cashExpenseFormEditTitle => 'Corriger la dépense';

  @override
  String get cashExpenseActionCorrect => 'Corriger';

  @override
  String get cashExpenseActionCancel => 'Annuler';

  @override
  String get cashExpenseActionResubmit => 'Renvoyer';

  @override
  String get cashExpenseActionAddPhoto => 'Ajouter un justificatif';

  @override
  String get cashExpenseCancelReasonTitle => 'Motif de l\'annulation';

  @override
  String get cashExpenseCancelConfirm => 'Annuler la dépense';

  @override
  String get cashExpenseCancelled => 'Dépense annulée. En attente d\'envoi.';

  @override
  String get cashExpenseResubmitTitle => 'Renvoyer la dépense';

  @override
  String get cashExpenseResubmitHint => 'Expliquez la correction apportée';

  @override
  String get cashExpenseResubmitRequired => 'Expliquez la correction apportée.';

  @override
  String get cashExpenseResubmitted => 'Dépense renvoyée. En attente d\'envoi.';

  @override
  String get cashExpenseReviewNoteLabel => 'Motif du conducteur de travaux';

  @override
  String get cashExpenseHolderReplyLabel => 'Votre réponse';

  @override
  String get cashExpensePhotosTitle => 'Justificatifs';

  @override
  String get cashExpenseNoPhotos => 'Aucun justificatif.';

  @override
  String get cashExpenseAlreadyQueued => 'Déjà en attente d\'envoi.';

  @override
  String get cashExpensePhotoAdded =>
      'Justificatif ajouté. En attente d\'envoi.';

  @override
  String get cashNewReturn => 'Nouvelle restitution';

  @override
  String get cashPaymentModeCash => 'Espèces';

  @override
  String get cashPaymentModeCheque => 'Chèque';

  @override
  String get cashPaymentModeBankTransfer => 'Virement bancaire';

  @override
  String get cashTransferPaymentModeLabel => 'Mode de paiement';

  @override
  String get cashTransferReferenceLabel => 'Référence';

  @override
  String get cashTransferActionConfirm => 'Confirmer';

  @override
  String get cashTransferActionDispute => 'Contester';

  @override
  String get cashTransferActionCancel => 'Annuler';

  @override
  String get cashTransferConfirmed => 'Alimentation confirmée.';

  @override
  String get cashTransferDisputeTitle => 'Motif de la contestation';

  @override
  String get cashTransferDisputeConfirm => 'Contester';

  @override
  String get cashTransferDisputed =>
      'Contestation enregistrée. En attente d\'envoi.';

  @override
  String get cashTransferCancelTitle => 'Annuler la restitution';

  @override
  String get cashTransferCancelHint => 'Expliquez le motif de l\'annulation';

  @override
  String get cashTransferCancelRequired =>
      'Expliquez le motif de l\'annulation.';

  @override
  String get cashTransferCancelled =>
      'Restitution annulée. En attente d\'envoi.';

  @override
  String get cashReturnFormTitle => 'Nouvelle restitution';

  @override
  String get cashReturnFormPaymentModeRequired =>
      'Choisissez un mode de paiement.';

  @override
  String get cashReturnSavedPending =>
      'Restitution enregistrée. En attente d\'envoi.';

  @override
  String get teamOnlineOnly =>
      'Surfaces et ouvriers : connexion requise. Les zones affichées viennent du téléphone.';

  @override
  String get zoneWholeBlock => 'Tout le bloc';

  @override
  String zoneBlockCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zones',
      one: '1 zone',
    );
    return '$_temp0';
  }

  @override
  String get zoneArchivedBadge => 'Archivée';

  @override
  String get zoneShowMore => 'Afficher plus';

  @override
  String get zoneAssignWorker => 'Ajouter un ouvrier';

  @override
  String get zoneNoWorker => 'Aucun ouvrier sur cette zone.';

  @override
  String get taskStatusPlanned => 'À venir';

  @override
  String get taskStatusInProgress => 'En cours';

  @override
  String get taskStatusDone => 'Terminé';

  @override
  String get taskStatusAccepted => 'Réceptionné';

  @override
  String get taskStatusCancelled => 'Annulé';

  @override
  String get taskProgressAction => 'Avancement';

  @override
  String get taskCompleteAction => 'Terminer';

  @override
  String get taskProgressTitle => 'Avancement du travail';

  @override
  String get taskProgressSaved => 'Avancement enregistré.';

  @override
  String get taskCompleteTitle => 'Terminer ce travail ?';

  @override
  String get taskCompleteBody =>
      'Il sera marqué terminé à la date d\'aujourd\'hui.';

  @override
  String get taskCompleted => 'Travail terminé.';

  @override
  String get taskAssignTitle => 'Confier un travail';

  @override
  String get taskWorker => 'Ouvrier';

  @override
  String get taskTrade => 'Métier';

  @override
  String get taskUnit => 'Unité';

  @override
  String get taskQuantity => 'Quantité';

  @override
  String get taskPlannedDate => 'Date prévue';

  @override
  String get taskWorkerRequired => 'Choisissez un ouvrier.';

  @override
  String get taskTradeRequired => 'Choisissez un métier.';

  @override
  String get taskQuantityInvalid => 'Saisissez une quantité supérieure à 0.';

  @override
  String get taskCreated => 'Travail confié.';

  @override
  String get taskNoWorkerYet =>
      'Aucun ouvrier sur ce chantier : recrutez-en un.';

  @override
  String get workersTitle => 'Ouvriers';

  @override
  String get workersOnSite => 'Sur ce chantier';

  @override
  String get workersNone => 'Aucun ouvrier affecté à ce chantier.';

  @override
  String get workersToRecruit => 'Ouvriers à recruter';

  @override
  String get workersNoneToRecruit => 'Aucun autre ouvrier disponible.';

  @override
  String get workersSearchHint => 'Rechercher un ouvrier';

  @override
  String get workerRecruit => 'Recruter';

  @override
  String get workerRecruited => 'Ouvrier affecté au chantier.';

  @override
  String get workerNew => 'Nouvel ouvrier';

  @override
  String get workerFullName => 'Nom complet';

  @override
  String get workerPhone => 'Téléphone (facultatif)';

  @override
  String get workerTrades => 'Métiers';

  @override
  String get workerNameRequired => 'Saisissez le nom.';

  @override
  String get workerTradesRequired => 'Choisissez au moins un métier.';

  @override
  String get workerCreated => 'Ouvrier créé et affecté au chantier.';

  @override
  String get workerEdit => 'Modifier l\'ouvrier';

  @override
  String get workerUpdated => 'Ouvrier modifié.';

  @override
  String get workerRemove => 'Retirer';

  @override
  String get workerRemoved => 'Ouvrier retiré du chantier.';

  @override
  String get teamSave => 'Enregistrer';

  @override
  String get teamNeedsNetwork => 'Connexion requise pour cette action.';

  @override
  String get roomTypeFloor => 'Étage';

  @override
  String get roomTypeApartment => 'Appartement';

  @override
  String get roomTypeBedroom => 'Chambre';

  @override
  String get structureCreateBlock => 'Créer un bloc (étages, appartements…)';

  @override
  String get structureAddChildren => 'Ajouter des sous-zones';

  @override
  String get structureTitleBlock => 'Nouveau bloc';

  @override
  String get structureTitleChildren => 'Sous-zones';

  @override
  String structureInside(String zone) {
    return 'Dans : $zone';
  }

  @override
  String get structureBlockName => 'Nom du bloc';

  @override
  String get structureBlockHint => 'Ex. Bloc A';

  @override
  String get structureBlockRequired => 'Le nom du bloc est obligatoire.';

  @override
  String structureLevel(int n) {
    return 'Niveau $n';
  }

  @override
  String get structureType => 'Type de zone';

  @override
  String get structureCount => 'Nombre';

  @override
  String get structureStartNumber => 'Premier numéro';

  @override
  String get structureArea => 'Superficie de chacune (m²)';

  @override
  String get structureElevationStart => 'Cote de la première (m)';

  @override
  String get structureElevationStep => 'Écart entre deux (m)';

  @override
  String get structureMoreOptions => 'Numéros et cotes';

  @override
  String get structureAddLevel => 'Ajouter un niveau à l\'intérieur';

  @override
  String get structureAddSibling =>
      'Ajouter une zone au même niveau (couloir, douche…)';

  @override
  String get structureSameLevel => 'Au même niveau que le précédent';

  @override
  String get structureNewType =>
      'Nouveau type de zone (couloir, douche, toilettes…)';

  @override
  String get structureRemoveLevel => 'Retirer ce niveau';

  @override
  String structureTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zones seront créées',
      one: '1 zone sera créée',
    );
    return '$_temp0';
  }

  @override
  String get structureTooMany => 'Trop de zones : 1 000 au maximum à la fois.';

  @override
  String get structureInvalid =>
      'Vérifiez les nombres, les superficies et les cotes.';

  @override
  String get structureSave => 'Créer les zones';

  @override
  String structureCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zones créées',
      one: '1 zone créée',
    );
    return '$_temp0';
  }

  @override
  String get structureAlreadyDone => 'Ces zones sont déjà créées.';

  @override
  String get structureNeedsNetwork =>
      'Connexion requise pour créer une structure de zones.';

  @override
  String zoneChildCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sous-zones',
      one: '1 sous-zone',
    );
    return '$_temp0';
  }

  @override
  String get zoneContents => 'Contenu';

  @override
  String get zoneNoChildren => 'Aucune sous-zone pour l\'instant.';

  @override
  String get zoneOpen => 'Ouvrir';

  @override
  String get roomTypeNew => 'Nouveau type';

  @override
  String get roomTypeNewTitle => 'Nouveau type de local';

  @override
  String get roomTypeNameFr => 'Nom en français';

  @override
  String get roomTypeNameAr => 'Nom en arabe (facultatif)';

  @override
  String get roomTypeNameRequired => 'Le nom en français est obligatoire.';

  @override
  String get roomTypeCreate => 'Créer le type';

  @override
  String get errorCategorieExistante =>
      'Une catégorie de même nom existe déjà.';

  @override
  String get errorCategorieSysteme =>
      'Cette catégorie du système ne se désactive pas et exige toujours une personne.';

  @override
  String get cashCategoriesManage => 'Gérer les catégories';

  @override
  String get cashCategoriesTitle => 'Catégories de dépense';

  @override
  String get cashCategoryNew => 'Nouvelle catégorie';

  @override
  String get cashCategoryEditTitle => 'Modifier la catégorie';

  @override
  String get cashCategoryNameFr => 'Nom en français';

  @override
  String get cashCategoryNameAr => 'Nom en arabe (facultatif)';

  @override
  String get cashCategoryRequiresPerson => 'Personne payée obligatoire';

  @override
  String get cashCategoryRequiresNote => 'Remarque obligatoire';

  @override
  String get cashCategorySave => 'Enregistrer';

  @override
  String get cashCategoryDisable => 'Désactiver';

  @override
  String get cashCategoryEnable => 'Réactiver';

  @override
  String get cashCategoryInactive => 'Désactivée';

  @override
  String get cashCategorySystem => 'Catégorie du système';

  @override
  String get cashCategoryNeedsNetwork =>
      'Connexion nécessaire pour gérer les catégories.';

  @override
  String get cashCategoryNameRequired => 'Le nom est obligatoire.';

  @override
  String get cashOpenButton => 'Nouvelle caisse';

  @override
  String get cashOpenTitle => 'Ouvrir une caisse';

  @override
  String get cashOpenHolder => 'Chef de chantier';

  @override
  String get cashOpenSite => 'Chantier';

  @override
  String get cashOpenAmount => 'Premier montant remis';

  @override
  String get cashOpenThreshold => 'Seuil « solde bas » (facultatif)';

  @override
  String get cashOpenSubmit => 'Ouvrir la caisse';

  @override
  String get cashOpenNoHolder =>
      'Aucun chef de chantier n\'a de chantier sans caisse ouverte.';

  @override
  String get cashOpenClosed =>
      'L\'ouverture de caisse est fermée sur ce serveur.';

  @override
  String get cashOpenHolderRequired => 'Choisissez un chef de chantier.';

  @override
  String get cashOpenSiteRequired => 'Choisissez un chantier.';

  @override
  String get cashOpenThresholdInvalid =>
      'Entrez un seuil valide, en DZD (0 ou plus).';

  @override
  String get cashOpenNeedsNetwork =>
      'Connexion nécessaire pour ouvrir une caisse.';

  @override
  String cashOpenDone(String box, String name) {
    return 'Caisse $box ouverte ($name). Le chef doit confirmer la remise.';
  }

  @override
  String get roomTypeNeedsNetwork =>
      'Connexion requise pour créer un type de local.';

  @override
  String get errorTypeLocalExistant => 'Un type de local porte déjà ce nom.';

  @override
  String get zoneArea => 'Superficie';

  @override
  String get zoneAreaLabel => 'Superficie (facultative)';

  @override
  String get zoneAreaHelp => 'En m², 2 décimales au plus.';

  @override
  String get zoneAreaInvalid =>
      'Superficie supérieure à 0, 2 décimales au plus.';

  @override
  String get zonePreview => 'Aperçu';

  @override
  String get zoneDuplicate => 'Dupliquer';

  @override
  String get zoneDelete => 'Supprimer';

  @override
  String get zoneDuplicateTitleBlock => 'Dupliquer le bloc';

  @override
  String get zoneDuplicateTitleZone => 'Dupliquer la zone';

  @override
  String get zoneDuplicateBlockName => 'Nom du nouveau bloc';

  @override
  String get zoneDuplicateBlockHint => 'Ex. Bloc B';

  @override
  String get zoneDuplicateBlockRequired =>
      'Le nom du nouveau bloc est obligatoire.';

  @override
  String get zoneDuplicateCount => 'Nombre de copies (1 à 50)';

  @override
  String get zoneDuplicateElevation => 'Cote de la copie (m, facultatif)';

  @override
  String get zoneDuplicateInvalid => 'Vérifiez le nombre de copies et la cote.';

  @override
  String zoneDuplicateContains(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sous-zones seront copiées avec elle.',
      one: '1 sous-zone sera copiée avec elle.',
      zero: 'Aucune sous-zone à copier.',
    );
    return '$_temp0';
  }

  @override
  String get zoneDuplicateSave => 'Dupliquer';

  @override
  String zoneDuplicated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zones copiées',
      one: '1 zone copiée',
    );
    return '$_temp0';
  }

  @override
  String get zoneNeedsNetwork =>
      'Connexion requise pour dupliquer ou supprimer une zone.';

  @override
  String get zoneDeleteTitle => 'Supprimer cette zone ?';

  @override
  String zoneDeleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'La zone et ses $count sous-zones seront supprimées.',
      one: 'La zone et sa sous-zone seront supprimées.',
      zero: 'La zone sera supprimée.',
    );
    return '$_temp0 C\'est possible tant que le travail n\'a pas commencé ; ensuite, il faut l\'archiver.';
  }

  @override
  String get zoneDeleted => 'Zone supprimée';

  @override
  String get errorZoneUtilisee =>
      'Cette zone est déjà utilisée (travaux ou demandes) : archivez-la au lieu de la supprimer.';

  @override
  String get attendanceTitle => 'Pointage';

  @override
  String get attendancePresent => 'Présent';

  @override
  String get attendanceAbsent => 'Absent';

  @override
  String get attendanceHalfDay => 'Demi-journée';

  @override
  String get attendanceLate => 'Retard';

  @override
  String attendanceToday(String date) {
    return 'Aujourd\'hui · $date';
  }

  @override
  String get attendancePreviousDay => 'Jour précédent';

  @override
  String get attendanceNextDay => 'Jour suivant';

  @override
  String attendanceDaySummary(String absent, String halfDay, String late) {
    return 'Absents : $absent · Demi-journées : $halfDay · Retards : $late';
  }

  @override
  String attendanceMonthSummary(String absent, String halfDay, String late) {
    return 'Ce mois — absences : $absent · demi-journées : $halfDay · retards : $late';
  }

  @override
  String get attendanceNoteAdd => 'Ajouter un motif';

  @override
  String get attendanceNoteTitle => 'Motif';

  @override
  String get attendanceToCheck =>
      'À vérifier : la saisie de ce téléphone n\'a pas été retenue';

  @override
  String attendanceRecordedBy(String name) {
    return 'Signalé par $name';
  }

  @override
  String get attendanceEmpty =>
      'Aucune personne sur ce chantier. Synchronisez, ou affectez des ouvriers.';

  @override
  String get pendingEntityAttendance => 'Pointage';

  @override
  String get zoneEdit => 'Modifier';

  @override
  String get zoneEditTitle => 'Modifier la zone';

  @override
  String get zoneUpdated => 'Zone modifiée.';

  @override
  String get phoneCall => 'Appeler';

  @override
  String phoneCallTooltip(String name) {
    return 'Appeler $name';
  }

  @override
  String get phoneCallNoApp => 'Aucune application ne peut passer l\'appel.';

  @override
  String get tasksTitle => 'Tâches et travail';

  @override
  String get tasksTabTasks => 'Tâches';

  @override
  String get tasksTabReport => 'Travail par ouvrier';

  @override
  String get taskNew => 'Nouvelle tâche';

  @override
  String taskEditTitle(String number) {
    return 'Modifier la tâche $number';
  }

  @override
  String get taskEmpty => 'Aucune tâche.';

  @override
  String get taskNoResults => 'Aucune tâche ne correspond aux filtres.';

  @override
  String get taskFilterZone => 'Zone';

  @override
  String get taskFilterAllZones => 'Toutes les zones';

  @override
  String get taskFilterWorker => 'Ouvrier';

  @override
  String get taskFilterAllWorkers => 'Tous les ouvriers';

  @override
  String get taskFilterAllStatuses => 'Tous';

  @override
  String get taskFiltersReset => 'Réinitialiser les filtres';

  @override
  String taskPlannedOn(String date) {
    return 'Prévue le $date';
  }

  @override
  String taskDoneOn(String date) {
    return 'Terminée le $date';
  }

  @override
  String get taskActionStart => 'Démarrer';

  @override
  String get taskActionAccept => 'Réceptionner';

  @override
  String get taskActionCancel => 'Annuler la tâche';

  @override
  String get taskActionRemove => 'Retirer l\'ouvrier';

  @override
  String get taskActionStop => 'Arrêter';

  @override
  String get taskActionEdit => 'Modifier';

  @override
  String get taskLoadMore => 'Afficher plus';

  @override
  String get taskPaid => 'Payée';

  @override
  String taskPaidPartial(int value) {
    return 'Payée à $value %';
  }

  @override
  String get taskInPayslip => 'Sur une fiche de paie';

  @override
  String get taskZonesLabel => 'Zones (plusieurs possibles)';

  @override
  String get taskZoneLabel => 'Zone';

  @override
  String get taskZonesPick => 'Choisir les zones';

  @override
  String get taskZonesSearch => 'Rechercher une zone';

  @override
  String get taskZonesNone => 'Aucune zone';

  @override
  String taskZonesChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zones choisies',
      one: '1 zone choisie',
    );
    return '$_temp0';
  }

  @override
  String get taskZonesRequired => 'Choisissez au moins une zone.';

  @override
  String taskQuantityFor(String zone) {
    return 'Quantité · $zone';
  }

  @override
  String taskAreaHint(String area) {
    return 'Superficie de la zone : $area m²';
  }

  @override
  String get taskAlreadyDone => 'Le travail est déjà terminé';

  @override
  String get taskCompletedOn => 'Date de fin';

  @override
  String get taskNote => 'Remarque (facultative)';

  @override
  String get taskWorkerWillJoin => 'Cette personne sera ajoutée à ce chantier.';

  @override
  String get taskOtherWorkers => 'Autres ouvriers';

  @override
  String get taskSiteWorkers => 'Déjà sur ce chantier';

  @override
  String taskSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches enregistrées.',
      one: '1 tâche enregistrée.',
    );
    return '$_temp0';
  }

  @override
  String get taskUpdated => 'Tâche modifiée.';

  @override
  String get taskStarted => 'Tâche démarrée.';

  @override
  String get taskCompletedMsg => 'Tâche terminée.';

  @override
  String get taskAccepted => 'Tâche réceptionnée.';

  @override
  String get taskCancelled => 'Tâche annulée.';

  @override
  String get taskRemoved => 'Ouvrier retiré de la tâche.';

  @override
  String taskCompleteDateHelp(String number) {
    return 'Date de fin de la tâche $number';
  }

  @override
  String get taskAcceptTitle => 'Réceptionner la tâche ?';

  @override
  String taskAcceptBody(String number) {
    return 'La tâche $number ne pourra plus être modifiée.';
  }

  @override
  String taskCancelTitle(String number) {
    return 'Annuler la tâche $number';
  }

  @override
  String taskStopTitle(String number) {
    return 'Arrêter la tâche $number';
  }

  @override
  String get taskCancelReason => 'Motif (obligatoire)';

  @override
  String taskRemoveTitle(String name) {
    return 'Retirer $name de la tâche ?';
  }

  @override
  String taskRemoveBody(String number) {
    return 'La tâche $number n\'a pas commencé : l\'ouvrier est retiré de la zone. Elle reste visible comme annulée.';
  }

  @override
  String get taskRemoveReason => 'Ouvrier retiré avant le début';

  @override
  String get taskOnlineOnly =>
      'Les tâches se lisent et se saisissent avec une connexion.';

  @override
  String get reportAllSite => 'Tout le chantier';

  @override
  String get reportMonth => 'Mois';

  @override
  String get reportHelp =>
      'Seules les tâches terminées ou réceptionnées comptent, à leur date de fin.';

  @override
  String get reportEmpty => 'Aucun travail terminé sur cette période.';

  @override
  String get reportTotal => 'Total du chantier sur la période';

  @override
  String get reportDone => 'Réalisé';

  @override
  String reportAccepted(String value) {
    return 'Dont réceptionné $value';
  }

  @override
  String reportTaskZoneCount(int tasks, int zones) {
    return '$tasks tâches · $zones zones';
  }

  @override
  String get reportPickMonth => 'Choisir le mois';

  @override
  String get unitsTitle => 'Unités de mesure';

  @override
  String get unitsHelp =>
      'Modifiez les noms et symboles affichés. Les codes et les conversions (sac, kg, T) ne changent pas.';

  @override
  String get unitsOnlineOnly => 'Connexion requise pour gérer les unités.';

  @override
  String get unitEditTitle => 'Modifier l\'unité';

  @override
  String get unitNameFr => 'Nom (français)';

  @override
  String get unitNameAr => 'Nom (arabe, facultatif)';

  @override
  String get unitSymbolFr => 'Symbole (français)';

  @override
  String get unitSymbolAr => 'Symbole (arabe, facultatif)';

  @override
  String get unitNameRequired => 'Le nom est obligatoire.';

  @override
  String get unitSymbolRequired => 'Le symbole est obligatoire.';

  @override
  String get unitSaved => 'Unité modifiée.';

  @override
  String get unitActivated => 'Unité activée.';

  @override
  String get unitDeactivated =>
      'Unité désactivée : elle n\'est plus proposée à la saisie.';

  @override
  String get unitInactiveBadge => 'Désactivée';

  @override
  String get errorUniteExistante => 'Une unité porte déjà ce nom.';

  @override
  String get attendanceMonthTitle => 'Récapitulatif du mois';

  @override
  String get attendancePreviousMonth => 'Mois précédent';

  @override
  String get attendanceNextMonth => 'Mois suivant';

  @override
  String get attendanceMonthNoMarks =>
      'Aucun signalement ce mois-ci : tout le monde était présent.';

  @override
  String get cashFollowTitle => 'Suivi des caisses';

  @override
  String get cashFollowBoxesTab => 'Caisses';

  @override
  String get cashFollowControlTab => 'À contrôler';

  @override
  String get cashFollowIncludeClosed => 'Afficher les caisses clôturées';

  @override
  String get cashFollowEmpty => 'Aucune caisse.';

  @override
  String get cashFollowNothingToControl => 'Aucune dépense à contrôler.';

  @override
  String get cashFollowMore => 'Voir plus';

  @override
  String cashFollowTotals(int count) {
    return 'Total ($count caisses ouvertes)';
  }

  @override
  String get cashFollowReceived => 'Reçu';

  @override
  String get cashFollowSpent => 'Dépensé';

  @override
  String get cashFollowReturned => 'Rendu';

  @override
  String get cashFollowRejected => 'Rejeté';

  @override
  String cashFollowToControl(int count) {
    return 'À contrôler ($count)';
  }

  @override
  String get cashFollowLastOperation => 'Dernière opération';

  @override
  String get cashFollowPendingTransfers => 'Remises en cours';

  @override
  String get cashFollowLedger => 'Journal';

  @override
  String get cashFollowLedgerEmpty => 'Aucune opération.';

  @override
  String get cashFollowBalanceAfter => 'Solde après';

  @override
  String get cashFollowHolder => 'Chef';

  @override
  String get cashFollowHolderReply => 'Réponse du chef';

  @override
  String get cashFollowReason => 'Motif';

  @override
  String get cashFollowReviewNote => 'Remarque du contrôle';

  @override
  String get cashFollowApprove => 'Approuver';

  @override
  String get cashFollowApproved => 'Dépense approuvée.';

  @override
  String get cashFollowRequestInfo => 'Demander un complément';

  @override
  String get cashFollowRequestInfoNote => 'Que faut-il compléter ?';

  @override
  String get cashFollowRequestInfoDone => 'Complément demandé.';

  @override
  String get cashFollowReject => 'Rejeter';

  @override
  String get cashFollowRejectIntro =>
      'Le montant revient au solde du chef, qui en reste redevable.';

  @override
  String get cashFollowRejectDone => 'Dépense rejetée.';

  @override
  String get cashFollowUndo => 'Annuler le contrôle';

  @override
  String get cashFollowUndoNote => 'Pourquoi annuler le contrôle ?';

  @override
  String get cashFollowUndone => 'Contrôle annulé.';

  @override
  String get cashReasonUnjustified => 'Non justifiée';

  @override
  String get cashReasonNotAllowed => 'Dépense non autorisée';

  @override
  String get cashExpenseMarkLargeAmount => 'Gros montant';

  @override
  String get cashExpenseMarkNoProof => 'Sans reçu';

  @override
  String get cashExpenseMarkPhotoPending => 'Photo en attente';

  @override
  String get cashExpenseMarkPossibleDuplicate => 'Doublon possible';

  @override
  String get cashExpenseMarkOld => 'Ancienne';

  @override
  String get cashFollowFund => 'Alimenter';

  @override
  String get cashFollowFundTitle => 'Alimenter la caisse';

  @override
  String get cashFollowFundAmount => 'Montant remis';

  @override
  String cashFollowFundDone(String number, String amount) {
    return 'Alimentation $number enregistrée ($amount). Le chef doit confirmer la réception.';
  }

  @override
  String get cashFollowHolderDisabled =>
      'Le chef est désactivé : on ne peut plus alimenter sa caisse.';

  @override
  String get cashFollowObservedReturn => 'Constater une restitution';

  @override
  String get cashFollowObservedReturnTitle => 'Restitution constatée';

  @override
  String get cashFollowObservedReturnNote =>
      'Pourquoi le chef n\'a-t-il pas pu la saisir ?';

  @override
  String cashFollowObservedReturnDone(String number, String amount) {
    return 'Restitution $number constatée ($amount).';
  }

  @override
  String get cashFollowTransferDate => 'Date de la remise';

  @override
  String get cashFollowTransferDateFuture =>
      'La date ne peut pas être dans le futur.';

  @override
  String get cashFollowNoteRequired => 'Une remarque est obligatoire.';

  @override
  String get cashFollowNeedsNetwork =>
      'Connexion nécessaire pour cette opération.';

  @override
  String get cashFollowThreshold => 'Seuil « solde bas »';

  @override
  String get cashFollowThresholdHelp =>
      'Laissez vide pour ne pas avoir de seuil.';

  @override
  String get cashFollowThresholdDone => 'Seuil enregistré.';

  @override
  String get cashFollowClose => 'Clôturer la caisse';

  @override
  String cashFollowCloseIntro(String name) {
    return 'Clôturer la caisse de $name ? Elle passera en lecture seule.';
  }

  @override
  String get cashFollowCloseBlocked =>
      'La clôture est impossible pour l\'instant :';

  @override
  String cashFollowCloseBalance(String amount) {
    return 'Solde à régler : $amount';
  }

  @override
  String cashFollowClosePending(String list) {
    return 'Remises à traiter : $list';
  }

  @override
  String cashFollowCloseToControl(String list) {
    return 'Dépenses à contrôler : $list';
  }

  @override
  String get cashFollowCloseReady =>
      'Rien ne bloque la clôture : le solde est nul et plus rien n\'est à confirmer ni à contrôler.';

  @override
  String get cashFollowCloseDone => 'Caisse clôturée.';

  @override
  String get cashFollowFundingCancel => 'Annuler l\'alimentation';

  @override
  String get cashFollowFundingCancelNote =>
      'Pourquoi annuler cette alimentation ?';

  @override
  String get cashFollowFundingCancelDone => 'Alimentation annulée.';

  @override
  String get cashFollowReturnConfirm => 'Confirmer la réception';

  @override
  String get cashFollowReturnConfirmDone => 'Restitution confirmée.';

  @override
  String get cashFollowReturnDispute => 'Contester la restitution';

  @override
  String get cashFollowReturnDisputeNote =>
      'Pourquoi contester cette restitution ?';

  @override
  String get cashFollowReturnDisputeDone => 'Restitution contestée.';

  @override
  String get cashFollowReturnCancel => 'Annuler la restitution';

  @override
  String get cashFollowReturnCancelNote =>
      'Pourquoi annuler cette restitution ?';

  @override
  String get cashFollowReturnCancelDone => 'Restitution annulée.';

  @override
  String get cashAdvancesTitle => 'Avances du mois';

  @override
  String get cashAdvancesHelp =>
      'Aide à saisir la retenue sur la fiche de paie : rien n\'est retenu automatiquement. Les avances rejetées sont à part.';

  @override
  String get cashAdvancesSearch => 'Rechercher une personne';

  @override
  String get cashAdvancesEmpty => 'Aucune avance ce mois-ci.';

  @override
  String cashAdvancesRejected(String amount) {
    return 'Rejetées : $amount';
  }

  @override
  String get cashAdvancesTotalAll => 'Total du mois';

  @override
  String get cashAdvancesPreviousMonth => 'Mois précédent';

  @override
  String get cashAdvancesNextMonth => 'Mois suivant';

  @override
  String get errorPrixProduitManquant =>
      'Ce produit n\'a pas de prix pour cette unité : ajoutez-le sur sa fiche.';

  @override
  String get errorProduitHorsCatalogue =>
      'Ce produit n\'est pas au catalogue : rattachez-le d\'abord.';

  @override
  String get errorPrixModifie =>
      'Le montant a changé depuis l\'aperçu : vérifiez-le puis recommencez.';

  @override
  String get errorIdentifiantExistant =>
      'Cet identifiant de connexion est déjà utilisé.';

  @override
  String get errorDernierAdministrateur =>
      'Impossible : c\'est le dernier administrateur actif.';

  @override
  String get errorRoleExistant => 'Ce nom de rôle est déjà utilisé.';

  @override
  String get errorRoleVerrouille =>
      'Les droits du rôle Admin ne se modifient pas.';

  @override
  String get errorTypeLocalUtilise =>
      'Ce type de local est utilisé ou fourni d\'office : désactivez-le plutôt.';

  @override
  String get errorTypeOuvrageExistant => 'Ce type d\'ouvrage existe déjà.';

  @override
  String get errorTypeOuvrageUtilise =>
      'Ce type d\'ouvrage est utilisé : désactivez-le plutôt.';

  @override
  String get errorPrixUniteExistant => 'Cette unité a déjà un prix par défaut.';

  @override
  String get errorMetierExistant => 'Ce métier existe déjà.';

  @override
  String get errorMetierInactif => 'Ce métier est désactivé.';

  @override
  String get errorTiersInactif => 'Cette personne est désactivée.';

  @override
  String get errorOuvrierNonAffecte =>
      'Cette personne n\'est pas affectée à ce chantier.';

  @override
  String get errorMetierNonAttribue => 'Cette personne n\'a pas ce métier.';

  @override
  String get errorZoneArchivee => 'Cette zone est archivée.';

  @override
  String get errorTacheVerrouillee =>
      'Cette tâche est réceptionnée ou annulée : elle ne se modifie plus.';

  @override
  String get errorTacheDejaPayee =>
      'Cette tâche est déjà sur une fiche de paie.';

  @override
  String get errorPaieNonConfiguree =>
      'La paie de cette personne n\'est pas réglée.';

  @override
  String get errorPourcentageInvalide =>
      'Le pourcentage est incohérent avec les parts déjà payées.';

  @override
  String get errorTarifManquant =>
      'Pas de prix unitaire pour ce métier et cette unité.';

  @override
  String get errorFichePayee =>
      'Cette fiche de paie est payée : elle ne se modifie plus.';

  @override
  String get errorMontantInvalide => 'Les retenues dépassent le montant dû.';

  @override
  String get toOrderTitle => 'À commander';

  @override
  String get toOrderEmpty => 'Aucune demande à commander.';

  @override
  String toOrderSelected(String count) {
    return '$count sélectionnée(s)';
  }

  @override
  String get toOrderOrder => 'Commander';

  @override
  String get toOrderSplit => 'Répartir par fournisseur habituel';

  @override
  String get toOrderClear => 'Tout décocher';

  @override
  String get toOrderLimit => '50 demandes au plus par commande.';

  @override
  String toOrderNeededBy(String date) {
    return 'Besoin le $date';
  }

  @override
  String get orderTitle => 'Commander';

  @override
  String get orderSplitTitle => 'Commande par fournisseur habituel';

  @override
  String get orderIntro =>
      'Les demandes choisies sont commandées sous un bon par chantier et par fournisseur.';

  @override
  String get orderSupplier => 'Fournisseur';

  @override
  String get orderSupplierFallback => 'Fournisseur à défaut';

  @override
  String get orderSupplierRequired => 'Choisissez un fournisseur.';

  @override
  String get orderSupplierLast =>
      'Dernier fournisseur utilisé pour ces produits.';

  @override
  String get orderToChoose => 'Fournisseur à choisir';

  @override
  String get orderDate => 'Date de commande';

  @override
  String get orderExpectedDate => 'Livraison prévue';

  @override
  String get orderNoDate => 'Aucune date';

  @override
  String get orderExpectedBeforeOrder =>
      'La livraison ne peut pas précéder la commande.';

  @override
  String get orderPurchaseNumber => 'N° de bon externe (facultatif)';

  @override
  String get orderNote => 'Remarque (facultative)';

  @override
  String orderPriceLabel(String unit) {
    return 'Prix unitaire ($unit)';
  }

  @override
  String get orderPriceInvalid => 'Entrez un prix valide, en DZD.';

  @override
  String orderLineAmount(String amount) {
    return 'Montant : $amount';
  }

  @override
  String orderTotal(String amount) {
    return 'Total : $amount';
  }

  @override
  String orderMissingPrices(String count) {
    return '$count ligne(s) sans prix';
  }

  @override
  String orderLate(String numbers) {
    return 'Livraison prévue après la date de besoin : $numbers';
  }

  @override
  String orderConfirm(String count) {
    return 'Commander $count demande(s)';
  }

  @override
  String orderSplitConfirm(String count) {
    return 'Créer $count bon(s)';
  }

  @override
  String get orderPreviewError => 'Les montants n\'ont pas pu être calculés.';

  @override
  String get orderRemoveRefused => 'Retirer les demandes refusées';

  @override
  String get orderDoneTitle => 'Bons créés';

  @override
  String orderCreated(String number, String requests) {
    return 'Bon $number créé ($requests).';
  }

  @override
  String get orderOpenPurchaseOrder => 'Ouvrir le bon';

  @override
  String get orderNeedsNetwork => 'Connexion nécessaire pour commander.';

  @override
  String purchaseOrderTitle(String number) {
    return 'Bon de commande $number';
  }

  @override
  String get purchaseOrderSite => 'Chantier';

  @override
  String get purchaseOrderLines => 'Demandes commandées';

  @override
  String purchaseOrderTotal(String amount) {
    return 'Total : $amount';
  }

  @override
  String get purchaseOrderCopy => 'Copier le texte';

  @override
  String get purchaseOrderCopied => 'Texte copié.';

  @override
  String get purchaseOrderWhatsapp => 'Envoyer par WhatsApp';

  @override
  String purchaseOrderShareHeader(String number, String date) {
    return 'Bon de commande $number du $date';
  }

  @override
  String purchaseOrderShareSite(String site) {
    return 'Chantier : $site';
  }

  @override
  String purchaseOrderShareLine(String product, String quantity) {
    return '- $product : $quantity';
  }

  @override
  String purchaseOrderShareExpected(String date) {
    return 'livraison prévue le $date';
  }

  @override
  String get orderEditAction => 'Modifier la commande';

  @override
  String orderEditTitle(String number) {
    return 'Commande $number';
  }

  @override
  String get orderEditSave => 'Enregistrer la commande';

  @override
  String get orderEditDone => 'Commande modifiée';

  @override
  String get orderEditNothing => 'Rien n\'a changé.';

  @override
  String get orderEditOnline =>
      'Connexion nécessaire pour modifier ou annuler la commande.';

  @override
  String get orderEditPriceHint =>
      'Le nouveau prix recalcule le montant de la commande et de ses livraisons.';

  @override
  String get orderCancelAction => 'Annuler la commande';

  @override
  String get orderCancelTitle => 'Annuler la commande';

  @override
  String get orderCancelConfirm => 'Annuler la commande';

  @override
  String get orderCancelDone =>
      'Commande annulée : la demande redevient validée.';

  @override
  String get siteFormCreateTitle => 'Nouveau chantier';

  @override
  String get siteFormEditTitle => 'Modifier le chantier';

  @override
  String get siteFormCode => 'Code du chantier';

  @override
  String get siteFormCodeHelp =>
      'Unique, non modifiable ensuite (ex. ECO-001).';

  @override
  String get siteFormCodeSuggest => 'Proposer un code';

  @override
  String get siteFormCodeInvalid =>
      '3 à 30 caractères : majuscules, chiffres et tirets.';

  @override
  String get siteFormName => 'Nom du chantier';

  @override
  String get siteFormNameAr => 'Nom en arabe (facultatif)';

  @override
  String get siteFormRequired => 'Champ obligatoire.';

  @override
  String get siteFormNumberInvalid => 'Nombre invalide.';

  @override
  String get siteFormDelayInvalid => 'Nombre entier de jours, 1 au minimum.';

  @override
  String get siteFormDelayLabel => 'Délai (jours)';

  @override
  String get siteFormOdsDate => 'Date de l\'ODS de démarrage';

  @override
  String get siteFormNoDate => 'Aucune date';

  @override
  String get siteFormLatitude => 'Latitude';

  @override
  String get siteFormLongitude => 'Longitude';

  @override
  String get siteFormCoordinatesTogether =>
      'La latitude et la longitude vont ensemble.';

  @override
  String get siteFormChoose => 'Choisir';

  @override
  String get siteFormSave => 'Enregistrer le chantier';

  @override
  String get siteFormCreate => 'Créer le chantier';

  @override
  String get siteFormCreated => 'Chantier créé';

  @override
  String get siteFormUpdated => 'Chantier modifié';

  @override
  String get siteFormOnline => 'Connexion nécessaire pour gérer les chantiers.';

  @override
  String get siteFormNothing => 'Rien n\'a changé.';

  @override
  String get siteFormReloaded =>
      'Ce chantier a été modifié entre-temps : les valeurs ont été rechargées, vérifiez puis enregistrez.';

  @override
  String get siteActionEdit => 'Modifier le chantier';

  @override
  String get siteActionMembers => 'Gérer les personnes affectées';

  @override
  String get siteActionArchive => 'Archiver le chantier';

  @override
  String get siteActionRestore => 'Restaurer le chantier';

  @override
  String siteArchiveMessage(String name) {
    return 'Le chantier $name passe en lecture seule. Vous pourrez le restaurer.';
  }

  @override
  String get siteArchiveDone => 'Chantier archivé';

  @override
  String get siteRestoreDone => 'Chantier restauré';

  @override
  String get siteMembersManageTitle => 'Personnes affectées';

  @override
  String get siteMembersAdd => 'Affecter une personne';

  @override
  String get siteMembersSearch => 'Rechercher un compte';

  @override
  String get siteMembersNone => 'Aucune personne affectée.';

  @override
  String get siteMembersNoneToAdd => 'Aucun autre compte actif à affecter.';

  @override
  String get siteMembersRemoveTitle => 'Retirer cette personne ?';

  @override
  String siteMembersRemoveMessage(String name) {
    return '$name ne verra plus ce chantier.';
  }

  @override
  String get siteMembersRemove => 'Retirer';

  @override
  String get siteMembersAssigned => 'Personne affectée';

  @override
  String get siteMembersRemoved => 'Personne retirée';

  @override
  String get siteTypesTitle => 'Types d\'ouvrage';

  @override
  String get siteTypesNew => 'Nouveau type';

  @override
  String get siteTypesEditTitle => 'Modifier le type';

  @override
  String get siteTypesNameFr => 'Nom en français';

  @override
  String get siteTypesNameAr => 'Nom en arabe (facultatif)';

  @override
  String get siteTypesNameRequired => 'Le nom est obligatoire.';

  @override
  String get siteTypesInactive => 'Désactivé';

  @override
  String get siteTypesSystem => 'Type de départ';

  @override
  String get siteTypesActivate => 'Réactiver';

  @override
  String get siteTypesDeactivate => 'Désactiver';

  @override
  String get siteTypesDelete => 'Supprimer';

  @override
  String siteTypesDeleteMessage(String name) {
    return 'Supprimer le type $name ? Aucun chantier ne doit l\'utiliser.';
  }

  @override
  String get siteTypesSaved => 'Type enregistré';

  @override
  String get siteTypesDeleted => 'Type supprimé';

  @override
  String get siteTypesEmpty => 'Aucun type d\'ouvrage.';

  @override
  String get catalogOnline => 'Connexion nécessaire pour gérer le catalogue.';

  @override
  String get catalogProducts => 'Produits';

  @override
  String get catalogSuppliers => 'Fournisseurs';

  @override
  String get catalogLoadMore => 'Voir plus';

  @override
  String get productsSearch => 'Rechercher un produit';

  @override
  String get productsAllCategories => 'Toutes les catégories';

  @override
  String get productsStateAll => 'Tous';

  @override
  String get productsStateActive => 'Actifs';

  @override
  String get productsStateInactive => 'Désactivés';

  @override
  String get productsMissingPrice => 'Sans prix';

  @override
  String get productsEmpty => 'Aucun produit.';

  @override
  String get productsNew => 'Nouveau produit';

  @override
  String get productsEdit => 'Modifier le produit';

  @override
  String get productsActivate => 'Réactiver';

  @override
  String get productsDeactivate => 'Désactiver';

  @override
  String get productsActivated => 'Produit réactivé';

  @override
  String get productsDeactivated => 'Produit désactivé';

  @override
  String get productsInactiveBadge => 'Désactivé';

  @override
  String productPrice(String price, String unit) {
    return '$price DZD / $unit';
  }

  @override
  String get productNoPrice => 'Prix à saisir';

  @override
  String get productFormCreateTitle => 'Nouveau produit';

  @override
  String get productFormNameFr => 'Nom en français';

  @override
  String get productFormNameAr => 'Nom en arabe (facultatif)';

  @override
  String get productFormNameArHelp =>
      'Sans nom arabe, le nom français est affiché.';

  @override
  String get productFormCategory => 'Catégorie';

  @override
  String get productFormUnits => 'Unités autorisées';

  @override
  String get productFormDefaultUnit => 'Unité par défaut';

  @override
  String get productFormBagMass => 'Masse d\'un sac (kg)';

  @override
  String get productFormBagMassHelp =>
      '50 pour le ciment CPJ 42,5. Obligatoire avec l\'unité « sac ».';

  @override
  String get productFormPrices => 'Prix (DZD)';

  @override
  String get productFormPricesHelp =>
      'Une commande copie ce prix ; le changer ici ne modifie aucune commande existante.';

  @override
  String productFormPriceFor(String unit) {
    return 'Prix par $unit';
  }

  @override
  String productFormPriceConverted(String units) {
    return 'Converti automatiquement pour : $units.';
  }

  @override
  String get productFormNameRequired => 'Le nom du produit est obligatoire.';

  @override
  String get productFormUnitsRequired => 'Choisissez au moins une unité.';

  @override
  String get productFormDefaultRequired => 'Choisissez l\'unité par défaut.';

  @override
  String get productFormPriceRequired => 'Saisissez le prix.';

  @override
  String get productFormPriceInvalid =>
      'Prix invalide (2 décimales au plus, supérieur à 0).';

  @override
  String get productFormBagMassInvalid =>
      'La masse d\'un sac doit être supérieure à 0 (trois décimales au plus).';

  @override
  String get productFormSave => 'Enregistrer le produit';

  @override
  String get productFormCreate => 'Créer le produit';

  @override
  String get productFormCreated => 'Produit créé';

  @override
  String get productFormUpdated => 'Produit modifié';

  @override
  String get productFormReloaded =>
      'Ce produit a été modifié entre-temps : les valeurs ont été rechargées, vérifiez puis enregistrez.';

  @override
  String get productFormBagMassChangeTitle => 'Changer la masse du sac ?';

  @override
  String productFormBagMassChangeMessage(String mass) {
    return 'Les quantités déjà saisies ne changent pas. Les conversions sac, kg et t des demandes ouvertes sont recalculées avec la nouvelle masse ($mass kg), l\'historique garde l\'ancienne valeur.';
  }

  @override
  String get productFormBagMassChangeConfirm => 'Changer la masse';

  @override
  String get suppliersSearch => 'Rechercher un fournisseur';

  @override
  String get suppliersEmpty => 'Aucun fournisseur.';

  @override
  String get suppliersNew => 'Nouveau fournisseur';

  @override
  String get suppliersEdit => 'Modifier le fournisseur';

  @override
  String get suppliersActivated => 'Fournisseur réactivé';

  @override
  String get suppliersDeactivated => 'Fournisseur désactivé';

  @override
  String supplierProductsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produits',
      one: '1 produit',
      zero: 'Aucun produit',
    );
    return '$_temp0';
  }

  @override
  String get supplierFormName => 'Nom du fournisseur';

  @override
  String get supplierFormPhone => 'Téléphone (facultatif)';

  @override
  String get supplierFormPhoneHelp =>
      'Format algérien : 05, 06 ou 07 suivi de 8 chiffres.';

  @override
  String get supplierFormProducts => 'Produits fournis (facultatif)';

  @override
  String get supplierFormChooseProducts => 'Choisir les produits';

  @override
  String get supplierFormSearchProducts => 'Rechercher dans les produits';

  @override
  String get supplierFormNameRequired =>
      'Le nom du fournisseur est obligatoire.';

  @override
  String get supplierFormPhoneInvalid =>
      'Numéro invalide : 05, 06 ou 07 suivi de 8 chiffres.';

  @override
  String get supplierFormCreated => 'Fournisseur créé';

  @override
  String get supplierFormUpdated => 'Fournisseur modifié';

  @override
  String get supplierFormReloaded =>
      'Ce fournisseur a été modifié entre-temps : les valeurs ont été rechargées, vérifiez puis enregistrez.';

  @override
  String get supplierFormSave => 'Enregistrer le fournisseur';

  @override
  String get supplierFormCreate => 'Créer le fournisseur';

  @override
  String get supplierFormDone => 'Terminé';
}

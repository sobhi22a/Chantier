import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('fr'),
  ];

  /// Nom de l'application
  ///
  /// In fr, this message translates to:
  /// **'Bativa360'**
  String get appName;

  /// No description provided for @sitesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes chantiers'**
  String get sitesTitle;

  /// No description provided for @languageLabel.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get languageLabel;

  /// No description provided for @languageFrench.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get languageFrench;

  /// No description provided for @languageArabic.
  ///
  /// In fr, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @actionRetry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get actionRetry;

  /// Code serveur VALIDATION
  ///
  /// In fr, this message translates to:
  /// **'Certaines informations sont invalides. Vérifiez les champs.'**
  String get errorValidation;

  /// No description provided for @errorDateInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Date invalide : le jour, le mois et l\'année sont obligatoires.'**
  String get errorDateInvalide;

  /// No description provided for @errorQuantiteInvalide.
  ///
  /// In fr, this message translates to:
  /// **'La quantité doit être supérieure à zéro.'**
  String get errorQuantiteInvalide;

  /// No description provided for @errorCurseurInvalide.
  ///
  /// In fr, this message translates to:
  /// **'La synchronisation doit repartir de zéro. Vos saisies en attente sont conservées.'**
  String get errorCurseurInvalide;

  /// No description provided for @errorNonAuthentifie.
  ///
  /// In fr, this message translates to:
  /// **'Session expirée. Reconnectez-vous.'**
  String get errorNonAuthentifie;

  /// No description provided for @errorIdentifiantsInvalides.
  ///
  /// In fr, this message translates to:
  /// **'Identifiant ou mot de passe incorrect, ou compte inactif. Contactez votre administrateur.'**
  String get errorIdentifiantsInvalides;

  /// No description provided for @errorRefreshInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Votre session n\'est plus valide. Reconnectez-vous : vos saisies en attente sont conservées.'**
  String get errorRefreshInvalide;

  /// No description provided for @errorAccesRetire.
  ///
  /// In fr, this message translates to:
  /// **'Accès retiré, contactez votre administrateur.'**
  String get errorAccesRetire;

  /// No description provided for @errorInterdit.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez pas le droit de faire cette action.'**
  String get errorInterdit;

  /// No description provided for @errorIntrouvable.
  ///
  /// In fr, this message translates to:
  /// **'Élément introuvable.'**
  String get errorIntrouvable;

  /// No description provided for @errorConflitVersion.
  ///
  /// In fr, this message translates to:
  /// **'Cet élément a été modifié entre-temps. Rechargez-le.'**
  String get errorConflitVersion;

  /// No description provided for @errorLotTropGrand.
  ///
  /// In fr, this message translates to:
  /// **'Envoi trop volumineux.'**
  String get errorLotTropGrand;

  /// No description provided for @errorCodeChantierExistant.
  ///
  /// In fr, this message translates to:
  /// **'Ce code de chantier existe déjà.'**
  String get errorCodeChantierExistant;

  /// No description provided for @errorZoneExistante.
  ///
  /// In fr, this message translates to:
  /// **'Cette zone existe déjà sur ce chantier.'**
  String get errorZoneExistante;

  /// No description provided for @errorChantierArchive.
  ///
  /// In fr, this message translates to:
  /// **'Ce chantier est archivé : plus aucune saisie n\'est possible.'**
  String get errorChantierArchive;

  /// No description provided for @errorCompteDesactive.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte est désactivé.'**
  String get errorCompteDesactive;

  /// No description provided for @errorMotDePasseFaible.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe trop faible. Choisissez-en un plus long et plus varié.'**
  String get errorMotDePasseFaible;

  /// No description provided for @errorMotDePasseAChanger.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe provisoire : choisissez votre mot de passe avant de continuer.'**
  String get errorMotDePasseAChanger;

  /// No description provided for @errorEntiteNonSynchronisable.
  ///
  /// In fr, this message translates to:
  /// **'Ce type de saisie ne peut pas encore être envoyé.'**
  String get errorEntiteNonSynchronisable;

  /// No description provided for @errorTropDEssais.
  ///
  /// In fr, this message translates to:
  /// **'Trop d\'essais, réessayez plus tard.'**
  String get errorTropDEssais;

  /// No description provided for @errorTropDeRequetes.
  ///
  /// In fr, this message translates to:
  /// **'Trop de requêtes, patientez un instant.'**
  String get errorTropDeRequetes;

  /// No description provided for @errorErreurInterne.
  ///
  /// In fr, this message translates to:
  /// **'Erreur du serveur. Réessayez plus tard.'**
  String get errorErreurInterne;

  /// No description provided for @errorUniteObligatoire.
  ///
  /// In fr, this message translates to:
  /// **'L\'unité est obligatoire.'**
  String get errorUniteObligatoire;

  /// No description provided for @errorUnitesIncompatibles.
  ///
  /// In fr, this message translates to:
  /// **'Unités incompatibles : impossible de les additionner.'**
  String get errorUnitesIncompatibles;

  /// No description provided for @errorExpressionInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Expression de métré invalide.'**
  String get errorExpressionInvalide;

  /// No description provided for @errorTransitionInterdite.
  ///
  /// In fr, this message translates to:
  /// **'Ce changement de statut n\'est pas autorisé.'**
  String get errorTransitionInterdite;

  /// No description provided for @errorDemandeVerrouillee.
  ///
  /// In fr, this message translates to:
  /// **'Demande validée : la quantité et le produit ne se modifient plus. Annulez-la et créez-en une nouvelle.'**
  String get errorDemandeVerrouillee;

  /// No description provided for @errorDemandeNonOuverte.
  ///
  /// In fr, this message translates to:
  /// **'Cette demande n\'accepte plus de livraison.'**
  String get errorDemandeNonOuverte;

  /// No description provided for @errorCommandeExistante.
  ///
  /// In fr, this message translates to:
  /// **'Cette demande est déjà commandée.'**
  String get errorCommandeExistante;

  /// No description provided for @errorBonDeCommandePartage.
  ///
  /// In fr, this message translates to:
  /// **'Ce bon de commande regroupe d\'autres demandes : son fournisseur ne change pas.'**
  String get errorBonDeCommandePartage;

  /// No description provided for @errorProduitDifferent.
  ///
  /// In fr, this message translates to:
  /// **'Le produit de la livraison n\'est pas celui de la demande.'**
  String get errorProduitDifferent;

  /// No description provided for @errorQuantiteEntiereRequise.
  ///
  /// In fr, this message translates to:
  /// **'Nombre entier requis.'**
  String get errorQuantiteEntiereRequise;

  /// No description provided for @errorUniteNonAutorisee.
  ///
  /// In fr, this message translates to:
  /// **'Cette unité n\'est pas autorisée pour ce produit.'**
  String get errorUniteNonAutorisee;

  /// No description provided for @errorMasseSacObligatoire.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez la masse d\'un sac pour ce produit.'**
  String get errorMasseSacObligatoire;

  /// No description provided for @errorProduitExistant.
  ///
  /// In fr, this message translates to:
  /// **'Ce produit existe déjà.'**
  String get errorProduitExistant;

  /// No description provided for @errorFournisseurExistant.
  ///
  /// In fr, this message translates to:
  /// **'Ce fournisseur existe déjà.'**
  String get errorFournisseurExistant;

  /// No description provided for @errorProduitInactif.
  ///
  /// In fr, this message translates to:
  /// **'Ce produit est désactivé : choisissez-en un autre.'**
  String get errorProduitInactif;

  /// No description provided for @errorFournisseurInactif.
  ///
  /// In fr, this message translates to:
  /// **'Ce fournisseur est désactivé.'**
  String get errorFournisseurInactif;

  /// No description provided for @errorZoneHorsChantier.
  ///
  /// In fr, this message translates to:
  /// **'Cette zone n\'appartient pas à ce chantier.'**
  String get errorZoneHorsChantier;

  /// No description provided for @errorLivraisonDejaRattachee.
  ///
  /// In fr, this message translates to:
  /// **'Cette livraison est déjà rattachée à une autre demande.'**
  String get errorLivraisonDejaRattachee;

  /// No description provided for @errorPhotosTropNombreuses.
  ///
  /// In fr, this message translates to:
  /// **'Nombre maximal de photos atteint pour cette livraison.'**
  String get errorPhotosTropNombreuses;

  /// No description provided for @errorPhotoDejaEnvoyee.
  ///
  /// In fr, this message translates to:
  /// **'Cette photo a déjà été envoyée.'**
  String get errorPhotoDejaEnvoyee;

  /// No description provided for @errorFichierTropGros.
  ///
  /// In fr, this message translates to:
  /// **'Image trop volumineuse.'**
  String get errorFichierTropGros;

  /// No description provided for @errorTypeFichierRefuse.
  ///
  /// In fr, this message translates to:
  /// **'Seules les images JPEG sont acceptées.'**
  String get errorTypeFichierRefuse;

  /// No description provided for @errorCaisseDejaOuverte.
  ///
  /// In fr, this message translates to:
  /// **'Ce chef a déjà une caisse ouverte sur ce chantier.'**
  String get errorCaisseDejaOuverte;

  /// No description provided for @errorChefNonAffecte.
  ///
  /// In fr, this message translates to:
  /// **'Ce chef n\'est pas affecté à ce chantier.'**
  String get errorChefNonAffecte;

  /// No description provided for @errorCaisseOuverteSurChantier.
  ///
  /// In fr, this message translates to:
  /// **'Clôturez d\'abord la caisse ouverte sur ce chantier.'**
  String get errorCaisseOuverteSurChantier;

  /// No description provided for @errorCaisseCloturee.
  ///
  /// In fr, this message translates to:
  /// **'Cette caisse est clôturée.'**
  String get errorCaisseCloturee;

  /// No description provided for @errorTitulaireDesactive.
  ///
  /// In fr, this message translates to:
  /// **'Le compte de ce chef est désactivé : il ne peut pas recevoir d\'argent.'**
  String get errorTitulaireDesactive;

  /// No description provided for @errorJustificatifOuMotifObligatoire.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez une photo ou un motif.'**
  String get errorJustificatifOuMotifObligatoire;

  /// No description provided for @errorAutoControleInterdit.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne pouvez pas contrôler ou confirmer votre propre opération.'**
  String get errorAutoControleInterdit;

  /// No description provided for @errorClotureImpossible.
  ///
  /// In fr, this message translates to:
  /// **'Clôture impossible : solde non nul, remise à confirmer ou dépense à contrôler.'**
  String get errorClotureImpossible;

  /// No description provided for @errorMontantSuperieurAuDisponible.
  ///
  /// In fr, this message translates to:
  /// **'Le montant dépasse le disponible de cette caisse.'**
  String get errorMontantSuperieurAuDisponible;

  /// No description provided for @errorNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Pas de réseau. Vos saisies sont conservées et partiront au retour du réseau.'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In fr, this message translates to:
  /// **'Le serveur met trop de temps à répondre. Réessayez.'**
  String get errorTimeout;

  /// No description provided for @errorUnknown.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue. Réessayez.'**
  String get errorUnknown;

  /// No description provided for @actionCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get actionCancel;

  /// No description provided for @actionConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get actionConfirm;

  /// No description provided for @actionRefresh.
  ///
  /// In fr, this message translates to:
  /// **'Actualiser'**
  String get actionRefresh;

  /// No description provided for @loginMotto.
  ///
  /// In fr, this message translates to:
  /// **'Ce qui n\'est pas écrit n\'existe pas.'**
  String get loginMotto;

  /// No description provided for @loginTitle.
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get loginTitle;

  /// No description provided for @loginUserName.
  ///
  /// In fr, this message translates to:
  /// **'Identifiant'**
  String get loginUserName;

  /// No description provided for @loginPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get loginPassword;

  /// No description provided for @loginShowPassword.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le mot de passe'**
  String get loginShowPassword;

  /// No description provided for @loginHidePassword.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le mot de passe'**
  String get loginHidePassword;

  /// No description provided for @loginSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get loginSubmit;

  /// No description provided for @loginSubmitting.
  ///
  /// In fr, this message translates to:
  /// **'Connexion en cours…'**
  String get loginSubmitting;

  /// No description provided for @loginFieldRequired.
  ///
  /// In fr, this message translates to:
  /// **'Champ obligatoire'**
  String get loginFieldRequired;

  /// No description provided for @loginFirstConnectionTitle.
  ///
  /// In fr, this message translates to:
  /// **'Première connexion : réseau nécessaire'**
  String get loginFirstConnectionTitle;

  /// No description provided for @loginFirstConnectionBody.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous à internet pour ouvrir votre session. Vos chantiers seront ensuite disponibles sans réseau.'**
  String get loginFirstConnectionBody;

  /// No description provided for @noticeSessionExpired.
  ///
  /// In fr, this message translates to:
  /// **'Votre session a expiré. Reconnectez-vous : vos saisies en attente sont conservées.'**
  String get noticeSessionExpired;

  /// No description provided for @passwordChangeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get passwordChangeTitle;

  /// No description provided for @passwordChangeIntro.
  ///
  /// In fr, this message translates to:
  /// **'Votre mot de passe est provisoire. Choisissez-en un nouveau avant de continuer.'**
  String get passwordChangeIntro;

  /// No description provided for @passwordCurrent.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe provisoire'**
  String get passwordCurrent;

  /// No description provided for @passwordNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get passwordNew;

  /// No description provided for @passwordConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le nouveau mot de passe'**
  String get passwordConfirm;

  /// No description provided for @passwordMismatch.
  ///
  /// In fr, this message translates to:
  /// **'Les deux mots de passe sont différents.'**
  String get passwordMismatch;

  /// No description provided for @passwordChangeSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer le mot de passe'**
  String get passwordChangeSubmit;

  /// No description provided for @logoutTitle.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get logoutTitle;

  /// No description provided for @logoutConfirmBody.
  ///
  /// In fr, this message translates to:
  /// **'Vous allez fermer votre session. Les données chantier seront effacées de ce téléphone.'**
  String get logoutConfirmBody;

  /// No description provided for @logoutConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get logoutConfirm;

  /// No description provided for @logoutPendingTitle.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 saisie n\'est pas encore envoyée} other{{count} saisies ne sont pas encore envoyées}}'**
  String logoutPendingTitle(int count);

  /// No description provided for @logoutSendFirst.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer d\'abord'**
  String get logoutSendFirst;

  /// No description provided for @logoutStay.
  ///
  /// In fr, this message translates to:
  /// **'Rester connecté'**
  String get logoutStay;

  /// No description provided for @logoutAnyway.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter quand même'**
  String get logoutAnyway;

  /// No description provided for @logoutAnywayTitle.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter avec des saisies en attente ?'**
  String get logoutAnywayTitle;

  /// No description provided for @logoutAnywayBody.
  ///
  /// In fr, this message translates to:
  /// **'Elles restent sur ce téléphone, mais ne partiront qu\'après votre reconnexion avec ce même compte.'**
  String get logoutAnywayBody;

  /// No description provided for @logoutSending.
  ///
  /// In fr, this message translates to:
  /// **'Envoi en cours…'**
  String get logoutSending;

  /// No description provided for @logoutSendFailed.
  ///
  /// In fr, this message translates to:
  /// **'L\'envoi n\'a pas abouti. Vos saisies sont conservées.'**
  String get logoutSendFailed;

  /// No description provided for @syncUpToDate.
  ///
  /// In fr, this message translates to:
  /// **'À jour'**
  String get syncUpToDate;

  /// No description provided for @syncUpToDateAt.
  ///
  /// In fr, this message translates to:
  /// **'À jour · {when}'**
  String syncUpToDateAt(String when);

  /// No description provided for @syncOffline.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne'**
  String get syncOffline;

  /// No description provided for @syncPending.
  ///
  /// In fr, this message translates to:
  /// **'{count} à envoyer'**
  String syncPending(int count);

  /// No description provided for @syncSyncing.
  ///
  /// In fr, this message translates to:
  /// **'Synchronisation…'**
  String get syncSyncing;

  /// No description provided for @syncProblem.
  ///
  /// In fr, this message translates to:
  /// **'{count} à vérifier'**
  String syncProblem(int count);

  /// No description provided for @syncProblemServer.
  ///
  /// In fr, this message translates to:
  /// **'Problème de synchronisation'**
  String get syncProblemServer;

  /// No description provided for @syncAuthRequired.
  ///
  /// In fr, this message translates to:
  /// **'Reconnexion nécessaire'**
  String get syncAuthRequired;

  /// No description provided for @syncWhenToday.
  ///
  /// In fr, this message translates to:
  /// **'aujourd\'hui {time}'**
  String syncWhenToday(String time);

  /// No description provided for @syncStaleBanner.
  ///
  /// In fr, this message translates to:
  /// **'Données du {when}'**
  String syncStaleBanner(String when);

  /// No description provided for @syncNow.
  ///
  /// In fr, this message translates to:
  /// **'Synchroniser maintenant'**
  String get syncNow;

  /// No description provided for @syncDetailsHint.
  ///
  /// In fr, this message translates to:
  /// **'Voir les envois en attente'**
  String get syncDetailsHint;

  /// No description provided for @sitesEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun chantier ne vous est affecté. Contactez votre administrateur.'**
  String get sitesEmpty;

  /// No description provided for @sitesPreparing.
  ///
  /// In fr, this message translates to:
  /// **'Préparation de vos chantiers…'**
  String get sitesPreparing;

  /// No description provided for @sitesPreparingCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun élément reçu pour l\'instant} =1{1 élément reçu} other{{count} éléments reçus}}'**
  String sitesPreparingCount(int count);

  /// No description provided for @sitesFirstSyncOffline.
  ///
  /// In fr, this message translates to:
  /// **'Pas de réseau : vos chantiers n\'ont pas encore été reçus. Connectez-vous à internet pour les préparer.'**
  String get sitesFirstSyncOffline;

  /// No description provided for @sitesSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un chantier'**
  String get sitesSearchHint;

  /// No description provided for @sitesShowArchived.
  ///
  /// In fr, this message translates to:
  /// **'Afficher les archivés'**
  String get sitesShowArchived;

  /// No description provided for @sitesNoResult.
  ///
  /// In fr, this message translates to:
  /// **'Aucun chantier ne correspond.'**
  String get sitesNoResult;

  /// No description provided for @sitesCurrentBadge.
  ///
  /// In fr, this message translates to:
  /// **'Chantier courant'**
  String get sitesCurrentBadge;

  /// No description provided for @sitesArchivedBadge.
  ///
  /// In fr, this message translates to:
  /// **'Archivé'**
  String get sitesArchivedBadge;

  /// No description provided for @sitesDataFrom.
  ///
  /// In fr, this message translates to:
  /// **'Données du {when}'**
  String sitesDataFrom(String when);

  /// No description provided for @sitesChooseTitle.
  ///
  /// In fr, this message translates to:
  /// **'Choisir un chantier'**
  String get sitesChooseTitle;

  /// No description provided for @sitesChooseRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez votre chantier avant de faire une saisie.'**
  String get sitesChooseRequired;

  /// No description provided for @sitesCurrentRemoved.
  ///
  /// In fr, this message translates to:
  /// **'Votre chantier courant ne vous est plus affecté. Choisissez-en un autre.'**
  String get sitesCurrentRemoved;

  /// No description provided for @siteInfoTitle.
  ///
  /// In fr, this message translates to:
  /// **'Informations'**
  String get siteInfoTitle;

  /// No description provided for @siteType.
  ///
  /// In fr, this message translates to:
  /// **'Type d\'ouvrage'**
  String get siteType;

  /// No description provided for @siteTypeSchool.
  ///
  /// In fr, this message translates to:
  /// **'École'**
  String get siteTypeSchool;

  /// No description provided for @siteTypeHousing.
  ///
  /// In fr, this message translates to:
  /// **'Logements'**
  String get siteTypeHousing;

  /// No description provided for @siteTypePublicFacility.
  ///
  /// In fr, this message translates to:
  /// **'Équipement public'**
  String get siteTypePublicFacility;

  /// No description provided for @siteTypeOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get siteTypeOther;

  /// No description provided for @siteWilaya.
  ///
  /// In fr, this message translates to:
  /// **'Wilaya'**
  String get siteWilaya;

  /// No description provided for @siteCommune.
  ///
  /// In fr, this message translates to:
  /// **'Commune'**
  String get siteCommune;

  /// No description provided for @siteCoordinates.
  ///
  /// In fr, this message translates to:
  /// **'Coordonnées GPS'**
  String get siteCoordinates;

  /// No description provided for @siteOwner.
  ///
  /// In fr, this message translates to:
  /// **'Maître d\'ouvrage'**
  String get siteOwner;

  /// No description provided for @siteContractNumber.
  ///
  /// In fr, this message translates to:
  /// **'N° de marché'**
  String get siteContractNumber;

  /// No description provided for @siteContractAmount.
  ///
  /// In fr, this message translates to:
  /// **'Montant'**
  String get siteContractAmount;

  /// No description provided for @siteDelay.
  ///
  /// In fr, this message translates to:
  /// **'Délai'**
  String get siteDelay;

  /// No description provided for @siteDelayDays.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 jour} other{{count} jours}}'**
  String siteDelayDays(int count);

  /// No description provided for @siteOds.
  ///
  /// In fr, this message translates to:
  /// **'ODS de démarrage'**
  String get siteOds;

  /// No description provided for @siteEndDate.
  ///
  /// In fr, this message translates to:
  /// **'Fin contractuelle'**
  String get siteEndDate;

  /// No description provided for @siteToDefine.
  ///
  /// In fr, this message translates to:
  /// **'À définir'**
  String get siteToDefine;

  /// No description provided for @siteZonesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Zones'**
  String get siteZonesTitle;

  /// No description provided for @siteNoZones.
  ///
  /// In fr, this message translates to:
  /// **'Aucune zone pour ce chantier.'**
  String get siteNoZones;

  /// No description provided for @siteMembersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Personnes affectées'**
  String get siteMembersTitle;

  /// No description provided for @siteCreatedBy.
  ///
  /// In fr, this message translates to:
  /// **'Créé par {name} le {when}'**
  String siteCreatedBy(String name, String when);

  /// No description provided for @siteUpdatedBy.
  ///
  /// In fr, this message translates to:
  /// **'Modifié par {name} le {when}'**
  String siteUpdatedBy(String name, String when);

  /// No description provided for @siteNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Chantier introuvable.'**
  String get siteNotFound;

  /// No description provided for @roleAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @roleDirection.
  ///
  /// In fr, this message translates to:
  /// **'Direction'**
  String get roleDirection;

  /// No description provided for @roleConducteurTravaux.
  ///
  /// In fr, this message translates to:
  /// **'Conducteur de travaux'**
  String get roleConducteurTravaux;

  /// No description provided for @roleAchats.
  ///
  /// In fr, this message translates to:
  /// **'Achats'**
  String get roleAchats;

  /// No description provided for @roleChefChantier.
  ///
  /// In fr, this message translates to:
  /// **'Chef de chantier'**
  String get roleChefChantier;

  /// No description provided for @roleChefEquipe.
  ///
  /// In fr, this message translates to:
  /// **'Chef d\'équipe'**
  String get roleChefEquipe;

  /// No description provided for @roomTypeClassroom.
  ///
  /// In fr, this message translates to:
  /// **'Classe'**
  String get roomTypeClassroom;

  /// No description provided for @roomTypeCorridor.
  ///
  /// In fr, this message translates to:
  /// **'Couloir'**
  String get roomTypeCorridor;

  /// No description provided for @roomTypeCanteen.
  ///
  /// In fr, this message translates to:
  /// **'Cantine'**
  String get roomTypeCanteen;

  /// No description provided for @roomTypeRefectory.
  ///
  /// In fr, this message translates to:
  /// **'Réfectoire'**
  String get roomTypeRefectory;

  /// No description provided for @roomTypeKitchen.
  ///
  /// In fr, this message translates to:
  /// **'Cuisine'**
  String get roomTypeKitchen;

  /// No description provided for @roomTypeOffice.
  ///
  /// In fr, this message translates to:
  /// **'Bureau'**
  String get roomTypeOffice;

  /// No description provided for @roomTypeSanitary.
  ///
  /// In fr, this message translates to:
  /// **'Sanitaires'**
  String get roomTypeSanitary;

  /// No description provided for @roomTypeTechnicalRoom.
  ///
  /// In fr, this message translates to:
  /// **'Local technique'**
  String get roomTypeTechnicalRoom;

  /// No description provided for @roomTypeFacade.
  ///
  /// In fr, this message translates to:
  /// **'Façade'**
  String get roomTypeFacade;

  /// No description provided for @roomTypeOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get roomTypeOther;

  /// No description provided for @zonePendingBadge.
  ///
  /// In fr, this message translates to:
  /// **'En attente d\'envoi'**
  String get zonePendingBadge;

  /// No description provided for @settingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get settingsTitle;

  /// No description provided for @settingsVersion.
  ///
  /// In fr, this message translates to:
  /// **'Version {version}'**
  String settingsVersion(String version);

  /// No description provided for @settingsAccount.
  ///
  /// In fr, this message translates to:
  /// **'Compte'**
  String get settingsAccount;

  /// No description provided for @siteNewZone.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle zone'**
  String get siteNewZone;

  /// No description provided for @zoneAddButton.
  ///
  /// In fr, this message translates to:
  /// **'+ Zone'**
  String get zoneAddButton;

  /// No description provided for @zoneAddTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une zone'**
  String get zoneAddTitle;

  /// No description provided for @zoneBlock.
  ///
  /// In fr, this message translates to:
  /// **'Bloc'**
  String get zoneBlock;

  /// No description provided for @zoneBlockNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau bloc'**
  String get zoneBlockNew;

  /// No description provided for @zoneBlockNewLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom du bloc'**
  String get zoneBlockNewLabel;

  /// No description provided for @zoneElevation.
  ///
  /// In fr, this message translates to:
  /// **'Cote'**
  String get zoneElevation;

  /// No description provided for @zoneElevationOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre cote'**
  String get zoneElevationOther;

  /// No description provided for @zoneElevationNone.
  ///
  /// In fr, this message translates to:
  /// **'Sans cote'**
  String get zoneElevationNone;

  /// No description provided for @zoneElevationUnit.
  ///
  /// In fr, this message translates to:
  /// **'en mètres'**
  String get zoneElevationUnit;

  /// No description provided for @zoneElevationLabel.
  ///
  /// In fr, this message translates to:
  /// **'Cote (m)'**
  String get zoneElevationLabel;

  /// No description provided for @zoneElevationHelp.
  ///
  /// In fr, this message translates to:
  /// **'En mètres, de {min} à {max}.'**
  String zoneElevationHelp(String min, String max);

  /// No description provided for @zoneElevationInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Cote invalide : chiffres seulement (par exemple 3,4).'**
  String get zoneElevationInvalid;

  /// No description provided for @zoneElevationOutOfRange.
  ///
  /// In fr, this message translates to:
  /// **'La cote doit être comprise entre {min} et {max} m.'**
  String zoneElevationOutOfRange(String min, String max);

  /// No description provided for @zoneRoomType.
  ///
  /// In fr, this message translates to:
  /// **'Type de local'**
  String get zoneRoomType;

  /// No description provided for @zoneRoomNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucun local'**
  String get zoneRoomNone;

  /// No description provided for @zoneRoomNumber.
  ///
  /// In fr, this message translates to:
  /// **'Numéro'**
  String get zoneRoomNumber;

  /// No description provided for @zoneRoomNumberMore.
  ///
  /// In fr, this message translates to:
  /// **'Numéro suivant'**
  String get zoneRoomNumberMore;

  /// No description provided for @zoneRoomNumberLess.
  ///
  /// In fr, this message translates to:
  /// **'Numéro précédent'**
  String get zoneRoomNumberLess;

  /// No description provided for @zoneRoomLabel.
  ///
  /// In fr, this message translates to:
  /// **'Libellé du local'**
  String get zoneRoomLabel;

  /// No description provided for @zoneRoomLabelRequired.
  ///
  /// In fr, this message translates to:
  /// **'Précisez le local.'**
  String get zoneRoomLabelRequired;

  /// No description provided for @zoneBlockRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez ou créez un bloc.'**
  String get zoneBlockRequired;

  /// No description provided for @zoneSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get zoneSave;

  /// No description provided for @zoneSavedPending.
  ///
  /// In fr, this message translates to:
  /// **'Zone enregistrée. En attente d\'envoi.'**
  String get zoneSavedPending;

  /// No description provided for @zoneExists.
  ///
  /// In fr, this message translates to:
  /// **'Cette zone existe déjà.'**
  String get zoneExists;

  /// No description provided for @zoneSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher (par exemple « cl 02 »)'**
  String get zoneSearchHint;

  /// No description provided for @zonePickerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une zone'**
  String get zonePickerTitle;

  /// No description provided for @zonePickerConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get zonePickerConfirm;

  /// No description provided for @zonePickerNone.
  ///
  /// In fr, this message translates to:
  /// **'Non précisée'**
  String get zonePickerNone;

  /// No description provided for @zonePickerNoResult.
  ///
  /// In fr, this message translates to:
  /// **'Aucune zone ne correspond.'**
  String get zonePickerNoResult;

  /// No description provided for @pendingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Envois en attente'**
  String get pendingTitle;

  /// No description provided for @pendingEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Rien à envoyer. Tout est à jour.'**
  String get pendingEmpty;

  /// No description provided for @pendingSavedAt.
  ///
  /// In fr, this message translates to:
  /// **'Saisi le {when}'**
  String pendingSavedAt(String when);

  /// No description provided for @pendingStatusPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente d\'envoi'**
  String get pendingStatusPending;

  /// No description provided for @pendingStatusSending.
  ///
  /// In fr, this message translates to:
  /// **'Envoi en cours'**
  String get pendingStatusSending;

  /// No description provided for @pendingStatusToCheck.
  ///
  /// In fr, this message translates to:
  /// **'À vérifier'**
  String get pendingStatusToCheck;

  /// No description provided for @pendingEntityZone.
  ///
  /// In fr, this message translates to:
  /// **'Zone'**
  String get pendingEntityZone;

  /// No description provided for @pendingCorrect.
  ///
  /// In fr, this message translates to:
  /// **'Corriger'**
  String get pendingCorrect;

  /// No description provided for @pendingAbandon.
  ///
  /// In fr, this message translates to:
  /// **'Abandonner'**
  String get pendingAbandon;

  /// No description provided for @pendingAbandonTitle.
  ///
  /// In fr, this message translates to:
  /// **'Abandonner cette saisie ?'**
  String get pendingAbandonTitle;

  /// No description provided for @pendingAbandonBody.
  ///
  /// In fr, this message translates to:
  /// **'Elle sera supprimée de ce téléphone. Cette action est définitive.'**
  String get pendingAbandonBody;

  /// No description provided for @pendingReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif : {reason}'**
  String pendingReason(String reason);

  /// No description provided for @pendingSyncFailed.
  ///
  /// In fr, this message translates to:
  /// **'La synchronisation n\'a pas abouti. Vos saisies sont conservées.'**
  String get pendingSyncFailed;

  /// No description provided for @requestStatusRequested.
  ///
  /// In fr, this message translates to:
  /// **'Demandée'**
  String get requestStatusRequested;

  /// No description provided for @requestStatusValidated.
  ///
  /// In fr, this message translates to:
  /// **'Validée'**
  String get requestStatusValidated;

  /// No description provided for @requestStatusRejected.
  ///
  /// In fr, this message translates to:
  /// **'Refusée'**
  String get requestStatusRejected;

  /// No description provided for @requestStatusOrdered.
  ///
  /// In fr, this message translates to:
  /// **'Commandée'**
  String get requestStatusOrdered;

  /// No description provided for @requestStatusPartiallyDelivered.
  ///
  /// In fr, this message translates to:
  /// **'Livrée partiellement'**
  String get requestStatusPartiallyDelivered;

  /// No description provided for @requestStatusDelivered.
  ///
  /// In fr, this message translates to:
  /// **'Livrée'**
  String get requestStatusDelivered;

  /// No description provided for @requestStatusReceived.
  ///
  /// In fr, this message translates to:
  /// **'Réceptionnée'**
  String get requestStatusReceived;

  /// No description provided for @requestStatusCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulée'**
  String get requestStatusCancelled;

  /// No description provided for @priorityNormal.
  ///
  /// In fr, this message translates to:
  /// **'Normale'**
  String get priorityNormal;

  /// No description provided for @priorityUrgent.
  ///
  /// In fr, this message translates to:
  /// **'Urgente'**
  String get priorityUrgent;

  /// No description provided for @priorityBlocking.
  ///
  /// In fr, this message translates to:
  /// **'Bloquante'**
  String get priorityBlocking;

  /// No description provided for @deliveryStatusRecorded.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrée'**
  String get deliveryStatusRecorded;

  /// No description provided for @deliveryStatusCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulée'**
  String get deliveryStatusCancelled;

  /// No description provided for @conformityConform.
  ///
  /// In fr, this message translates to:
  /// **'Conforme'**
  String get conformityConform;

  /// No description provided for @conformityWithReserve.
  ///
  /// In fr, this message translates to:
  /// **'Avec réserve'**
  String get conformityWithReserve;

  /// No description provided for @unitPiece.
  ///
  /// In fr, this message translates to:
  /// **'u'**
  String get unitPiece;

  /// No description provided for @unitLinearMeter.
  ///
  /// In fr, this message translates to:
  /// **'ml'**
  String get unitLinearMeter;

  /// No description provided for @unitSquareMeter.
  ///
  /// In fr, this message translates to:
  /// **'m²'**
  String get unitSquareMeter;

  /// No description provided for @unitCubicMeter.
  ///
  /// In fr, this message translates to:
  /// **'m³'**
  String get unitCubicMeter;

  /// No description provided for @unitKilogram.
  ///
  /// In fr, this message translates to:
  /// **'kg'**
  String get unitKilogram;

  /// No description provided for @unitTonne.
  ///
  /// In fr, this message translates to:
  /// **'T'**
  String get unitTonne;

  /// No description provided for @unitBag.
  ///
  /// In fr, this message translates to:
  /// **'sac'**
  String get unitBag;

  /// No description provided for @unitLiter.
  ///
  /// In fr, this message translates to:
  /// **'L'**
  String get unitLiter;

  /// No description provided for @unitHour.
  ///
  /// In fr, this message translates to:
  /// **'h'**
  String get unitHour;

  /// No description provided for @unitDay.
  ///
  /// In fr, this message translates to:
  /// **'j'**
  String get unitDay;

  /// No description provided for @unitManDay.
  ///
  /// In fr, this message translates to:
  /// **'pers·j'**
  String get unitManDay;

  /// No description provided for @unitLumpSum.
  ///
  /// In fr, this message translates to:
  /// **'forfait'**
  String get unitLumpSum;

  /// No description provided for @productCategoryBinders.
  ///
  /// In fr, this message translates to:
  /// **'Liants'**
  String get productCategoryBinders;

  /// No description provided for @productCategorySteel.
  ///
  /// In fr, this message translates to:
  /// **'Acier'**
  String get productCategorySteel;

  /// No description provided for @productCategoryMasonry.
  ///
  /// In fr, this message translates to:
  /// **'Maçonnerie'**
  String get productCategoryMasonry;

  /// No description provided for @productCategoryAggregates.
  ///
  /// In fr, this message translates to:
  /// **'Granulats'**
  String get productCategoryAggregates;

  /// No description provided for @productCategoryAdmixtures.
  ///
  /// In fr, this message translates to:
  /// **'Adjuvants'**
  String get productCategoryAdmixtures;

  /// No description provided for @productCategoryFinishingWorks.
  ///
  /// In fr, this message translates to:
  /// **'Second œuvre'**
  String get productCategoryFinishingWorks;

  /// No description provided for @productCategoryOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get productCategoryOther;

  /// No description provided for @reasonAlreadyOrdered.
  ///
  /// In fr, this message translates to:
  /// **'Déjà commandé'**
  String get reasonAlreadyOrdered;

  /// No description provided for @reasonStockSufficient.
  ///
  /// In fr, this message translates to:
  /// **'Stock suffisant sur le chantier'**
  String get reasonStockSufficient;

  /// No description provided for @reasonQuantityToReview.
  ///
  /// In fr, this message translates to:
  /// **'Quantité à revoir'**
  String get reasonQuantityToReview;

  /// No description provided for @reasonOverBudget.
  ///
  /// In fr, this message translates to:
  /// **'Hors budget'**
  String get reasonOverBudget;

  /// No description provided for @reasonEntryError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur de saisie'**
  String get reasonEntryError;

  /// No description provided for @reasonNoLongerNeeded.
  ///
  /// In fr, this message translates to:
  /// **'Plus besoin'**
  String get reasonNoLongerNeeded;

  /// No description provided for @reasonDuplicate.
  ///
  /// In fr, this message translates to:
  /// **'Doublon'**
  String get reasonDuplicate;

  /// No description provided for @reasonSupplierUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Fournisseur indisponible'**
  String get reasonSupplierUnavailable;

  /// No description provided for @reasonPriceRefused.
  ///
  /// In fr, this message translates to:
  /// **'Prix refusé'**
  String get reasonPriceRefused;

  /// No description provided for @reasonSupplierWillNotDeliver.
  ///
  /// In fr, this message translates to:
  /// **'Le fournisseur ne livrera pas le reste'**
  String get reasonSupplierWillNotDeliver;

  /// No description provided for @reasonQuantitySufficient.
  ///
  /// In fr, this message translates to:
  /// **'Quantité suffisante'**
  String get reasonQuantitySufficient;

  /// No description provided for @reasonDoubleEntry.
  ///
  /// In fr, this message translates to:
  /// **'Saisie en double'**
  String get reasonDoubleEntry;

  /// No description provided for @reasonQuantityError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur de quantité'**
  String get reasonQuantityError;

  /// No description provided for @reasonRefusedAtReception.
  ///
  /// In fr, this message translates to:
  /// **'Refusée à la réception'**
  String get reasonRefusedAtReception;

  /// No description provided for @reasonQuantityMissing.
  ///
  /// In fr, this message translates to:
  /// **'Quantité manquante'**
  String get reasonQuantityMissing;

  /// No description provided for @reasonDamagedProduct.
  ///
  /// In fr, this message translates to:
  /// **'Produit abîmé'**
  String get reasonDamagedProduct;

  /// No description provided for @reasonWrongProduct.
  ///
  /// In fr, this message translates to:
  /// **'Mauvais produit'**
  String get reasonWrongProduct;

  /// No description provided for @reasonOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get reasonOther;

  /// No description provided for @materialNumberPending.
  ///
  /// In fr, this message translates to:
  /// **'Numéro en attente'**
  String get materialNumberPending;

  /// No description provided for @materialToConfirm.
  ///
  /// In fr, this message translates to:
  /// **'À confirmer'**
  String get materialToConfirm;

  /// No description provided for @materialOverdueDays.
  ///
  /// In fr, this message translates to:
  /// **'En retard de {days} j'**
  String materialOverdueDays(String days);

  /// No description provided for @requestsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Demandes de matériaux'**
  String get requestsTitle;

  /// No description provided for @requestNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle demande'**
  String get requestNew;

  /// No description provided for @requestNewShort.
  ///
  /// In fr, this message translates to:
  /// **'+ Demande'**
  String get requestNewShort;

  /// No description provided for @requestsOpen.
  ///
  /// In fr, this message translates to:
  /// **'Demandes'**
  String get requestsOpen;

  /// No description provided for @approvalsTitle.
  ///
  /// In fr, this message translates to:
  /// **'À valider'**
  String get approvalsTitle;

  /// No description provided for @approvalsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune demande à valider.'**
  String get approvalsEmpty;

  /// No description provided for @requestsViewToFollow.
  ///
  /// In fr, this message translates to:
  /// **'À suivre'**
  String get requestsViewToFollow;

  /// No description provided for @requestsViewReceived.
  ///
  /// In fr, this message translates to:
  /// **'Terminées'**
  String get requestsViewReceived;

  /// No description provided for @requestsViewClosed.
  ///
  /// In fr, this message translates to:
  /// **'Refusées et annulées'**
  String get requestsViewClosed;

  /// No description provided for @requestsViewArchived.
  ///
  /// In fr, this message translates to:
  /// **'Archivées'**
  String get requestsViewArchived;

  /// No description provided for @requestsMine.
  ///
  /// In fr, this message translates to:
  /// **'Mes demandes'**
  String get requestsMine;

  /// No description provided for @requestsAll.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get requestsAll;

  /// No description provided for @requestsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune demande ici.'**
  String get requestsEmpty;

  /// No description provided for @requestsSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher (DEM-014, ciment…)'**
  String get requestsSearchHint;

  /// No description provided for @requestPendingSend.
  ///
  /// In fr, this message translates to:
  /// **'En attente d\'envoi'**
  String get requestPendingSend;

  /// No description provided for @requestNeedsCheck.
  ///
  /// In fr, this message translates to:
  /// **'À vérifier'**
  String get requestNeedsCheck;

  /// No description provided for @requestNeededBy.
  ///
  /// In fr, this message translates to:
  /// **'Pour le {date}'**
  String requestNeededBy(String date);

  /// No description provided for @requestFormProduct.
  ///
  /// In fr, this message translates to:
  /// **'Matériau'**
  String get requestFormProduct;

  /// No description provided for @requestFormSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Chercher un matériau'**
  String get requestFormSearchHint;

  /// No description provided for @requestFormNoProduct.
  ///
  /// In fr, this message translates to:
  /// **'Aucun matériau trouvé.'**
  String get requestFormNoProduct;

  /// No description provided for @requestFormTopProducts.
  ///
  /// In fr, this message translates to:
  /// **'Les plus demandés'**
  String get requestFormTopProducts;

  /// No description provided for @requestFormOtherProduct.
  ///
  /// In fr, this message translates to:
  /// **'Autre produit'**
  String get requestFormOtherProduct;

  /// No description provided for @requestFormFreeName.
  ///
  /// In fr, this message translates to:
  /// **'Nom du matériau'**
  String get requestFormFreeName;

  /// No description provided for @requestFormFreeNameInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Entrez 3 à 100 caractères.'**
  String get requestFormFreeNameInvalid;

  /// No description provided for @requestFormQuantity.
  ///
  /// In fr, this message translates to:
  /// **'Quantité'**
  String get requestFormQuantity;

  /// No description provided for @requestFormUnit.
  ///
  /// In fr, this message translates to:
  /// **'Unité'**
  String get requestFormUnit;

  /// No description provided for @requestFormZone.
  ///
  /// In fr, this message translates to:
  /// **'Zone'**
  String get requestFormZone;

  /// No description provided for @requestFormZoneOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre zone'**
  String get requestFormZoneOther;

  /// No description provided for @requestFormNeededBy.
  ///
  /// In fr, this message translates to:
  /// **'Pour le'**
  String get requestFormNeededBy;

  /// No description provided for @requestFormTomorrow.
  ///
  /// In fr, this message translates to:
  /// **'Demain'**
  String get requestFormTomorrow;

  /// No description provided for @requestFormInDays.
  ///
  /// In fr, this message translates to:
  /// **'+ {days} jours'**
  String requestFormInDays(String days);

  /// No description provided for @requestFormNextWeek.
  ///
  /// In fr, this message translates to:
  /// **'Semaine prochaine'**
  String get requestFormNextWeek;

  /// No description provided for @requestFormOtherDate.
  ///
  /// In fr, this message translates to:
  /// **'Autre date'**
  String get requestFormOtherDate;

  /// No description provided for @requestFormPriority.
  ///
  /// In fr, this message translates to:
  /// **'Urgence'**
  String get requestFormPriority;

  /// No description provided for @requestFormNote.
  ///
  /// In fr, this message translates to:
  /// **'Remarque (facultatif)'**
  String get requestFormNote;

  /// No description provided for @requestFormSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get requestFormSend;

  /// No description provided for @requestFormSendAnother.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer et ajouter un produit à la demande'**
  String get requestFormSendAnother;

  /// No description provided for @requestDetailOtherLines.
  ///
  /// In fr, this message translates to:
  /// **'Autres produits de la demande'**
  String get requestDetailOtherLines;

  /// No description provided for @requestFormPastDate.
  ///
  /// In fr, this message translates to:
  /// **'Cette date est déjà passée.'**
  String get requestFormPastDate;

  /// No description provided for @requestFormSendAnyway.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer quand même'**
  String get requestFormSendAnyway;

  /// No description provided for @requestFormDuplicate.
  ///
  /// In fr, this message translates to:
  /// **'{number} est déjà ouverte pour ce matériau et cette zone.'**
  String requestFormDuplicate(String number);

  /// No description provided for @requestFormSeeDuplicate.
  ///
  /// In fr, this message translates to:
  /// **'Voir la demande'**
  String get requestFormSeeDuplicate;

  /// No description provided for @requestFormOtherRequest.
  ///
  /// In fr, this message translates to:
  /// **'C\'est une autre demande'**
  String get requestFormOtherRequest;

  /// No description provided for @requestSaved.
  ///
  /// In fr, this message translates to:
  /// **'Demande enregistrée. En attente d\'envoi.'**
  String get requestSaved;

  /// No description provided for @requestEditTitle.
  ///
  /// In fr, this message translates to:
  /// **'Corriger la demande'**
  String get requestEditTitle;

  /// No description provided for @requestEditSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get requestEditSave;

  /// No description provided for @requestEditNothing.
  ///
  /// In fr, this message translates to:
  /// **'Aucune modification.'**
  String get requestEditNothing;

  /// No description provided for @requestEditProductLocked.
  ///
  /// In fr, this message translates to:
  /// **'Le matériau ne se corrige pas : annulez la demande puis recréez-la.'**
  String get requestEditProductLocked;

  /// No description provided for @requestEditBusy.
  ///
  /// In fr, this message translates to:
  /// **'Cette saisie est en cours d\'envoi. Réessayez dans un instant.'**
  String get requestEditBusy;

  /// No description provided for @requestDetailHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get requestDetailHistory;

  /// No description provided for @requestDetailRequestedBy.
  ///
  /// In fr, this message translates to:
  /// **'Demandée par {name}'**
  String requestDetailRequestedBy(String name);

  /// No description provided for @requestDetailZone.
  ///
  /// In fr, this message translates to:
  /// **'Zone'**
  String get requestDetailZone;

  /// No description provided for @requestDetailNote.
  ///
  /// In fr, this message translates to:
  /// **'Remarque'**
  String get requestDetailNote;

  /// No description provided for @requestDetailReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif'**
  String get requestDetailReason;

  /// No description provided for @requestDetailReceived.
  ///
  /// In fr, this message translates to:
  /// **'Reçu'**
  String get requestDetailReceived;

  /// No description provided for @requestDetailRemaining.
  ///
  /// In fr, this message translates to:
  /// **'Reste'**
  String get requestDetailRemaining;

  /// No description provided for @requestDetailVariance.
  ///
  /// In fr, this message translates to:
  /// **'Écart'**
  String get requestDetailVariance;

  /// No description provided for @requestDetailDuplicate.
  ///
  /// In fr, this message translates to:
  /// **'Doublon possible de {number}'**
  String requestDetailDuplicate(String number);

  /// No description provided for @requestDetailNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Cette demande n\'est plus sur ce téléphone.'**
  String get requestDetailNotFound;

  /// No description provided for @requestDetailSavedAt.
  ///
  /// In fr, this message translates to:
  /// **'Saisie le {when}'**
  String requestDetailSavedAt(String when);

  /// No description provided for @requestZoneNone.
  ///
  /// In fr, this message translates to:
  /// **'Non précisée'**
  String get requestZoneNone;

  /// No description provided for @requestActionEdit.
  ///
  /// In fr, this message translates to:
  /// **'Corriger'**
  String get requestActionEdit;

  /// No description provided for @requestActionCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la demande'**
  String get requestActionCancel;

  /// No description provided for @requestCancelTitle.
  ///
  /// In fr, this message translates to:
  /// **'Annuler cette demande ?'**
  String get requestCancelTitle;

  /// No description provided for @requestCancelConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la demande'**
  String get requestCancelConfirm;

  /// No description provided for @requestCancelKeep.
  ///
  /// In fr, this message translates to:
  /// **'Garder la demande'**
  String get requestCancelKeep;

  /// No description provided for @requestReasonTitle.
  ///
  /// In fr, this message translates to:
  /// **'Motif'**
  String get requestReasonTitle;

  /// No description provided for @requestReasonNoteLabel.
  ///
  /// In fr, this message translates to:
  /// **'Précisez le motif'**
  String get requestReasonNoteLabel;

  /// No description provided for @requestReasonNoteRequired.
  ///
  /// In fr, this message translates to:
  /// **'Précisez le motif (Autre).'**
  String get requestReasonNoteRequired;

  /// No description provided for @requestReasonRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un motif.'**
  String get requestReasonRequired;

  /// No description provided for @requestActionQueued.
  ///
  /// In fr, this message translates to:
  /// **'Enregistré. En attente d\'envoi.'**
  String get requestActionQueued;

  /// No description provided for @requestActionAlreadyQueued.
  ///
  /// In fr, this message translates to:
  /// **'Une action est déjà en attente d\'envoi pour cette demande.'**
  String get requestActionAlreadyQueued;

  /// No description provided for @approvalApprove.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get approvalApprove;

  /// No description provided for @approvalReject.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get approvalReject;

  /// No description provided for @approvalAdjust.
  ///
  /// In fr, this message translates to:
  /// **'Autre quantité'**
  String get approvalAdjust;

  /// No description provided for @approvalAdjustTitle.
  ///
  /// In fr, this message translates to:
  /// **'Valider avec une autre quantité'**
  String get approvalAdjustTitle;

  /// No description provided for @approvalAdjustConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Valider cette quantité'**
  String get approvalAdjustConfirm;

  /// No description provided for @approvalPending.
  ///
  /// In fr, this message translates to:
  /// **'Validation en attente d\'envoi'**
  String get approvalPending;

  /// No description provided for @approvalRejectTitle.
  ///
  /// In fr, this message translates to:
  /// **'Refuser la demande'**
  String get approvalRejectTitle;

  /// No description provided for @approvalRejectConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get approvalRejectConfirm;

  /// No description provided for @historyCreated.
  ///
  /// In fr, this message translates to:
  /// **'Demande créée'**
  String get historyCreated;

  /// No description provided for @historyEdited.
  ///
  /// In fr, this message translates to:
  /// **'Demande modifiée'**
  String get historyEdited;

  /// No description provided for @historyApproved.
  ///
  /// In fr, this message translates to:
  /// **'Validée'**
  String get historyApproved;

  /// No description provided for @historyQuantityAdjusted.
  ///
  /// In fr, this message translates to:
  /// **'Quantité ajustée'**
  String get historyQuantityAdjusted;

  /// No description provided for @historyRejected.
  ///
  /// In fr, this message translates to:
  /// **'Refusée'**
  String get historyRejected;

  /// No description provided for @historyCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulée'**
  String get historyCancelled;

  /// No description provided for @historyReceived.
  ///
  /// In fr, this message translates to:
  /// **'Réceptionnée'**
  String get historyReceived;

  /// No description provided for @historyStatusChange.
  ///
  /// In fr, this message translates to:
  /// **'{fromStatus} → {toStatus}'**
  String historyStatusChange(String fromStatus, String toStatus);

  /// No description provided for @historyBy.
  ///
  /// In fr, this message translates to:
  /// **'par {name}'**
  String historyBy(String name);

  /// No description provided for @fieldQuantity.
  ///
  /// In fr, this message translates to:
  /// **'Quantité'**
  String get fieldQuantity;

  /// No description provided for @fieldZone.
  ///
  /// In fr, this message translates to:
  /// **'Zone'**
  String get fieldZone;

  /// No description provided for @fieldNeededBy.
  ///
  /// In fr, this message translates to:
  /// **'Pour le'**
  String get fieldNeededBy;

  /// No description provided for @fieldPriority.
  ///
  /// In fr, this message translates to:
  /// **'Urgence'**
  String get fieldPriority;

  /// No description provided for @fieldNote.
  ///
  /// In fr, this message translates to:
  /// **'Remarque'**
  String get fieldNote;

  /// No description provided for @fieldProduct.
  ///
  /// In fr, this message translates to:
  /// **'Matériau'**
  String get fieldProduct;

  /// No description provided for @fieldChange.
  ///
  /// In fr, this message translates to:
  /// **'{field} : {oldValue} → {newValue}'**
  String fieldChange(String field, String newValue, String oldValue);

  /// No description provided for @fieldEmpty.
  ///
  /// In fr, this message translates to:
  /// **'vide'**
  String get fieldEmpty;

  /// No description provided for @pendingEntityRequest.
  ///
  /// In fr, this message translates to:
  /// **'Demande de matériau'**
  String get pendingEntityRequest;

  /// No description provided for @pendingView.
  ///
  /// In fr, this message translates to:
  /// **'Voir'**
  String get pendingView;

  /// No description provided for @conflictTitle.
  ///
  /// In fr, this message translates to:
  /// **'À vérifier'**
  String get conflictTitle;

  /// No description provided for @conflictIntro.
  ///
  /// In fr, this message translates to:
  /// **'Le serveur garde sa version. Rien n\'est supprimé tant que vous n\'avez pas choisi.'**
  String get conflictIntro;

  /// No description provided for @conflictYourVersion.
  ///
  /// In fr, this message translates to:
  /// **'Votre version'**
  String get conflictYourVersion;

  /// No description provided for @conflictServerVersion.
  ///
  /// In fr, this message translates to:
  /// **'Version du serveur'**
  String get conflictServerVersion;

  /// No description provided for @conflictFieldsInDisagreement.
  ///
  /// In fr, this message translates to:
  /// **'Champs en désaccord : {fields}'**
  String conflictFieldsInDisagreement(String fields);

  /// No description provided for @conflictYourAction.
  ///
  /// In fr, this message translates to:
  /// **'Votre action : {action}'**
  String conflictYourAction(String action);

  /// No description provided for @conflictActionApprove.
  ///
  /// In fr, this message translates to:
  /// **'valider'**
  String get conflictActionApprove;

  /// No description provided for @conflictActionReject.
  ///
  /// In fr, this message translates to:
  /// **'refuser'**
  String get conflictActionReject;

  /// No description provided for @conflictActionCancel.
  ///
  /// In fr, this message translates to:
  /// **'annuler'**
  String get conflictActionCancel;

  /// No description provided for @conflictActionReceive.
  ///
  /// In fr, this message translates to:
  /// **'réceptionner'**
  String get conflictActionReceive;

  /// No description provided for @cashConflictActionResubmit.
  ///
  /// In fr, this message translates to:
  /// **'renvoyer'**
  String get cashConflictActionResubmit;

  /// No description provided for @cashConflictActionMove.
  ///
  /// In fr, this message translates to:
  /// **'mettre sur une autre caisse'**
  String get cashConflictActionMove;

  /// No description provided for @cashConflictActionConfirm.
  ///
  /// In fr, this message translates to:
  /// **'confirmer'**
  String get cashConflictActionConfirm;

  /// No description provided for @cashConflictActionDispute.
  ///
  /// In fr, this message translates to:
  /// **'contester'**
  String get cashConflictActionDispute;

  /// No description provided for @cashConflictActionRemovePhoto.
  ///
  /// In fr, this message translates to:
  /// **'retirer un justificatif'**
  String get cashConflictActionRemovePhoto;

  /// No description provided for @conflictServerStatus.
  ///
  /// In fr, this message translates to:
  /// **'Statut sur le serveur : {status}'**
  String conflictServerStatus(String status);

  /// No description provided for @conflictKeepServer.
  ///
  /// In fr, this message translates to:
  /// **'Garder la version du serveur'**
  String get conflictKeepServer;

  /// No description provided for @conflictRedo.
  ///
  /// In fr, this message translates to:
  /// **'Refaire ma modification'**
  String get conflictRedo;

  /// No description provided for @conflictCreateNew.
  ///
  /// In fr, this message translates to:
  /// **'Créer une nouvelle demande avec mes valeurs'**
  String get conflictCreateNew;

  /// No description provided for @conflictCorrect.
  ///
  /// In fr, this message translates to:
  /// **'Corriger ma saisie'**
  String get conflictCorrect;

  /// No description provided for @conflictKeepServerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Garder la version du serveur ?'**
  String get conflictKeepServerTitle;

  /// No description provided for @conflictKeepServerBody.
  ///
  /// In fr, this message translates to:
  /// **'Votre saisie sera supprimée de ce téléphone. Cette action est définitive.'**
  String get conflictKeepServerBody;

  /// No description provided for @conflictGone.
  ///
  /// In fr, this message translates to:
  /// **'Cette saisie n\'est plus à vérifier.'**
  String get conflictGone;

  /// No description provided for @deliveriesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Livraisons'**
  String get deliveriesTitle;

  /// No description provided for @toReceiveTitle.
  ///
  /// In fr, this message translates to:
  /// **'À recevoir'**
  String get toReceiveTitle;

  /// No description provided for @toReceptionTitle.
  ///
  /// In fr, this message translates to:
  /// **'À réceptionner'**
  String get toReceptionTitle;

  /// No description provided for @homeDeliveriesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Livraisons et réception'**
  String get homeDeliveriesTitle;

  /// No description provided for @toReceiveEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune commande à recevoir.'**
  String get toReceiveEmpty;

  /// No description provided for @toReceiveSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher (fournisseur, matériau, DEM-014)'**
  String get toReceiveSearchHint;

  /// No description provided for @toReceiveExpectedOn.
  ///
  /// In fr, this message translates to:
  /// **'Prévue le {date}'**
  String toReceiveExpectedOn(String date);

  /// No description provided for @toReceiveNoDate.
  ///
  /// In fr, this message translates to:
  /// **'Date prévue non indiquée'**
  String get toReceiveNoDate;

  /// No description provided for @toReceiveRemaining.
  ///
  /// In fr, this message translates to:
  /// **'Reste : {quantity}'**
  String toReceiveRemaining(String quantity);

  /// No description provided for @toReceiveWithoutRequest.
  ///
  /// In fr, this message translates to:
  /// **'Livraison sans demande'**
  String get toReceiveWithoutRequest;

  /// No description provided for @receiveFilterAll.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get receiveFilterAll;

  /// No description provided for @receiveFilterToday.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get receiveFilterToday;

  /// No description provided for @receiveFilterWeek.
  ///
  /// In fr, this message translates to:
  /// **'Cette semaine'**
  String get receiveFilterWeek;

  /// No description provided for @receiveFilterLate.
  ///
  /// In fr, this message translates to:
  /// **'En retard'**
  String get receiveFilterLate;

  /// No description provided for @toReceptionEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune demande à réceptionner.'**
  String get toReceptionEmpty;

  /// No description provided for @toReceptionAction.
  ///
  /// In fr, this message translates to:
  /// **'Réceptionner'**
  String get toReceptionAction;

  /// No description provided for @receiveNowPrompt.
  ///
  /// In fr, this message translates to:
  /// **'{number} est livrée. Réceptionner maintenant ?'**
  String receiveNowPrompt(String number);

  /// No description provided for @receiveNowYes.
  ///
  /// In fr, this message translates to:
  /// **'Réceptionner'**
  String get receiveNowYes;

  /// No description provided for @receiveNowLater.
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get receiveNowLater;

  /// No description provided for @deliveryNewTitle.
  ///
  /// In fr, this message translates to:
  /// **'Recevoir une livraison'**
  String get deliveryNewTitle;

  /// No description provided for @deliveryNoRequestTitle.
  ///
  /// In fr, this message translates to:
  /// **'Livraison sans demande'**
  String get deliveryNoRequestTitle;

  /// No description provided for @deliveryEditTitle.
  ///
  /// In fr, this message translates to:
  /// **'Corriger la livraison'**
  String get deliveryEditTitle;

  /// No description provided for @deliveryFormSupplier.
  ///
  /// In fr, this message translates to:
  /// **'Fournisseur'**
  String get deliveryFormSupplier;

  /// No description provided for @deliveryFormOtherSupplier.
  ///
  /// In fr, this message translates to:
  /// **'Autre fournisseur'**
  String get deliveryFormOtherSupplier;

  /// No description provided for @deliveryFormSupplierName.
  ///
  /// In fr, this message translates to:
  /// **'Nom du fournisseur'**
  String get deliveryFormSupplierName;

  /// No description provided for @deliveryFormSupplierInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Entrez 3 à 100 caractères.'**
  String get deliveryFormSupplierInvalid;

  /// No description provided for @deliveryFormQuantity.
  ///
  /// In fr, this message translates to:
  /// **'Quantité reçue'**
  String get deliveryFormQuantity;

  /// No description provided for @deliveryFormDate.
  ///
  /// In fr, this message translates to:
  /// **'Date de livraison'**
  String get deliveryFormDate;

  /// No description provided for @deliveryFormToday.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get deliveryFormToday;

  /// No description provided for @deliveryFormYesterday.
  ///
  /// In fr, this message translates to:
  /// **'Hier'**
  String get deliveryFormYesterday;

  /// No description provided for @deliveryFormOtherDate.
  ///
  /// In fr, this message translates to:
  /// **'Autre date'**
  String get deliveryFormOtherDate;

  /// No description provided for @deliveryFormNote.
  ///
  /// In fr, this message translates to:
  /// **'N° du bon de livraison (facultatif)'**
  String get deliveryFormNote;

  /// No description provided for @deliveryFormConformity.
  ///
  /// In fr, this message translates to:
  /// **'Conformité'**
  String get deliveryFormConformity;

  /// No description provided for @deliveryFormReserveReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif de la réserve'**
  String get deliveryFormReserveReason;

  /// No description provided for @deliveryFormReserveNote.
  ///
  /// In fr, this message translates to:
  /// **'Précisez la réserve'**
  String get deliveryFormReserveNote;

  /// No description provided for @deliveryFormReserveRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez le motif de la réserve.'**
  String get deliveryFormReserveRequired;

  /// No description provided for @deliveryFormPhotos.
  ///
  /// In fr, this message translates to:
  /// **'Photos du bon'**
  String get deliveryFormPhotos;

  /// No description provided for @deliveryFormSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer la livraison'**
  String get deliveryFormSave;

  /// No description provided for @deliveryFormBeforeRequest.
  ///
  /// In fr, this message translates to:
  /// **'Cette date est antérieure à la demande.'**
  String get deliveryFormBeforeRequest;

  /// No description provided for @deliveryAnnouncePartial.
  ///
  /// In fr, this message translates to:
  /// **'Livraison partielle : il restera {quantity}'**
  String deliveryAnnouncePartial(String quantity);

  /// No description provided for @deliveryAnnounceComplete.
  ///
  /// In fr, this message translates to:
  /// **'Livraison complète'**
  String get deliveryAnnounceComplete;

  /// No description provided for @deliveryAnnounceSurplus.
  ///
  /// In fr, this message translates to:
  /// **'Surplus de +{quantity} (+{percent} %)'**
  String deliveryAnnounceSurplus(String quantity, String percent);

  /// No description provided for @deliveryDuplicateNote.
  ///
  /// In fr, this message translates to:
  /// **'Ce bon est déjà saisi : {number}.'**
  String deliveryDuplicateNote(String number);

  /// No description provided for @deliveryDuplicateSee.
  ///
  /// In fr, this message translates to:
  /// **'Voir la livraison'**
  String get deliveryDuplicateSee;

  /// No description provided for @deliveryDuplicateOther.
  ///
  /// In fr, this message translates to:
  /// **'C\'est une autre livraison'**
  String get deliveryDuplicateOther;

  /// No description provided for @deliverySaved.
  ///
  /// In fr, this message translates to:
  /// **'Livraison enregistrée. En attente d\'envoi.'**
  String get deliverySaved;

  /// No description provided for @deliveryProductLocked.
  ///
  /// In fr, this message translates to:
  /// **'Le matériau est celui de la demande.'**
  String get deliveryProductLocked;

  /// No description provided for @deliveryProductNeeded.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez le matériau.'**
  String get deliveryProductNeeded;

  /// No description provided for @photoAdd.
  ///
  /// In fr, this message translates to:
  /// **'Photographier le bon'**
  String get photoAdd;

  /// No description provided for @photoRetake.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre'**
  String get photoRetake;

  /// No description provided for @photoKeep.
  ///
  /// In fr, this message translates to:
  /// **'Garder'**
  String get photoKeep;

  /// No description provided for @photoMax.
  ///
  /// In fr, this message translates to:
  /// **'{max} photos au maximum.'**
  String photoMax(String max);

  /// No description provided for @photoCountLabel.
  ///
  /// In fr, this message translates to:
  /// **'Photos : {count}'**
  String photoCountLabel(String count);

  /// No description provided for @photoErrorNotImage.
  ///
  /// In fr, this message translates to:
  /// **'Ce fichier n\'est pas une image JPEG.'**
  String get photoErrorNotImage;

  /// No description provided for @photoErrorTooLarge.
  ///
  /// In fr, this message translates to:
  /// **'Cette photo est trop lourde. Reprenez-la.'**
  String get photoErrorTooLarge;

  /// No description provided for @photoErrorUnreadable.
  ///
  /// In fr, this message translates to:
  /// **'Photo illisible. Reprenez-la.'**
  String get photoErrorUnreadable;

  /// No description provided for @photoErrorNoCamera.
  ///
  /// In fr, this message translates to:
  /// **'Aucun appareil photo disponible.'**
  String get photoErrorNoCamera;

  /// No description provided for @photoPendingSend.
  ///
  /// In fr, this message translates to:
  /// **'Photo en attente d\'envoi'**
  String get photoPendingSend;

  /// No description provided for @photoPendingSendCount.
  ///
  /// In fr, this message translates to:
  /// **'Photo en attente d\'envoi ({count})'**
  String photoPendingSendCount(String count);

  /// No description provided for @photoUploaded.
  ///
  /// In fr, this message translates to:
  /// **'Envoyée'**
  String get photoUploaded;

  /// No description provided for @photoShow.
  ///
  /// In fr, this message translates to:
  /// **'Afficher la photo'**
  String get photoShow;

  /// No description provided for @photoHide.
  ///
  /// In fr, this message translates to:
  /// **'Masquer'**
  String get photoHide;

  /// No description provided for @photoNeedsNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Réseau nécessaire pour afficher la photo.'**
  String get photoNeedsNetwork;

  /// No description provided for @photoNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Photo introuvable.'**
  String get photoNotFound;

  /// No description provided for @photoFileProblem.
  ///
  /// In fr, this message translates to:
  /// **'Fichier à vérifier : {reason}'**
  String photoFileProblem(String reason);

  /// No description provided for @photoAbandon.
  ///
  /// In fr, this message translates to:
  /// **'Abandonner la photo'**
  String get photoAbandon;

  /// No description provided for @photoAbandonBody.
  ///
  /// In fr, this message translates to:
  /// **'Cette photo sera supprimée de ce téléphone. Cette action est définitive.'**
  String get photoAbandonBody;

  /// No description provided for @deliveriesEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune livraison ici.'**
  String get deliveriesEmpty;

  /// No description provided for @deliveriesSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher (LIV-006, ciment…)'**
  String get deliveriesSearchHint;

  /// No description provided for @deliveriesFilterAll.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get deliveriesFilterAll;

  /// No description provided for @deliveriesFilterUnattached.
  ///
  /// In fr, this message translates to:
  /// **'Non rattachées'**
  String get deliveriesFilterUnattached;

  /// No description provided for @deliveriesFilterReserve.
  ///
  /// In fr, this message translates to:
  /// **'Avec réserve'**
  String get deliveriesFilterReserve;

  /// No description provided for @deliveriesFilterNoteMissing.
  ///
  /// In fr, this message translates to:
  /// **'BL manquant'**
  String get deliveriesFilterNoteMissing;

  /// No description provided for @deliveryUnattachedBadge.
  ///
  /// In fr, this message translates to:
  /// **'Non rattachée'**
  String get deliveryUnattachedBadge;

  /// No description provided for @deliveryNoteMissingBadge.
  ///
  /// In fr, this message translates to:
  /// **'BL manquant'**
  String get deliveryNoteMissingBadge;

  /// No description provided for @deliveryDetailNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Cette livraison n\'est plus sur ce téléphone.'**
  String get deliveryDetailNotFound;

  /// No description provided for @deliveryDetailQuantity.
  ///
  /// In fr, this message translates to:
  /// **'Quantité'**
  String get deliveryDetailQuantity;

  /// No description provided for @deliveryDetailInRequest.
  ///
  /// In fr, this message translates to:
  /// **'Équivalent dans la demande'**
  String get deliveryDetailInRequest;

  /// No description provided for @deliveryDetailSupplier.
  ///
  /// In fr, this message translates to:
  /// **'Fournisseur'**
  String get deliveryDetailSupplier;

  /// No description provided for @deliveryDetailRequest.
  ///
  /// In fr, this message translates to:
  /// **'Demande'**
  String get deliveryDetailRequest;

  /// No description provided for @deliveryDetailDate.
  ///
  /// In fr, this message translates to:
  /// **'Date de livraison'**
  String get deliveryDetailDate;

  /// No description provided for @deliveryDetailNote.
  ///
  /// In fr, this message translates to:
  /// **'Bon n°'**
  String get deliveryDetailNote;

  /// No description provided for @deliveryDetailReserve.
  ///
  /// In fr, this message translates to:
  /// **'Réserve'**
  String get deliveryDetailReserve;

  /// No description provided for @deliveryDetailCancelReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif d\'annulation'**
  String get deliveryDetailCancelReason;

  /// No description provided for @deliveryDetailUnattachedReason.
  ///
  /// In fr, this message translates to:
  /// **'Pourquoi non rattachée'**
  String get deliveryDetailUnattachedReason;

  /// No description provided for @deliveryDetailPhotos.
  ///
  /// In fr, this message translates to:
  /// **'Photos du bon'**
  String get deliveryDetailPhotos;

  /// No description provided for @deliveryDetailNoPhotos.
  ///
  /// In fr, this message translates to:
  /// **'Aucune photo.'**
  String get deliveryDetailNoPhotos;

  /// No description provided for @deliveryDetailSavedAt.
  ///
  /// In fr, this message translates to:
  /// **'Saisie le {when}'**
  String deliveryDetailSavedAt(String when);

  /// No description provided for @deliveryActionEdit.
  ///
  /// In fr, this message translates to:
  /// **'Corriger'**
  String get deliveryActionEdit;

  /// No description provided for @deliveryActionCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la livraison'**
  String get deliveryActionCancel;

  /// No description provided for @deliveryCancelTitle.
  ///
  /// In fr, this message translates to:
  /// **'Annuler cette livraison ?'**
  String get deliveryCancelTitle;

  /// No description provided for @deliveryCancelConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la livraison'**
  String get deliveryCancelConfirm;

  /// No description provided for @deliveryAttachInfo.
  ///
  /// In fr, this message translates to:
  /// **'Pour rattacher cette livraison à une demande, il faut du réseau : faites-le depuis le bureau ou une fois connecté.'**
  String get deliveryAttachInfo;

  /// No description provided for @unattachedNoRequestChosen.
  ///
  /// In fr, this message translates to:
  /// **'Aucune demande choisie'**
  String get unattachedNoRequestChosen;

  /// No description provided for @unattachedRequestNotOpen.
  ///
  /// In fr, this message translates to:
  /// **'La demande n\'était plus ouverte'**
  String get unattachedRequestNotOpen;

  /// No description provided for @unattachedRequestMissing.
  ///
  /// In fr, this message translates to:
  /// **'Demande introuvable'**
  String get unattachedRequestMissing;

  /// No description provided for @requestDetailDeliveries.
  ///
  /// In fr, this message translates to:
  /// **'Livraisons'**
  String get requestDetailDeliveries;

  /// No description provided for @requestDetailSupplier.
  ///
  /// In fr, this message translates to:
  /// **'Fournisseur'**
  String get requestDetailSupplier;

  /// No description provided for @requestDetailExpected.
  ///
  /// In fr, this message translates to:
  /// **'Livraison prévue le {date}'**
  String requestDetailExpected(String date);

  /// No description provided for @requestActionReceive.
  ///
  /// In fr, this message translates to:
  /// **'Recevoir une livraison'**
  String get requestActionReceive;

  /// No description provided for @requestActionReception.
  ///
  /// In fr, this message translates to:
  /// **'Réceptionner'**
  String get requestActionReception;

  /// No description provided for @supplierCall.
  ///
  /// In fr, this message translates to:
  /// **'Appeler le fournisseur'**
  String get supplierCall;

  /// No description provided for @supplierCallNeedsNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Réseau nécessaire pour afficher le numéro.'**
  String get supplierCallNeedsNetwork;

  /// No description provided for @supplierCallNoNumber.
  ///
  /// In fr, this message translates to:
  /// **'Aucun numéro enregistré pour ce fournisseur.'**
  String get supplierCallNoNumber;

  /// No description provided for @supplierCallTitle.
  ///
  /// In fr, this message translates to:
  /// **'Fournisseur : {name}'**
  String supplierCallTitle(String name);

  /// No description provided for @supplierCallDial.
  ///
  /// In fr, this message translates to:
  /// **'Appeler'**
  String get supplierCallDial;

  /// No description provided for @supplierCallClose.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get supplierCallClose;

  /// No description provided for @supplierCallNoApp.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir le téléphone.'**
  String get supplierCallNoApp;

  /// No description provided for @historyDeliveryRegistered.
  ///
  /// In fr, this message translates to:
  /// **'Livraison enregistrée'**
  String get historyDeliveryRegistered;

  /// No description provided for @historyDeliveryEdited.
  ///
  /// In fr, this message translates to:
  /// **'Livraison corrigée'**
  String get historyDeliveryEdited;

  /// No description provided for @historyDeliveryCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Livraison annulée'**
  String get historyDeliveryCancelled;

  /// No description provided for @historyDeliveryAttached.
  ///
  /// In fr, this message translates to:
  /// **'Livraison rattachée'**
  String get historyDeliveryAttached;

  /// No description provided for @historyStatusRecomputed.
  ///
  /// In fr, this message translates to:
  /// **'Statut recalculé'**
  String get historyStatusRecomputed;

  /// No description provided for @historyPhotoAdded.
  ///
  /// In fr, this message translates to:
  /// **'Photo ajoutée'**
  String get historyPhotoAdded;

  /// No description provided for @historyOrdered.
  ///
  /// In fr, this message translates to:
  /// **'Commandée'**
  String get historyOrdered;

  /// No description provided for @fieldDeliveryDate.
  ///
  /// In fr, this message translates to:
  /// **'Date de livraison'**
  String get fieldDeliveryDate;

  /// No description provided for @fieldDeliveryNote.
  ///
  /// In fr, this message translates to:
  /// **'Bon n°'**
  String get fieldDeliveryNote;

  /// No description provided for @fieldConformity.
  ///
  /// In fr, this message translates to:
  /// **'Conformité'**
  String get fieldConformity;

  /// No description provided for @fieldReserveReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif de la réserve'**
  String get fieldReserveReason;

  /// No description provided for @fieldReserveNote.
  ///
  /// In fr, this message translates to:
  /// **'Remarque de réserve'**
  String get fieldReserveNote;

  /// No description provided for @fieldOrderNumber.
  ///
  /// In fr, this message translates to:
  /// **'Bon de commande'**
  String get fieldOrderNumber;

  /// No description provided for @historySubStatusChanged.
  ///
  /// In fr, this message translates to:
  /// **'Sous-statut modifié'**
  String get historySubStatusChanged;

  /// No description provided for @fieldSubStatus.
  ///
  /// In fr, this message translates to:
  /// **'Sous-statut'**
  String get fieldSubStatus;

  /// No description provided for @errorSousStatutExistant.
  ///
  /// In fr, this message translates to:
  /// **'Un sous-statut de même nom existe déjà pour ce statut.'**
  String get errorSousStatutExistant;

  /// No description provided for @errorSousStatutUtilise.
  ///
  /// In fr, this message translates to:
  /// **'Des demandes portent ce sous-statut : désactivez-le.'**
  String get errorSousStatutUtilise;

  /// No description provided for @errorSousStatutIncompatible.
  ///
  /// In fr, this message translates to:
  /// **'Ce sous-statut ne correspond pas au statut de la demande.'**
  String get errorSousStatutIncompatible;

  /// No description provided for @errorSousStatutInactif.
  ///
  /// In fr, this message translates to:
  /// **'Ce sous-statut est désactivé.'**
  String get errorSousStatutInactif;

  /// No description provided for @pendingEntityDelivery.
  ///
  /// In fr, this message translates to:
  /// **'Livraison'**
  String get pendingEntityDelivery;

  /// No description provided for @pendingEntityPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Photo du bon'**
  String get pendingEntityPhoto;

  /// No description provided for @conflictRequestNotComplete.
  ///
  /// In fr, this message translates to:
  /// **'La demande n\'est plus complète : votre réception n\'a pas été enregistrée.'**
  String get conflictRequestNotComplete;

  /// No description provided for @conflictDeliveryCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Cette livraison a été annulée entre-temps.'**
  String get conflictDeliveryCancelled;

  /// No description provided for @conflictDeliveryRequestClosed.
  ///
  /// In fr, this message translates to:
  /// **'La demande est déjà réceptionnée : ses livraisons ne se modifient plus.'**
  String get conflictDeliveryRequestClosed;

  /// No description provided for @conflictServerDeliveryStatus.
  ///
  /// In fr, this message translates to:
  /// **'Statut de la livraison sur le serveur : {status}'**
  String conflictServerDeliveryStatus(String status);

  /// No description provided for @conflictYourPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Photo du bon prise le {when}'**
  String conflictYourPhoto(String when);

  /// No description provided for @pendingPhotosTitle.
  ///
  /// In fr, this message translates to:
  /// **'Photos à envoyer'**
  String get pendingPhotosTitle;

  /// No description provided for @pendingPhotosRefused.
  ///
  /// In fr, this message translates to:
  /// **'Photo refusée par le serveur'**
  String get pendingPhotosRefused;

  /// No description provided for @errorErreurTemporaire.
  ///
  /// In fr, this message translates to:
  /// **'Le serveur est occupé un instant. Rien n\'a été enregistré : réessayez.'**
  String get errorErreurTemporaire;

  /// No description provided for @historyUnavailableOffline.
  ///
  /// In fr, this message translates to:
  /// **'Historique indisponible hors ligne.'**
  String get historyUnavailableOffline;

  /// No description provided for @errorModeleExistant.
  ///
  /// In fr, this message translates to:
  /// **'Un modèle de même nom existe déjà.'**
  String get errorModeleExistant;

  /// No description provided for @allDeliveredAction.
  ///
  /// In fr, this message translates to:
  /// **'Tout livré ({number})'**
  String allDeliveredAction(String number);

  /// No description provided for @allDeliveredTitle.
  ///
  /// In fr, this message translates to:
  /// **'Tout livré · {number}'**
  String allDeliveredTitle(String number);

  /// No description provided for @allDeliveredIntro.
  ///
  /// In fr, this message translates to:
  /// **'Quantités restantes préremplies : corrigez les écarts et décochez ce qui n\'est pas arrivé. Une réserve se saisit commande par commande.'**
  String get allDeliveredIntro;

  /// No description provided for @allDeliveredSave.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Enregistrer la livraison} other{Enregistrer {count} livraisons}}'**
  String allDeliveredSave(int count);

  /// No description provided for @allDeliveredSaved.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Livraison enregistrée. En attente d\'envoi.} other{{count} livraisons enregistrées. En attente d\'envoi.}}'**
  String allDeliveredSaved(int count);

  /// No description provided for @requestDetailOrderNumber.
  ///
  /// In fr, this message translates to:
  /// **'Bon de commande'**
  String get requestDetailOrderNumber;

  /// No description provided for @requestActionDuplicate.
  ///
  /// In fr, this message translates to:
  /// **'Dupliquer'**
  String get requestActionDuplicate;

  /// No description provided for @cashBoxesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes caisses'**
  String get cashBoxesTitle;

  /// No description provided for @cashBoxesEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune caisse pour le moment.'**
  String get cashBoxesEmpty;

  /// No description provided for @cashBoxStatusOpen.
  ///
  /// In fr, this message translates to:
  /// **'Ouverte'**
  String get cashBoxStatusOpen;

  /// No description provided for @cashBoxStatusClosed.
  ///
  /// In fr, this message translates to:
  /// **'Fermée'**
  String get cashBoxStatusClosed;

  /// No description provided for @cashBoxBalanceLabel.
  ///
  /// In fr, this message translates to:
  /// **'Solde'**
  String get cashBoxBalanceLabel;

  /// No description provided for @cashBoxAvailableLabel.
  ///
  /// In fr, this message translates to:
  /// **'Disponible'**
  String get cashBoxAvailableLabel;

  /// No description provided for @cashMarkNegative.
  ///
  /// In fr, this message translates to:
  /// **'Solde négatif'**
  String get cashMarkNegative;

  /// No description provided for @cashMarkOverdraft.
  ///
  /// In fr, this message translates to:
  /// **'Découvert'**
  String get cashMarkOverdraft;

  /// No description provided for @cashMarkLowBalance.
  ///
  /// In fr, this message translates to:
  /// **'Solde faible'**
  String get cashMarkLowBalance;

  /// No description provided for @cashMarkPendingConfirmation.
  ///
  /// In fr, this message translates to:
  /// **'Remise à confirmer'**
  String get cashMarkPendingConfirmation;

  /// No description provided for @cashMarkHolderDisabled.
  ///
  /// In fr, this message translates to:
  /// **'Compte désactivé'**
  String get cashMarkHolderDisabled;

  /// No description provided for @cashNewExpense.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle dépense'**
  String get cashNewExpense;

  /// No description provided for @cashExpenseStatusSubmitted.
  ///
  /// In fr, this message translates to:
  /// **'Envoyée'**
  String get cashExpenseStatusSubmitted;

  /// No description provided for @cashExpenseStatusNeedsInfo.
  ///
  /// In fr, this message translates to:
  /// **'À corriger'**
  String get cashExpenseStatusNeedsInfo;

  /// No description provided for @cashExpenseStatusApproved.
  ///
  /// In fr, this message translates to:
  /// **'Validée'**
  String get cashExpenseStatusApproved;

  /// No description provided for @cashExpenseStatusRejected.
  ///
  /// In fr, this message translates to:
  /// **'Refusée'**
  String get cashExpenseStatusRejected;

  /// No description provided for @cashExpenseStatusCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulée'**
  String get cashExpenseStatusCancelled;

  /// No description provided for @cashTransferKindFunding.
  ///
  /// In fr, this message translates to:
  /// **'Remise reçue'**
  String get cashTransferKindFunding;

  /// No description provided for @cashTransferKindReturn.
  ///
  /// In fr, this message translates to:
  /// **'Restitution'**
  String get cashTransferKindReturn;

  /// No description provided for @cashTransferStatusAwaitingConfirmation.
  ///
  /// In fr, this message translates to:
  /// **'À confirmer'**
  String get cashTransferStatusAwaitingConfirmation;

  /// No description provided for @cashTransferStatusConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Confirmée'**
  String get cashTransferStatusConfirmed;

  /// No description provided for @cashTransferStatusDisputed.
  ///
  /// In fr, this message translates to:
  /// **'Contestée'**
  String get cashTransferStatusDisputed;

  /// No description provided for @cashTransferStatusCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulée'**
  String get cashTransferStatusCancelled;

  /// No description provided for @cashReasonVendorWithoutReceipt.
  ///
  /// In fr, this message translates to:
  /// **'Fournisseur sans facture'**
  String get cashReasonVendorWithoutReceipt;

  /// No description provided for @cashReasonPrivateTransporter.
  ///
  /// In fr, this message translates to:
  /// **'Transporteur privé'**
  String get cashReasonPrivateTransporter;

  /// No description provided for @cashReasonReceiptLost.
  ///
  /// In fr, this message translates to:
  /// **'Justificatif perdu'**
  String get cashReasonReceiptLost;

  /// No description provided for @cashReasonPaidInHand.
  ///
  /// In fr, this message translates to:
  /// **'Payé en main'**
  String get cashReasonPaidInHand;

  /// No description provided for @cashReasonEntryError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur de saisie'**
  String get cashReasonEntryError;

  /// No description provided for @cashReasonDuplicate.
  ///
  /// In fr, this message translates to:
  /// **'Doublon'**
  String get cashReasonDuplicate;

  /// No description provided for @cashReasonGoodsReturned.
  ///
  /// In fr, this message translates to:
  /// **'Marchandise rendue'**
  String get cashReasonGoodsReturned;

  /// No description provided for @cashReasonWrongBox.
  ///
  /// In fr, this message translates to:
  /// **'Mauvaise caisse'**
  String get cashReasonWrongBox;

  /// No description provided for @cashReasonWrongAmount.
  ///
  /// In fr, this message translates to:
  /// **'Montant erroné'**
  String get cashReasonWrongAmount;

  /// No description provided for @cashReasonNothingReceived.
  ///
  /// In fr, this message translates to:
  /// **'Rien reçu'**
  String get cashReasonNothingReceived;

  /// No description provided for @cashReasonOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get cashReasonOther;

  /// No description provided for @cashBoxDetailExpensesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Dépenses'**
  String get cashBoxDetailExpensesTitle;

  /// No description provided for @cashBoxDetailTransfersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Remises et restitutions'**
  String get cashBoxDetailTransfersTitle;

  /// No description provided for @cashExpensesEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune dépense.'**
  String get cashExpensesEmpty;

  /// No description provided for @cashTransfersEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune remise.'**
  String get cashTransfersEmpty;

  /// No description provided for @cashExpenseFormTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle dépense'**
  String get cashExpenseFormTitle;

  /// No description provided for @cashExpenseFormAmount.
  ///
  /// In fr, this message translates to:
  /// **'Montant'**
  String get cashExpenseFormAmount;

  /// No description provided for @cashExpenseFormAmountInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Entrez un montant valide, en DZD.'**
  String get cashExpenseFormAmountInvalid;

  /// No description provided for @cashExpenseFormDate.
  ///
  /// In fr, this message translates to:
  /// **'Date'**
  String get cashExpenseFormDate;

  /// No description provided for @cashExpenseFormCategory.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get cashExpenseFormCategory;

  /// No description provided for @cashExpenseFormCategoryRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une catégorie.'**
  String get cashExpenseFormCategoryRequired;

  /// No description provided for @cashExpenseFormBeneficiary.
  ///
  /// In fr, this message translates to:
  /// **'Bénéficiaire'**
  String get cashExpenseFormBeneficiary;

  /// No description provided for @cashExpenseFormBeneficiaryRequired.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez la personne payée.'**
  String get cashExpenseFormBeneficiaryRequired;

  /// No description provided for @cashExpenseFormNote.
  ///
  /// In fr, this message translates to:
  /// **'Remarque'**
  String get cashExpenseFormNote;

  /// No description provided for @cashExpenseFormNoteRequired.
  ///
  /// In fr, this message translates to:
  /// **'Une remarque est obligatoire pour cette catégorie.'**
  String get cashExpenseFormNoteRequired;

  /// No description provided for @cashExpenseFormPhotos.
  ///
  /// In fr, this message translates to:
  /// **'Justificatif'**
  String get cashExpenseFormPhotos;

  /// No description provided for @cashExpenseFormTakePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Photographier le justificatif'**
  String get cashExpenseFormTakePhoto;

  /// No description provided for @cashExpenseFormNoPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Sans justificatif'**
  String get cashExpenseFormNoPhoto;

  /// No description provided for @cashExpenseFormNoProofReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif de l\'absence de justificatif'**
  String get cashExpenseFormNoProofReason;

  /// No description provided for @cashExpenseFormNoProofReasonRequired.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez une photo ou choisissez un motif.'**
  String get cashExpenseFormNoProofReasonRequired;

  /// No description provided for @cashExpenseFormSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get cashExpenseFormSave;

  /// No description provided for @cashExpenseSavedPending.
  ///
  /// In fr, this message translates to:
  /// **'Dépense enregistrée. En attente d\'envoi.'**
  String get cashExpenseSavedPending;

  /// No description provided for @cashExpensePhotoLabel.
  ///
  /// In fr, this message translates to:
  /// **'Justificatif de dépense'**
  String get cashExpensePhotoLabel;

  /// No description provided for @cashExpenseTooManyPhotos.
  ///
  /// In fr, this message translates to:
  /// **'Trop de justificatifs ({max} au maximum).'**
  String cashExpenseTooManyPhotos(int max);

  /// No description provided for @cashExpenseFormEditTitle.
  ///
  /// In fr, this message translates to:
  /// **'Corriger la dépense'**
  String get cashExpenseFormEditTitle;

  /// No description provided for @cashExpenseActionCorrect.
  ///
  /// In fr, this message translates to:
  /// **'Corriger'**
  String get cashExpenseActionCorrect;

  /// No description provided for @cashExpenseActionCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cashExpenseActionCancel;

  /// No description provided for @cashExpenseActionResubmit.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer'**
  String get cashExpenseActionResubmit;

  /// No description provided for @cashExpenseActionAddPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un justificatif'**
  String get cashExpenseActionAddPhoto;

  /// No description provided for @cashExpenseCancelReasonTitle.
  ///
  /// In fr, this message translates to:
  /// **'Motif de l\'annulation'**
  String get cashExpenseCancelReasonTitle;

  /// No description provided for @cashExpenseCancelConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la dépense'**
  String get cashExpenseCancelConfirm;

  /// No description provided for @cashExpenseCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Dépense annulée. En attente d\'envoi.'**
  String get cashExpenseCancelled;

  /// No description provided for @cashExpenseResubmitTitle.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer la dépense'**
  String get cashExpenseResubmitTitle;

  /// No description provided for @cashExpenseResubmitHint.
  ///
  /// In fr, this message translates to:
  /// **'Expliquez la correction apportée'**
  String get cashExpenseResubmitHint;

  /// No description provided for @cashExpenseResubmitRequired.
  ///
  /// In fr, this message translates to:
  /// **'Expliquez la correction apportée.'**
  String get cashExpenseResubmitRequired;

  /// No description provided for @cashExpenseResubmitted.
  ///
  /// In fr, this message translates to:
  /// **'Dépense renvoyée. En attente d\'envoi.'**
  String get cashExpenseResubmitted;

  /// No description provided for @cashExpenseReviewNoteLabel.
  ///
  /// In fr, this message translates to:
  /// **'Motif du conducteur de travaux'**
  String get cashExpenseReviewNoteLabel;

  /// No description provided for @cashExpenseHolderReplyLabel.
  ///
  /// In fr, this message translates to:
  /// **'Votre réponse'**
  String get cashExpenseHolderReplyLabel;

  /// No description provided for @cashExpensePhotosTitle.
  ///
  /// In fr, this message translates to:
  /// **'Justificatifs'**
  String get cashExpensePhotosTitle;

  /// No description provided for @cashExpenseNoPhotos.
  ///
  /// In fr, this message translates to:
  /// **'Aucun justificatif.'**
  String get cashExpenseNoPhotos;

  /// No description provided for @cashExpenseAlreadyQueued.
  ///
  /// In fr, this message translates to:
  /// **'Déjà en attente d\'envoi.'**
  String get cashExpenseAlreadyQueued;

  /// No description provided for @cashExpensePhotoAdded.
  ///
  /// In fr, this message translates to:
  /// **'Justificatif ajouté. En attente d\'envoi.'**
  String get cashExpensePhotoAdded;

  /// No description provided for @cashNewReturn.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle restitution'**
  String get cashNewReturn;

  /// No description provided for @cashPaymentModeCash.
  ///
  /// In fr, this message translates to:
  /// **'Espèces'**
  String get cashPaymentModeCash;

  /// No description provided for @cashPaymentModeCheque.
  ///
  /// In fr, this message translates to:
  /// **'Chèque'**
  String get cashPaymentModeCheque;

  /// No description provided for @cashPaymentModeBankTransfer.
  ///
  /// In fr, this message translates to:
  /// **'Virement bancaire'**
  String get cashPaymentModeBankTransfer;

  /// No description provided for @cashTransferPaymentModeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Mode de paiement'**
  String get cashTransferPaymentModeLabel;

  /// No description provided for @cashTransferReferenceLabel.
  ///
  /// In fr, this message translates to:
  /// **'Référence'**
  String get cashTransferReferenceLabel;

  /// No description provided for @cashTransferActionConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get cashTransferActionConfirm;

  /// No description provided for @cashTransferActionDispute.
  ///
  /// In fr, this message translates to:
  /// **'Contester'**
  String get cashTransferActionDispute;

  /// No description provided for @cashTransferActionCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cashTransferActionCancel;

  /// No description provided for @cashTransferConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Alimentation confirmée.'**
  String get cashTransferConfirmed;

  /// No description provided for @cashTransferDisputeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Motif de la contestation'**
  String get cashTransferDisputeTitle;

  /// No description provided for @cashTransferDisputeConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Contester'**
  String get cashTransferDisputeConfirm;

  /// No description provided for @cashTransferDisputed.
  ///
  /// In fr, this message translates to:
  /// **'Contestation enregistrée. En attente d\'envoi.'**
  String get cashTransferDisputed;

  /// No description provided for @cashTransferCancelTitle.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la restitution'**
  String get cashTransferCancelTitle;

  /// No description provided for @cashTransferCancelHint.
  ///
  /// In fr, this message translates to:
  /// **'Expliquez le motif de l\'annulation'**
  String get cashTransferCancelHint;

  /// No description provided for @cashTransferCancelRequired.
  ///
  /// In fr, this message translates to:
  /// **'Expliquez le motif de l\'annulation.'**
  String get cashTransferCancelRequired;

  /// No description provided for @cashTransferCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Restitution annulée. En attente d\'envoi.'**
  String get cashTransferCancelled;

  /// No description provided for @cashReturnFormTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle restitution'**
  String get cashReturnFormTitle;

  /// No description provided for @cashReturnFormPaymentModeRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un mode de paiement.'**
  String get cashReturnFormPaymentModeRequired;

  /// No description provided for @cashReturnSavedPending.
  ///
  /// In fr, this message translates to:
  /// **'Restitution enregistrée. En attente d\'envoi.'**
  String get cashReturnSavedPending;

  /// No description provided for @teamOnlineOnly.
  ///
  /// In fr, this message translates to:
  /// **'Surfaces et ouvriers : connexion requise. Les zones affichées viennent du téléphone.'**
  String get teamOnlineOnly;

  /// No description provided for @zoneWholeBlock.
  ///
  /// In fr, this message translates to:
  /// **'Tout le bloc'**
  String get zoneWholeBlock;

  /// No description provided for @zoneBlockCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 zone} other{{count} zones}}'**
  String zoneBlockCount(int count);

  /// No description provided for @zoneArchivedBadge.
  ///
  /// In fr, this message translates to:
  /// **'Archivée'**
  String get zoneArchivedBadge;

  /// No description provided for @zoneShowMore.
  ///
  /// In fr, this message translates to:
  /// **'Afficher plus'**
  String get zoneShowMore;

  /// No description provided for @zoneAssignWorker.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un ouvrier'**
  String get zoneAssignWorker;

  /// No description provided for @zoneNoWorker.
  ///
  /// In fr, this message translates to:
  /// **'Aucun ouvrier sur cette zone.'**
  String get zoneNoWorker;

  /// No description provided for @taskStatusPlanned.
  ///
  /// In fr, this message translates to:
  /// **'À venir'**
  String get taskStatusPlanned;

  /// No description provided for @taskStatusInProgress.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get taskStatusInProgress;

  /// No description provided for @taskStatusDone.
  ///
  /// In fr, this message translates to:
  /// **'Terminé'**
  String get taskStatusDone;

  /// No description provided for @taskStatusAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Réceptionné'**
  String get taskStatusAccepted;

  /// No description provided for @taskStatusCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulé'**
  String get taskStatusCancelled;

  /// No description provided for @taskProgressAction.
  ///
  /// In fr, this message translates to:
  /// **'Avancement'**
  String get taskProgressAction;

  /// No description provided for @taskCompleteAction.
  ///
  /// In fr, this message translates to:
  /// **'Terminer'**
  String get taskCompleteAction;

  /// No description provided for @taskProgressTitle.
  ///
  /// In fr, this message translates to:
  /// **'Avancement du travail'**
  String get taskProgressTitle;

  /// No description provided for @taskProgressSaved.
  ///
  /// In fr, this message translates to:
  /// **'Avancement enregistré.'**
  String get taskProgressSaved;

  /// No description provided for @taskCompleteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Terminer ce travail ?'**
  String get taskCompleteTitle;

  /// No description provided for @taskCompleteBody.
  ///
  /// In fr, this message translates to:
  /// **'Il sera marqué terminé à la date d\'aujourd\'hui.'**
  String get taskCompleteBody;

  /// No description provided for @taskCompleted.
  ///
  /// In fr, this message translates to:
  /// **'Travail terminé.'**
  String get taskCompleted;

  /// No description provided for @taskAssignTitle.
  ///
  /// In fr, this message translates to:
  /// **'Confier un travail'**
  String get taskAssignTitle;

  /// No description provided for @taskWorker.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrier'**
  String get taskWorker;

  /// No description provided for @taskTrade.
  ///
  /// In fr, this message translates to:
  /// **'Métier'**
  String get taskTrade;

  /// No description provided for @taskUnit.
  ///
  /// In fr, this message translates to:
  /// **'Unité'**
  String get taskUnit;

  /// No description provided for @taskQuantity.
  ///
  /// In fr, this message translates to:
  /// **'Quantité'**
  String get taskQuantity;

  /// No description provided for @taskPlannedDate.
  ///
  /// In fr, this message translates to:
  /// **'Date prévue'**
  String get taskPlannedDate;

  /// No description provided for @taskWorkerRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un ouvrier.'**
  String get taskWorkerRequired;

  /// No description provided for @taskTradeRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un métier.'**
  String get taskTradeRequired;

  /// No description provided for @taskQuantityInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez une quantité supérieure à 0.'**
  String get taskQuantityInvalid;

  /// No description provided for @taskCreated.
  ///
  /// In fr, this message translates to:
  /// **'Travail confié.'**
  String get taskCreated;

  /// No description provided for @taskNoWorkerYet.
  ///
  /// In fr, this message translates to:
  /// **'Aucun ouvrier sur ce chantier : recrutez-en un.'**
  String get taskNoWorkerYet;

  /// No description provided for @workersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ouvriers'**
  String get workersTitle;

  /// No description provided for @workersOnSite.
  ///
  /// In fr, this message translates to:
  /// **'Sur ce chantier'**
  String get workersOnSite;

  /// No description provided for @workersNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucun ouvrier affecté à ce chantier.'**
  String get workersNone;

  /// No description provided for @workersToRecruit.
  ///
  /// In fr, this message translates to:
  /// **'Ouvriers à recruter'**
  String get workersToRecruit;

  /// No description provided for @workersNoneToRecruit.
  ///
  /// In fr, this message translates to:
  /// **'Aucun autre ouvrier disponible.'**
  String get workersNoneToRecruit;

  /// No description provided for @workersSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un ouvrier'**
  String get workersSearchHint;

  /// No description provided for @workerRecruit.
  ///
  /// In fr, this message translates to:
  /// **'Recruter'**
  String get workerRecruit;

  /// No description provided for @workerRecruited.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrier affecté au chantier.'**
  String get workerRecruited;

  /// No description provided for @workerNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouvel ouvrier'**
  String get workerNew;

  /// No description provided for @workerFullName.
  ///
  /// In fr, this message translates to:
  /// **'Nom complet'**
  String get workerFullName;

  /// No description provided for @workerPhone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone (facultatif)'**
  String get workerPhone;

  /// No description provided for @workerTrades.
  ///
  /// In fr, this message translates to:
  /// **'Métiers'**
  String get workerTrades;

  /// No description provided for @workerNameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez le nom.'**
  String get workerNameRequired;

  /// No description provided for @workerTradesRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez au moins un métier.'**
  String get workerTradesRequired;

  /// No description provided for @workerCreated.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrier créé et affecté au chantier.'**
  String get workerCreated;

  /// No description provided for @workerEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l\'ouvrier'**
  String get workerEdit;

  /// No description provided for @workerUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrier modifié.'**
  String get workerUpdated;

  /// No description provided for @workerRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get workerRemove;

  /// No description provided for @workerRemoved.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrier retiré du chantier.'**
  String get workerRemoved;

  /// No description provided for @teamSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get teamSave;

  /// No description provided for @teamNeedsNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Connexion requise pour cette action.'**
  String get teamNeedsNetwork;

  /// No description provided for @roomTypeFloor.
  ///
  /// In fr, this message translates to:
  /// **'Étage'**
  String get roomTypeFloor;

  /// No description provided for @roomTypeApartment.
  ///
  /// In fr, this message translates to:
  /// **'Appartement'**
  String get roomTypeApartment;

  /// No description provided for @roomTypeBedroom.
  ///
  /// In fr, this message translates to:
  /// **'Chambre'**
  String get roomTypeBedroom;

  /// No description provided for @structureCreateBlock.
  ///
  /// In fr, this message translates to:
  /// **'Créer un bloc (étages, appartements…)'**
  String get structureCreateBlock;

  /// No description provided for @structureAddChildren.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter des sous-zones'**
  String get structureAddChildren;

  /// No description provided for @structureTitleBlock.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau bloc'**
  String get structureTitleBlock;

  /// No description provided for @structureTitleChildren.
  ///
  /// In fr, this message translates to:
  /// **'Sous-zones'**
  String get structureTitleChildren;

  /// No description provided for @structureInside.
  ///
  /// In fr, this message translates to:
  /// **'Dans : {zone}'**
  String structureInside(String zone);

  /// No description provided for @structureBlockName.
  ///
  /// In fr, this message translates to:
  /// **'Nom du bloc'**
  String get structureBlockName;

  /// No description provided for @structureBlockHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. Bloc A'**
  String get structureBlockHint;

  /// No description provided for @structureBlockRequired.
  ///
  /// In fr, this message translates to:
  /// **'Le nom du bloc est obligatoire.'**
  String get structureBlockRequired;

  /// No description provided for @structureLevel.
  ///
  /// In fr, this message translates to:
  /// **'Niveau {n}'**
  String structureLevel(int n);

  /// No description provided for @structureType.
  ///
  /// In fr, this message translates to:
  /// **'Type de zone'**
  String get structureType;

  /// No description provided for @structureCount.
  ///
  /// In fr, this message translates to:
  /// **'Nombre'**
  String get structureCount;

  /// No description provided for @structureStartNumber.
  ///
  /// In fr, this message translates to:
  /// **'Premier numéro'**
  String get structureStartNumber;

  /// No description provided for @structureArea.
  ///
  /// In fr, this message translates to:
  /// **'Superficie de chacune (m²)'**
  String get structureArea;

  /// No description provided for @structureElevationStart.
  ///
  /// In fr, this message translates to:
  /// **'Cote de la première (m)'**
  String get structureElevationStart;

  /// No description provided for @structureElevationStep.
  ///
  /// In fr, this message translates to:
  /// **'Écart entre deux (m)'**
  String get structureElevationStep;

  /// No description provided for @structureMoreOptions.
  ///
  /// In fr, this message translates to:
  /// **'Numéros et cotes'**
  String get structureMoreOptions;

  /// No description provided for @structureAddLevel.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un niveau à l\'intérieur'**
  String get structureAddLevel;

  /// No description provided for @structureAddSibling.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une zone au même niveau (couloir, douche…)'**
  String get structureAddSibling;

  /// No description provided for @structureSameLevel.
  ///
  /// In fr, this message translates to:
  /// **'Au même niveau que le précédent'**
  String get structureSameLevel;

  /// No description provided for @structureNewType.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau type de zone (couloir, douche, toilettes…)'**
  String get structureNewType;

  /// No description provided for @structureRemoveLevel.
  ///
  /// In fr, this message translates to:
  /// **'Retirer ce niveau'**
  String get structureRemoveLevel;

  /// No description provided for @structureTotal.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 zone sera créée} other{{count} zones seront créées}}'**
  String structureTotal(int count);

  /// No description provided for @structureTooMany.
  ///
  /// In fr, this message translates to:
  /// **'Trop de zones : 1 000 au maximum à la fois.'**
  String get structureTooMany;

  /// No description provided for @structureInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez les nombres, les superficies et les cotes.'**
  String get structureInvalid;

  /// No description provided for @structureSave.
  ///
  /// In fr, this message translates to:
  /// **'Créer les zones'**
  String get structureSave;

  /// No description provided for @structureCreated.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 zone créée} other{{count} zones créées}}'**
  String structureCreated(int count);

  /// No description provided for @structureAlreadyDone.
  ///
  /// In fr, this message translates to:
  /// **'Ces zones sont déjà créées.'**
  String get structureAlreadyDone;

  /// No description provided for @structureNeedsNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Connexion requise pour créer une structure de zones.'**
  String get structureNeedsNetwork;

  /// No description provided for @zoneChildCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 sous-zone} other{{count} sous-zones}}'**
  String zoneChildCount(int count);

  /// No description provided for @zoneContents.
  ///
  /// In fr, this message translates to:
  /// **'Contenu'**
  String get zoneContents;

  /// No description provided for @zoneNoChildren.
  ///
  /// In fr, this message translates to:
  /// **'Aucune sous-zone pour l\'instant.'**
  String get zoneNoChildren;

  /// No description provided for @zoneOpen.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir'**
  String get zoneOpen;

  /// No description provided for @roomTypeNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau type'**
  String get roomTypeNew;

  /// No description provided for @roomTypeNewTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau type de local'**
  String get roomTypeNewTitle;

  /// No description provided for @roomTypeNameFr.
  ///
  /// In fr, this message translates to:
  /// **'Nom en français'**
  String get roomTypeNameFr;

  /// No description provided for @roomTypeNameAr.
  ///
  /// In fr, this message translates to:
  /// **'Nom en arabe (facultatif)'**
  String get roomTypeNameAr;

  /// No description provided for @roomTypeNameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Le nom en français est obligatoire.'**
  String get roomTypeNameRequired;

  /// No description provided for @roomTypeCreate.
  ///
  /// In fr, this message translates to:
  /// **'Créer le type'**
  String get roomTypeCreate;

  /// No description provided for @errorCategorieExistante.
  ///
  /// In fr, this message translates to:
  /// **'Une catégorie de même nom existe déjà.'**
  String get errorCategorieExistante;

  /// No description provided for @errorCategorieSysteme.
  ///
  /// In fr, this message translates to:
  /// **'Cette catégorie du système ne se désactive pas et exige toujours une personne.'**
  String get errorCategorieSysteme;

  /// No description provided for @cashCategoriesManage.
  ///
  /// In fr, this message translates to:
  /// **'Gérer les catégories'**
  String get cashCategoriesManage;

  /// No description provided for @cashCategoriesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Catégories de dépense'**
  String get cashCategoriesTitle;

  /// No description provided for @cashCategoryNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle catégorie'**
  String get cashCategoryNew;

  /// No description provided for @cashCategoryEditTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la catégorie'**
  String get cashCategoryEditTitle;

  /// No description provided for @cashCategoryNameFr.
  ///
  /// In fr, this message translates to:
  /// **'Nom en français'**
  String get cashCategoryNameFr;

  /// No description provided for @cashCategoryNameAr.
  ///
  /// In fr, this message translates to:
  /// **'Nom en arabe (facultatif)'**
  String get cashCategoryNameAr;

  /// No description provided for @cashCategoryRequiresPerson.
  ///
  /// In fr, this message translates to:
  /// **'Personne payée obligatoire'**
  String get cashCategoryRequiresPerson;

  /// No description provided for @cashCategoryRequiresNote.
  ///
  /// In fr, this message translates to:
  /// **'Remarque obligatoire'**
  String get cashCategoryRequiresNote;

  /// No description provided for @cashCategorySave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get cashCategorySave;

  /// No description provided for @cashCategoryDisable.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver'**
  String get cashCategoryDisable;

  /// No description provided for @cashCategoryEnable.
  ///
  /// In fr, this message translates to:
  /// **'Réactiver'**
  String get cashCategoryEnable;

  /// No description provided for @cashCategoryInactive.
  ///
  /// In fr, this message translates to:
  /// **'Désactivée'**
  String get cashCategoryInactive;

  /// No description provided for @cashCategorySystem.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie du système'**
  String get cashCategorySystem;

  /// No description provided for @cashCategoryNeedsNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Connexion nécessaire pour gérer les catégories.'**
  String get cashCategoryNeedsNetwork;

  /// No description provided for @cashCategoryNameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Le nom est obligatoire.'**
  String get cashCategoryNameRequired;

  /// No description provided for @cashOpenButton.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle caisse'**
  String get cashOpenButton;

  /// No description provided for @cashOpenTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir une caisse'**
  String get cashOpenTitle;

  /// No description provided for @cashOpenHolder.
  ///
  /// In fr, this message translates to:
  /// **'Chef de chantier'**
  String get cashOpenHolder;

  /// No description provided for @cashOpenSite.
  ///
  /// In fr, this message translates to:
  /// **'Chantier'**
  String get cashOpenSite;

  /// No description provided for @cashOpenAmount.
  ///
  /// In fr, this message translates to:
  /// **'Premier montant remis'**
  String get cashOpenAmount;

  /// No description provided for @cashOpenThreshold.
  ///
  /// In fr, this message translates to:
  /// **'Seuil « solde bas » (facultatif)'**
  String get cashOpenThreshold;

  /// No description provided for @cashOpenSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir la caisse'**
  String get cashOpenSubmit;

  /// No description provided for @cashOpenNoHolder.
  ///
  /// In fr, this message translates to:
  /// **'Aucun chef de chantier n\'a de chantier sans caisse ouverte.'**
  String get cashOpenNoHolder;

  /// No description provided for @cashOpenClosed.
  ///
  /// In fr, this message translates to:
  /// **'L\'ouverture de caisse est fermée sur ce serveur.'**
  String get cashOpenClosed;

  /// No description provided for @cashOpenHolderRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un chef de chantier.'**
  String get cashOpenHolderRequired;

  /// No description provided for @cashOpenSiteRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un chantier.'**
  String get cashOpenSiteRequired;

  /// No description provided for @cashOpenThresholdInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Entrez un seuil valide, en DZD (0 ou plus).'**
  String get cashOpenThresholdInvalid;

  /// No description provided for @cashOpenNeedsNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Connexion nécessaire pour ouvrir une caisse.'**
  String get cashOpenNeedsNetwork;

  /// No description provided for @cashOpenDone.
  ///
  /// In fr, this message translates to:
  /// **'Caisse {box} ouverte ({name}). Le chef doit confirmer la remise.'**
  String cashOpenDone(String box, String name);

  /// No description provided for @roomTypeNeedsNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Connexion requise pour créer un type de local.'**
  String get roomTypeNeedsNetwork;

  /// No description provided for @errorTypeLocalExistant.
  ///
  /// In fr, this message translates to:
  /// **'Un type de local porte déjà ce nom.'**
  String get errorTypeLocalExistant;

  /// No description provided for @zoneArea.
  ///
  /// In fr, this message translates to:
  /// **'Superficie'**
  String get zoneArea;

  /// No description provided for @zoneAreaLabel.
  ///
  /// In fr, this message translates to:
  /// **'Superficie (facultative)'**
  String get zoneAreaLabel;

  /// No description provided for @zoneAreaHelp.
  ///
  /// In fr, this message translates to:
  /// **'En m², 2 décimales au plus.'**
  String get zoneAreaHelp;

  /// No description provided for @zoneAreaInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Superficie supérieure à 0, 2 décimales au plus.'**
  String get zoneAreaInvalid;

  /// No description provided for @zonePreview.
  ///
  /// In fr, this message translates to:
  /// **'Aperçu'**
  String get zonePreview;

  /// No description provided for @zoneDuplicate.
  ///
  /// In fr, this message translates to:
  /// **'Dupliquer'**
  String get zoneDuplicate;

  /// No description provided for @zoneDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get zoneDelete;

  /// No description provided for @zoneDuplicateTitleBlock.
  ///
  /// In fr, this message translates to:
  /// **'Dupliquer le bloc'**
  String get zoneDuplicateTitleBlock;

  /// No description provided for @zoneDuplicateTitleZone.
  ///
  /// In fr, this message translates to:
  /// **'Dupliquer la zone'**
  String get zoneDuplicateTitleZone;

  /// No description provided for @zoneDuplicateBlockName.
  ///
  /// In fr, this message translates to:
  /// **'Nom du nouveau bloc'**
  String get zoneDuplicateBlockName;

  /// No description provided for @zoneDuplicateBlockHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. Bloc B'**
  String get zoneDuplicateBlockHint;

  /// No description provided for @zoneDuplicateBlockRequired.
  ///
  /// In fr, this message translates to:
  /// **'Le nom du nouveau bloc est obligatoire.'**
  String get zoneDuplicateBlockRequired;

  /// No description provided for @zoneDuplicateCount.
  ///
  /// In fr, this message translates to:
  /// **'Nombre de copies (1 à 50)'**
  String get zoneDuplicateCount;

  /// No description provided for @zoneDuplicateElevation.
  ///
  /// In fr, this message translates to:
  /// **'Cote de la copie (m, facultatif)'**
  String get zoneDuplicateElevation;

  /// No description provided for @zoneDuplicateInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez le nombre de copies et la cote.'**
  String get zoneDuplicateInvalid;

  /// No description provided for @zoneDuplicateContains.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune sous-zone à copier.} =1{1 sous-zone sera copiée avec elle.} other{{count} sous-zones seront copiées avec elle.}}'**
  String zoneDuplicateContains(int count);

  /// No description provided for @zoneDuplicateSave.
  ///
  /// In fr, this message translates to:
  /// **'Dupliquer'**
  String get zoneDuplicateSave;

  /// No description provided for @zoneDuplicated.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 zone copiée} other{{count} zones copiées}}'**
  String zoneDuplicated(int count);

  /// No description provided for @zoneNeedsNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Connexion requise pour dupliquer ou supprimer une zone.'**
  String get zoneNeedsNetwork;

  /// No description provided for @zoneDeleteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cette zone ?'**
  String get zoneDeleteTitle;

  /// No description provided for @zoneDeleteBody.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{La zone sera supprimée.} =1{La zone et sa sous-zone seront supprimées.} other{La zone et ses {count} sous-zones seront supprimées.}} C\'est possible tant que le travail n\'a pas commencé ; ensuite, il faut l\'archiver.'**
  String zoneDeleteBody(int count);

  /// No description provided for @zoneDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Zone supprimée'**
  String get zoneDeleted;

  /// No description provided for @errorZoneUtilisee.
  ///
  /// In fr, this message translates to:
  /// **'Cette zone est déjà utilisée (travaux ou demandes) : archivez-la au lieu de la supprimer.'**
  String get errorZoneUtilisee;

  /// No description provided for @attendanceTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pointage'**
  String get attendanceTitle;

  /// No description provided for @attendancePresent.
  ///
  /// In fr, this message translates to:
  /// **'Présent'**
  String get attendancePresent;

  /// No description provided for @attendanceAbsent.
  ///
  /// In fr, this message translates to:
  /// **'Absent'**
  String get attendanceAbsent;

  /// No description provided for @attendanceHalfDay.
  ///
  /// In fr, this message translates to:
  /// **'Demi-journée'**
  String get attendanceHalfDay;

  /// No description provided for @attendanceLate.
  ///
  /// In fr, this message translates to:
  /// **'Retard'**
  String get attendanceLate;

  /// No description provided for @attendanceToday.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui · {date}'**
  String attendanceToday(String date);

  /// No description provided for @attendancePreviousDay.
  ///
  /// In fr, this message translates to:
  /// **'Jour précédent'**
  String get attendancePreviousDay;

  /// No description provided for @attendanceNextDay.
  ///
  /// In fr, this message translates to:
  /// **'Jour suivant'**
  String get attendanceNextDay;

  /// No description provided for @attendanceDaySummary.
  ///
  /// In fr, this message translates to:
  /// **'Absents : {absent} · Demi-journées : {halfDay} · Retards : {late}'**
  String attendanceDaySummary(String absent, String halfDay, String late);

  /// No description provided for @attendanceMonthSummary.
  ///
  /// In fr, this message translates to:
  /// **'Ce mois — absences : {absent} · demi-journées : {halfDay} · retards : {late}'**
  String attendanceMonthSummary(String absent, String halfDay, String late);

  /// No description provided for @attendanceNoteAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un motif'**
  String get attendanceNoteAdd;

  /// No description provided for @attendanceNoteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Motif'**
  String get attendanceNoteTitle;

  /// No description provided for @attendanceToCheck.
  ///
  /// In fr, this message translates to:
  /// **'À vérifier : la saisie de ce téléphone n\'a pas été retenue'**
  String get attendanceToCheck;

  /// No description provided for @attendanceRecordedBy.
  ///
  /// In fr, this message translates to:
  /// **'Signalé par {name}'**
  String attendanceRecordedBy(String name);

  /// No description provided for @attendanceEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune personne sur ce chantier. Synchronisez, ou affectez des ouvriers.'**
  String get attendanceEmpty;

  /// No description provided for @pendingEntityAttendance.
  ///
  /// In fr, this message translates to:
  /// **'Pointage'**
  String get pendingEntityAttendance;

  /// No description provided for @zoneEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get zoneEdit;

  /// No description provided for @zoneEditTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la zone'**
  String get zoneEditTitle;

  /// No description provided for @zoneUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Zone modifiée.'**
  String get zoneUpdated;

  /// No description provided for @phoneCall.
  ///
  /// In fr, this message translates to:
  /// **'Appeler'**
  String get phoneCall;

  /// No description provided for @phoneCallTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Appeler {name}'**
  String phoneCallTooltip(String name);

  /// No description provided for @phoneCallNoApp.
  ///
  /// In fr, this message translates to:
  /// **'Aucune application ne peut passer l\'appel.'**
  String get phoneCallNoApp;

  /// No description provided for @tasksTitle.
  ///
  /// In fr, this message translates to:
  /// **'Tâches et travail'**
  String get tasksTitle;

  /// No description provided for @tasksTabTasks.
  ///
  /// In fr, this message translates to:
  /// **'Tâches'**
  String get tasksTabTasks;

  /// No description provided for @tasksTabReport.
  ///
  /// In fr, this message translates to:
  /// **'Travail par ouvrier'**
  String get tasksTabReport;

  /// No description provided for @taskNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle tâche'**
  String get taskNew;

  /// No description provided for @taskEditTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la tâche {number}'**
  String taskEditTitle(String number);

  /// No description provided for @taskEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune tâche.'**
  String get taskEmpty;

  /// No description provided for @taskNoResults.
  ///
  /// In fr, this message translates to:
  /// **'Aucune tâche ne correspond aux filtres.'**
  String get taskNoResults;

  /// No description provided for @taskFilterZone.
  ///
  /// In fr, this message translates to:
  /// **'Zone'**
  String get taskFilterZone;

  /// No description provided for @taskFilterAllZones.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les zones'**
  String get taskFilterAllZones;

  /// No description provided for @taskFilterWorker.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrier'**
  String get taskFilterWorker;

  /// No description provided for @taskFilterAllWorkers.
  ///
  /// In fr, this message translates to:
  /// **'Tous les ouvriers'**
  String get taskFilterAllWorkers;

  /// No description provided for @taskFilterAllStatuses.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get taskFilterAllStatuses;

  /// No description provided for @taskFiltersReset.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser les filtres'**
  String get taskFiltersReset;

  /// No description provided for @taskPlannedOn.
  ///
  /// In fr, this message translates to:
  /// **'Prévue le {date}'**
  String taskPlannedOn(String date);

  /// No description provided for @taskDoneOn.
  ///
  /// In fr, this message translates to:
  /// **'Terminée le {date}'**
  String taskDoneOn(String date);

  /// No description provided for @taskActionStart.
  ///
  /// In fr, this message translates to:
  /// **'Démarrer'**
  String get taskActionStart;

  /// No description provided for @taskActionAccept.
  ///
  /// In fr, this message translates to:
  /// **'Réceptionner'**
  String get taskActionAccept;

  /// No description provided for @taskActionCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la tâche'**
  String get taskActionCancel;

  /// No description provided for @taskActionRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer l\'ouvrier'**
  String get taskActionRemove;

  /// No description provided for @taskActionStop.
  ///
  /// In fr, this message translates to:
  /// **'Arrêter'**
  String get taskActionStop;

  /// No description provided for @taskActionEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get taskActionEdit;

  /// No description provided for @taskLoadMore.
  ///
  /// In fr, this message translates to:
  /// **'Afficher plus'**
  String get taskLoadMore;

  /// No description provided for @taskPaid.
  ///
  /// In fr, this message translates to:
  /// **'Payée'**
  String get taskPaid;

  /// No description provided for @taskPaidPartial.
  ///
  /// In fr, this message translates to:
  /// **'Payée à {value} %'**
  String taskPaidPartial(int value);

  /// No description provided for @taskInPayslip.
  ///
  /// In fr, this message translates to:
  /// **'Sur une fiche de paie'**
  String get taskInPayslip;

  /// No description provided for @taskZonesLabel.
  ///
  /// In fr, this message translates to:
  /// **'Zones (plusieurs possibles)'**
  String get taskZonesLabel;

  /// No description provided for @taskZoneLabel.
  ///
  /// In fr, this message translates to:
  /// **'Zone'**
  String get taskZoneLabel;

  /// No description provided for @taskZonesPick.
  ///
  /// In fr, this message translates to:
  /// **'Choisir les zones'**
  String get taskZonesPick;

  /// No description provided for @taskZonesSearch.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher une zone'**
  String get taskZonesSearch;

  /// No description provided for @taskZonesNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucune zone'**
  String get taskZonesNone;

  /// No description provided for @taskZonesChosen.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 zone choisie} other{{count} zones choisies}}'**
  String taskZonesChosen(int count);

  /// No description provided for @taskZonesRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez au moins une zone.'**
  String get taskZonesRequired;

  /// No description provided for @taskQuantityFor.
  ///
  /// In fr, this message translates to:
  /// **'Quantité · {zone}'**
  String taskQuantityFor(String zone);

  /// No description provided for @taskAreaHint.
  ///
  /// In fr, this message translates to:
  /// **'Superficie de la zone : {area} m²'**
  String taskAreaHint(String area);

  /// No description provided for @taskAlreadyDone.
  ///
  /// In fr, this message translates to:
  /// **'Le travail est déjà terminé'**
  String get taskAlreadyDone;

  /// No description provided for @taskCompletedOn.
  ///
  /// In fr, this message translates to:
  /// **'Date de fin'**
  String get taskCompletedOn;

  /// No description provided for @taskNote.
  ///
  /// In fr, this message translates to:
  /// **'Remarque (facultative)'**
  String get taskNote;

  /// No description provided for @taskWorkerWillJoin.
  ///
  /// In fr, this message translates to:
  /// **'Cette personne sera ajoutée à ce chantier.'**
  String get taskWorkerWillJoin;

  /// No description provided for @taskOtherWorkers.
  ///
  /// In fr, this message translates to:
  /// **'Autres ouvriers'**
  String get taskOtherWorkers;

  /// No description provided for @taskSiteWorkers.
  ///
  /// In fr, this message translates to:
  /// **'Déjà sur ce chantier'**
  String get taskSiteWorkers;

  /// No description provided for @taskSaved.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 tâche enregistrée.} other{{count} tâches enregistrées.}}'**
  String taskSaved(int count);

  /// No description provided for @taskUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Tâche modifiée.'**
  String get taskUpdated;

  /// No description provided for @taskStarted.
  ///
  /// In fr, this message translates to:
  /// **'Tâche démarrée.'**
  String get taskStarted;

  /// No description provided for @taskCompletedMsg.
  ///
  /// In fr, this message translates to:
  /// **'Tâche terminée.'**
  String get taskCompletedMsg;

  /// No description provided for @taskAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Tâche réceptionnée.'**
  String get taskAccepted;

  /// No description provided for @taskCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Tâche annulée.'**
  String get taskCancelled;

  /// No description provided for @taskRemoved.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrier retiré de la tâche.'**
  String get taskRemoved;

  /// No description provided for @taskCompleteDateHelp.
  ///
  /// In fr, this message translates to:
  /// **'Date de fin de la tâche {number}'**
  String taskCompleteDateHelp(String number);

  /// No description provided for @taskAcceptTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réceptionner la tâche ?'**
  String get taskAcceptTitle;

  /// No description provided for @taskAcceptBody.
  ///
  /// In fr, this message translates to:
  /// **'La tâche {number} ne pourra plus être modifiée.'**
  String taskAcceptBody(String number);

  /// No description provided for @taskCancelTitle.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la tâche {number}'**
  String taskCancelTitle(String number);

  /// No description provided for @taskStopTitle.
  ///
  /// In fr, this message translates to:
  /// **'Arrêter la tâche {number}'**
  String taskStopTitle(String number);

  /// No description provided for @taskCancelReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif (obligatoire)'**
  String get taskCancelReason;

  /// No description provided for @taskRemoveTitle.
  ///
  /// In fr, this message translates to:
  /// **'Retirer {name} de la tâche ?'**
  String taskRemoveTitle(String name);

  /// No description provided for @taskRemoveBody.
  ///
  /// In fr, this message translates to:
  /// **'La tâche {number} n\'a pas commencé : l\'ouvrier est retiré de la zone. Elle reste visible comme annulée.'**
  String taskRemoveBody(String number);

  /// No description provided for @taskRemoveReason.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrier retiré avant le début'**
  String get taskRemoveReason;

  /// No description provided for @taskOnlineOnly.
  ///
  /// In fr, this message translates to:
  /// **'Les tâches se lisent et se saisissent avec une connexion.'**
  String get taskOnlineOnly;

  /// No description provided for @reportAllSite.
  ///
  /// In fr, this message translates to:
  /// **'Tout le chantier'**
  String get reportAllSite;

  /// No description provided for @reportMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois'**
  String get reportMonth;

  /// No description provided for @reportHelp.
  ///
  /// In fr, this message translates to:
  /// **'Seules les tâches terminées ou réceptionnées comptent, à leur date de fin.'**
  String get reportHelp;

  /// No description provided for @reportEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun travail terminé sur cette période.'**
  String get reportEmpty;

  /// No description provided for @reportTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total du chantier sur la période'**
  String get reportTotal;

  /// No description provided for @reportDone.
  ///
  /// In fr, this message translates to:
  /// **'Réalisé'**
  String get reportDone;

  /// No description provided for @reportAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Dont réceptionné {value}'**
  String reportAccepted(String value);

  /// No description provided for @reportTaskZoneCount.
  ///
  /// In fr, this message translates to:
  /// **'{tasks} tâches · {zones} zones'**
  String reportTaskZoneCount(int tasks, int zones);

  /// No description provided for @reportPickMonth.
  ///
  /// In fr, this message translates to:
  /// **'Choisir le mois'**
  String get reportPickMonth;

  /// No description provided for @unitsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Unités de mesure'**
  String get unitsTitle;

  /// No description provided for @unitsHelp.
  ///
  /// In fr, this message translates to:
  /// **'Modifiez les noms et symboles affichés. Les codes et les conversions (sac, kg, T) ne changent pas.'**
  String get unitsHelp;

  /// No description provided for @unitsOnlineOnly.
  ///
  /// In fr, this message translates to:
  /// **'Connexion requise pour gérer les unités.'**
  String get unitsOnlineOnly;

  /// No description provided for @unitEditTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l\'unité'**
  String get unitEditTitle;

  /// No description provided for @unitNameFr.
  ///
  /// In fr, this message translates to:
  /// **'Nom (français)'**
  String get unitNameFr;

  /// No description provided for @unitNameAr.
  ///
  /// In fr, this message translates to:
  /// **'Nom (arabe, facultatif)'**
  String get unitNameAr;

  /// No description provided for @unitSymbolFr.
  ///
  /// In fr, this message translates to:
  /// **'Symbole (français)'**
  String get unitSymbolFr;

  /// No description provided for @unitSymbolAr.
  ///
  /// In fr, this message translates to:
  /// **'Symbole (arabe, facultatif)'**
  String get unitSymbolAr;

  /// No description provided for @unitNameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Le nom est obligatoire.'**
  String get unitNameRequired;

  /// No description provided for @unitSymbolRequired.
  ///
  /// In fr, this message translates to:
  /// **'Le symbole est obligatoire.'**
  String get unitSymbolRequired;

  /// No description provided for @unitSaved.
  ///
  /// In fr, this message translates to:
  /// **'Unité modifiée.'**
  String get unitSaved;

  /// No description provided for @unitActivated.
  ///
  /// In fr, this message translates to:
  /// **'Unité activée.'**
  String get unitActivated;

  /// No description provided for @unitDeactivated.
  ///
  /// In fr, this message translates to:
  /// **'Unité désactivée : elle n\'est plus proposée à la saisie.'**
  String get unitDeactivated;

  /// No description provided for @unitInactiveBadge.
  ///
  /// In fr, this message translates to:
  /// **'Désactivée'**
  String get unitInactiveBadge;

  /// No description provided for @errorUniteExistante.
  ///
  /// In fr, this message translates to:
  /// **'Une unité porte déjà ce nom.'**
  String get errorUniteExistante;

  /// No description provided for @attendanceMonthTitle.
  ///
  /// In fr, this message translates to:
  /// **'Récapitulatif du mois'**
  String get attendanceMonthTitle;

  /// No description provided for @attendancePreviousMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois précédent'**
  String get attendancePreviousMonth;

  /// No description provided for @attendanceNextMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois suivant'**
  String get attendanceNextMonth;

  /// No description provided for @attendanceMonthNoMarks.
  ///
  /// In fr, this message translates to:
  /// **'Aucun signalement ce mois-ci : tout le monde était présent.'**
  String get attendanceMonthNoMarks;

  /// No description provided for @cashFollowTitle.
  ///
  /// In fr, this message translates to:
  /// **'Suivi des caisses'**
  String get cashFollowTitle;

  /// No description provided for @cashFollowBoxesTab.
  ///
  /// In fr, this message translates to:
  /// **'Caisses'**
  String get cashFollowBoxesTab;

  /// No description provided for @cashFollowControlTab.
  ///
  /// In fr, this message translates to:
  /// **'À contrôler'**
  String get cashFollowControlTab;

  /// No description provided for @cashFollowIncludeClosed.
  ///
  /// In fr, this message translates to:
  /// **'Afficher les caisses clôturées'**
  String get cashFollowIncludeClosed;

  /// No description provided for @cashFollowEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune caisse.'**
  String get cashFollowEmpty;

  /// No description provided for @cashFollowNothingToControl.
  ///
  /// In fr, this message translates to:
  /// **'Aucune dépense à contrôler.'**
  String get cashFollowNothingToControl;

  /// No description provided for @cashFollowMore.
  ///
  /// In fr, this message translates to:
  /// **'Voir plus'**
  String get cashFollowMore;

  /// No description provided for @cashFollowTotals.
  ///
  /// In fr, this message translates to:
  /// **'Total ({count} caisses ouvertes)'**
  String cashFollowTotals(int count);

  /// No description provided for @cashFollowReceived.
  ///
  /// In fr, this message translates to:
  /// **'Reçu'**
  String get cashFollowReceived;

  /// No description provided for @cashFollowSpent.
  ///
  /// In fr, this message translates to:
  /// **'Dépensé'**
  String get cashFollowSpent;

  /// No description provided for @cashFollowReturned.
  ///
  /// In fr, this message translates to:
  /// **'Rendu'**
  String get cashFollowReturned;

  /// No description provided for @cashFollowRejected.
  ///
  /// In fr, this message translates to:
  /// **'Rejeté'**
  String get cashFollowRejected;

  /// No description provided for @cashFollowToControl.
  ///
  /// In fr, this message translates to:
  /// **'À contrôler ({count})'**
  String cashFollowToControl(int count);

  /// No description provided for @cashFollowLastOperation.
  ///
  /// In fr, this message translates to:
  /// **'Dernière opération'**
  String get cashFollowLastOperation;

  /// No description provided for @cashFollowPendingTransfers.
  ///
  /// In fr, this message translates to:
  /// **'Remises en cours'**
  String get cashFollowPendingTransfers;

  /// No description provided for @cashFollowLedger.
  ///
  /// In fr, this message translates to:
  /// **'Journal'**
  String get cashFollowLedger;

  /// No description provided for @cashFollowLedgerEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune opération.'**
  String get cashFollowLedgerEmpty;

  /// No description provided for @cashFollowBalanceAfter.
  ///
  /// In fr, this message translates to:
  /// **'Solde après'**
  String get cashFollowBalanceAfter;

  /// No description provided for @cashFollowHolder.
  ///
  /// In fr, this message translates to:
  /// **'Chef'**
  String get cashFollowHolder;

  /// No description provided for @cashFollowHolderReply.
  ///
  /// In fr, this message translates to:
  /// **'Réponse du chef'**
  String get cashFollowHolderReply;

  /// No description provided for @cashFollowReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif'**
  String get cashFollowReason;

  /// No description provided for @cashFollowReviewNote.
  ///
  /// In fr, this message translates to:
  /// **'Remarque du contrôle'**
  String get cashFollowReviewNote;

  /// No description provided for @cashFollowApprove.
  ///
  /// In fr, this message translates to:
  /// **'Approuver'**
  String get cashFollowApprove;

  /// No description provided for @cashFollowApproved.
  ///
  /// In fr, this message translates to:
  /// **'Dépense approuvée.'**
  String get cashFollowApproved;

  /// No description provided for @cashFollowRequestInfo.
  ///
  /// In fr, this message translates to:
  /// **'Demander un complément'**
  String get cashFollowRequestInfo;

  /// No description provided for @cashFollowRequestInfoNote.
  ///
  /// In fr, this message translates to:
  /// **'Que faut-il compléter ?'**
  String get cashFollowRequestInfoNote;

  /// No description provided for @cashFollowRequestInfoDone.
  ///
  /// In fr, this message translates to:
  /// **'Complément demandé.'**
  String get cashFollowRequestInfoDone;

  /// No description provided for @cashFollowReject.
  ///
  /// In fr, this message translates to:
  /// **'Rejeter'**
  String get cashFollowReject;

  /// No description provided for @cashFollowRejectIntro.
  ///
  /// In fr, this message translates to:
  /// **'Le montant revient au solde du chef, qui en reste redevable.'**
  String get cashFollowRejectIntro;

  /// No description provided for @cashFollowRejectDone.
  ///
  /// In fr, this message translates to:
  /// **'Dépense rejetée.'**
  String get cashFollowRejectDone;

  /// No description provided for @cashFollowUndo.
  ///
  /// In fr, this message translates to:
  /// **'Annuler le contrôle'**
  String get cashFollowUndo;

  /// No description provided for @cashFollowUndoNote.
  ///
  /// In fr, this message translates to:
  /// **'Pourquoi annuler le contrôle ?'**
  String get cashFollowUndoNote;

  /// No description provided for @cashFollowUndone.
  ///
  /// In fr, this message translates to:
  /// **'Contrôle annulé.'**
  String get cashFollowUndone;

  /// No description provided for @cashReasonUnjustified.
  ///
  /// In fr, this message translates to:
  /// **'Non justifiée'**
  String get cashReasonUnjustified;

  /// No description provided for @cashReasonNotAllowed.
  ///
  /// In fr, this message translates to:
  /// **'Dépense non autorisée'**
  String get cashReasonNotAllowed;

  /// No description provided for @cashExpenseMarkLargeAmount.
  ///
  /// In fr, this message translates to:
  /// **'Gros montant'**
  String get cashExpenseMarkLargeAmount;

  /// No description provided for @cashExpenseMarkNoProof.
  ///
  /// In fr, this message translates to:
  /// **'Sans reçu'**
  String get cashExpenseMarkNoProof;

  /// No description provided for @cashExpenseMarkPhotoPending.
  ///
  /// In fr, this message translates to:
  /// **'Photo en attente'**
  String get cashExpenseMarkPhotoPending;

  /// No description provided for @cashExpenseMarkPossibleDuplicate.
  ///
  /// In fr, this message translates to:
  /// **'Doublon possible'**
  String get cashExpenseMarkPossibleDuplicate;

  /// No description provided for @cashExpenseMarkOld.
  ///
  /// In fr, this message translates to:
  /// **'Ancienne'**
  String get cashExpenseMarkOld;

  /// No description provided for @cashFollowFund.
  ///
  /// In fr, this message translates to:
  /// **'Alimenter'**
  String get cashFollowFund;

  /// No description provided for @cashFollowFundTitle.
  ///
  /// In fr, this message translates to:
  /// **'Alimenter la caisse'**
  String get cashFollowFundTitle;

  /// No description provided for @cashFollowFundAmount.
  ///
  /// In fr, this message translates to:
  /// **'Montant remis'**
  String get cashFollowFundAmount;

  /// No description provided for @cashFollowFundDone.
  ///
  /// In fr, this message translates to:
  /// **'Alimentation {number} enregistrée ({amount}). Le chef doit confirmer la réception.'**
  String cashFollowFundDone(String number, String amount);

  /// No description provided for @cashFollowHolderDisabled.
  ///
  /// In fr, this message translates to:
  /// **'Le chef est désactivé : on ne peut plus alimenter sa caisse.'**
  String get cashFollowHolderDisabled;

  /// No description provided for @cashFollowObservedReturn.
  ///
  /// In fr, this message translates to:
  /// **'Constater une restitution'**
  String get cashFollowObservedReturn;

  /// No description provided for @cashFollowObservedReturnTitle.
  ///
  /// In fr, this message translates to:
  /// **'Restitution constatée'**
  String get cashFollowObservedReturnTitle;

  /// No description provided for @cashFollowObservedReturnNote.
  ///
  /// In fr, this message translates to:
  /// **'Pourquoi le chef n\'a-t-il pas pu la saisir ?'**
  String get cashFollowObservedReturnNote;

  /// No description provided for @cashFollowObservedReturnDone.
  ///
  /// In fr, this message translates to:
  /// **'Restitution {number} constatée ({amount}).'**
  String cashFollowObservedReturnDone(String number, String amount);

  /// No description provided for @cashFollowTransferDate.
  ///
  /// In fr, this message translates to:
  /// **'Date de la remise'**
  String get cashFollowTransferDate;

  /// No description provided for @cashFollowTransferDateFuture.
  ///
  /// In fr, this message translates to:
  /// **'La date ne peut pas être dans le futur.'**
  String get cashFollowTransferDateFuture;

  /// No description provided for @cashFollowNoteRequired.
  ///
  /// In fr, this message translates to:
  /// **'Une remarque est obligatoire.'**
  String get cashFollowNoteRequired;

  /// No description provided for @cashFollowNeedsNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Connexion nécessaire pour cette opération.'**
  String get cashFollowNeedsNetwork;

  /// No description provided for @cashFollowThreshold.
  ///
  /// In fr, this message translates to:
  /// **'Seuil « solde bas »'**
  String get cashFollowThreshold;

  /// No description provided for @cashFollowThresholdHelp.
  ///
  /// In fr, this message translates to:
  /// **'Laissez vide pour ne pas avoir de seuil.'**
  String get cashFollowThresholdHelp;

  /// No description provided for @cashFollowThresholdDone.
  ///
  /// In fr, this message translates to:
  /// **'Seuil enregistré.'**
  String get cashFollowThresholdDone;

  /// No description provided for @cashFollowClose.
  ///
  /// In fr, this message translates to:
  /// **'Clôturer la caisse'**
  String get cashFollowClose;

  /// No description provided for @cashFollowCloseIntro.
  ///
  /// In fr, this message translates to:
  /// **'Clôturer la caisse de {name} ? Elle passera en lecture seule.'**
  String cashFollowCloseIntro(String name);

  /// No description provided for @cashFollowCloseBlocked.
  ///
  /// In fr, this message translates to:
  /// **'La clôture est impossible pour l\'instant :'**
  String get cashFollowCloseBlocked;

  /// No description provided for @cashFollowCloseBalance.
  ///
  /// In fr, this message translates to:
  /// **'Solde à régler : {amount}'**
  String cashFollowCloseBalance(String amount);

  /// No description provided for @cashFollowClosePending.
  ///
  /// In fr, this message translates to:
  /// **'Remises à traiter : {list}'**
  String cashFollowClosePending(String list);

  /// No description provided for @cashFollowCloseToControl.
  ///
  /// In fr, this message translates to:
  /// **'Dépenses à contrôler : {list}'**
  String cashFollowCloseToControl(String list);

  /// No description provided for @cashFollowCloseReady.
  ///
  /// In fr, this message translates to:
  /// **'Rien ne bloque la clôture : le solde est nul et plus rien n\'est à confirmer ni à contrôler.'**
  String get cashFollowCloseReady;

  /// No description provided for @cashFollowCloseDone.
  ///
  /// In fr, this message translates to:
  /// **'Caisse clôturée.'**
  String get cashFollowCloseDone;

  /// No description provided for @cashFollowFundingCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler l\'alimentation'**
  String get cashFollowFundingCancel;

  /// No description provided for @cashFollowFundingCancelNote.
  ///
  /// In fr, this message translates to:
  /// **'Pourquoi annuler cette alimentation ?'**
  String get cashFollowFundingCancelNote;

  /// No description provided for @cashFollowFundingCancelDone.
  ///
  /// In fr, this message translates to:
  /// **'Alimentation annulée.'**
  String get cashFollowFundingCancelDone;

  /// No description provided for @cashFollowReturnConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer la réception'**
  String get cashFollowReturnConfirm;

  /// No description provided for @cashFollowReturnConfirmDone.
  ///
  /// In fr, this message translates to:
  /// **'Restitution confirmée.'**
  String get cashFollowReturnConfirmDone;

  /// No description provided for @cashFollowReturnDispute.
  ///
  /// In fr, this message translates to:
  /// **'Contester la restitution'**
  String get cashFollowReturnDispute;

  /// No description provided for @cashFollowReturnDisputeNote.
  ///
  /// In fr, this message translates to:
  /// **'Pourquoi contester cette restitution ?'**
  String get cashFollowReturnDisputeNote;

  /// No description provided for @cashFollowReturnDisputeDone.
  ///
  /// In fr, this message translates to:
  /// **'Restitution contestée.'**
  String get cashFollowReturnDisputeDone;

  /// No description provided for @cashFollowReturnCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la restitution'**
  String get cashFollowReturnCancel;

  /// No description provided for @cashFollowReturnCancelNote.
  ///
  /// In fr, this message translates to:
  /// **'Pourquoi annuler cette restitution ?'**
  String get cashFollowReturnCancelNote;

  /// No description provided for @cashFollowReturnCancelDone.
  ///
  /// In fr, this message translates to:
  /// **'Restitution annulée.'**
  String get cashFollowReturnCancelDone;

  /// No description provided for @cashAdvancesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Avances du mois'**
  String get cashAdvancesTitle;

  /// No description provided for @cashAdvancesHelp.
  ///
  /// In fr, this message translates to:
  /// **'Aide à saisir la retenue sur la fiche de paie : rien n\'est retenu automatiquement. Les avances rejetées sont à part.'**
  String get cashAdvancesHelp;

  /// No description provided for @cashAdvancesSearch.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher une personne'**
  String get cashAdvancesSearch;

  /// No description provided for @cashAdvancesEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune avance ce mois-ci.'**
  String get cashAdvancesEmpty;

  /// No description provided for @cashAdvancesRejected.
  ///
  /// In fr, this message translates to:
  /// **'Rejetées : {amount}'**
  String cashAdvancesRejected(String amount);

  /// No description provided for @cashAdvancesTotalAll.
  ///
  /// In fr, this message translates to:
  /// **'Total du mois'**
  String get cashAdvancesTotalAll;

  /// No description provided for @cashAdvancesPreviousMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois précédent'**
  String get cashAdvancesPreviousMonth;

  /// No description provided for @cashAdvancesNextMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois suivant'**
  String get cashAdvancesNextMonth;

  /// No description provided for @errorPrixProduitManquant.
  ///
  /// In fr, this message translates to:
  /// **'Ce produit n\'a pas de prix pour cette unité : ajoutez-le sur sa fiche.'**
  String get errorPrixProduitManquant;

  /// No description provided for @errorProduitHorsCatalogue.
  ///
  /// In fr, this message translates to:
  /// **'Ce produit n\'est pas au catalogue : rattachez-le d\'abord.'**
  String get errorProduitHorsCatalogue;

  /// No description provided for @errorPrixModifie.
  ///
  /// In fr, this message translates to:
  /// **'Le montant a changé depuis l\'aperçu : vérifiez-le puis recommencez.'**
  String get errorPrixModifie;

  /// No description provided for @errorIdentifiantExistant.
  ///
  /// In fr, this message translates to:
  /// **'Cet identifiant de connexion est déjà utilisé.'**
  String get errorIdentifiantExistant;

  /// No description provided for @errorDernierAdministrateur.
  ///
  /// In fr, this message translates to:
  /// **'Impossible : c\'est le dernier administrateur actif.'**
  String get errorDernierAdministrateur;

  /// No description provided for @errorRoleExistant.
  ///
  /// In fr, this message translates to:
  /// **'Ce nom de rôle est déjà utilisé.'**
  String get errorRoleExistant;

  /// No description provided for @errorRoleVerrouille.
  ///
  /// In fr, this message translates to:
  /// **'Les droits du rôle Admin ne se modifient pas.'**
  String get errorRoleVerrouille;

  /// No description provided for @errorTypeLocalUtilise.
  ///
  /// In fr, this message translates to:
  /// **'Ce type de local est utilisé ou fourni d\'office : désactivez-le plutôt.'**
  String get errorTypeLocalUtilise;

  /// No description provided for @errorTypeOuvrageExistant.
  ///
  /// In fr, this message translates to:
  /// **'Ce type d\'ouvrage existe déjà.'**
  String get errorTypeOuvrageExistant;

  /// No description provided for @errorTypeOuvrageUtilise.
  ///
  /// In fr, this message translates to:
  /// **'Ce type d\'ouvrage est utilisé : désactivez-le plutôt.'**
  String get errorTypeOuvrageUtilise;

  /// No description provided for @errorPrixUniteExistant.
  ///
  /// In fr, this message translates to:
  /// **'Cette unité a déjà un prix par défaut.'**
  String get errorPrixUniteExistant;

  /// No description provided for @errorMetierExistant.
  ///
  /// In fr, this message translates to:
  /// **'Ce métier existe déjà.'**
  String get errorMetierExistant;

  /// No description provided for @errorMetierInactif.
  ///
  /// In fr, this message translates to:
  /// **'Ce métier est désactivé.'**
  String get errorMetierInactif;

  /// No description provided for @errorTiersInactif.
  ///
  /// In fr, this message translates to:
  /// **'Cette personne est désactivée.'**
  String get errorTiersInactif;

  /// No description provided for @errorOuvrierNonAffecte.
  ///
  /// In fr, this message translates to:
  /// **'Cette personne n\'est pas affectée à ce chantier.'**
  String get errorOuvrierNonAffecte;

  /// No description provided for @errorMetierNonAttribue.
  ///
  /// In fr, this message translates to:
  /// **'Cette personne n\'a pas ce métier.'**
  String get errorMetierNonAttribue;

  /// No description provided for @errorZoneArchivee.
  ///
  /// In fr, this message translates to:
  /// **'Cette zone est archivée.'**
  String get errorZoneArchivee;

  /// No description provided for @errorTacheVerrouillee.
  ///
  /// In fr, this message translates to:
  /// **'Cette tâche est réceptionnée ou annulée : elle ne se modifie plus.'**
  String get errorTacheVerrouillee;

  /// No description provided for @errorTacheDejaPayee.
  ///
  /// In fr, this message translates to:
  /// **'Cette tâche est déjà sur une fiche de paie.'**
  String get errorTacheDejaPayee;

  /// No description provided for @errorPaieNonConfiguree.
  ///
  /// In fr, this message translates to:
  /// **'La paie de cette personne n\'est pas réglée.'**
  String get errorPaieNonConfiguree;

  /// No description provided for @errorPourcentageInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Le pourcentage est incohérent avec les parts déjà payées.'**
  String get errorPourcentageInvalide;

  /// No description provided for @errorTarifManquant.
  ///
  /// In fr, this message translates to:
  /// **'Pas de prix unitaire pour ce métier et cette unité.'**
  String get errorTarifManquant;

  /// No description provided for @errorFichePayee.
  ///
  /// In fr, this message translates to:
  /// **'Cette fiche de paie est payée : elle ne se modifie plus.'**
  String get errorFichePayee;

  /// No description provided for @errorMontantInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Les retenues dépassent le montant dû.'**
  String get errorMontantInvalide;

  /// No description provided for @toOrderTitle.
  ///
  /// In fr, this message translates to:
  /// **'À commander'**
  String get toOrderTitle;

  /// No description provided for @toOrderEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune demande à commander.'**
  String get toOrderEmpty;

  /// No description provided for @toOrderSelected.
  ///
  /// In fr, this message translates to:
  /// **'{count} sélectionnée(s)'**
  String toOrderSelected(String count);

  /// No description provided for @toOrderOrder.
  ///
  /// In fr, this message translates to:
  /// **'Commander'**
  String get toOrderOrder;

  /// No description provided for @toOrderSplit.
  ///
  /// In fr, this message translates to:
  /// **'Répartir par fournisseur habituel'**
  String get toOrderSplit;

  /// No description provided for @toOrderClear.
  ///
  /// In fr, this message translates to:
  /// **'Tout décocher'**
  String get toOrderClear;

  /// No description provided for @toOrderLimit.
  ///
  /// In fr, this message translates to:
  /// **'50 demandes au plus par commande.'**
  String get toOrderLimit;

  /// No description provided for @toOrderNeededBy.
  ///
  /// In fr, this message translates to:
  /// **'Besoin le {date}'**
  String toOrderNeededBy(String date);

  /// No description provided for @orderTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commander'**
  String get orderTitle;

  /// No description provided for @orderSplitTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commande par fournisseur habituel'**
  String get orderSplitTitle;

  /// No description provided for @orderIntro.
  ///
  /// In fr, this message translates to:
  /// **'Les demandes choisies sont commandées sous un bon par chantier et par fournisseur.'**
  String get orderIntro;

  /// No description provided for @orderSupplier.
  ///
  /// In fr, this message translates to:
  /// **'Fournisseur'**
  String get orderSupplier;

  /// No description provided for @orderSupplierFallback.
  ///
  /// In fr, this message translates to:
  /// **'Fournisseur à défaut'**
  String get orderSupplierFallback;

  /// No description provided for @orderSupplierRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un fournisseur.'**
  String get orderSupplierRequired;

  /// No description provided for @orderSupplierLast.
  ///
  /// In fr, this message translates to:
  /// **'Dernier fournisseur utilisé pour ces produits.'**
  String get orderSupplierLast;

  /// No description provided for @orderToChoose.
  ///
  /// In fr, this message translates to:
  /// **'Fournisseur à choisir'**
  String get orderToChoose;

  /// No description provided for @orderDate.
  ///
  /// In fr, this message translates to:
  /// **'Date de commande'**
  String get orderDate;

  /// No description provided for @orderExpectedDate.
  ///
  /// In fr, this message translates to:
  /// **'Livraison prévue'**
  String get orderExpectedDate;

  /// No description provided for @orderNoDate.
  ///
  /// In fr, this message translates to:
  /// **'Aucune date'**
  String get orderNoDate;

  /// No description provided for @orderExpectedBeforeOrder.
  ///
  /// In fr, this message translates to:
  /// **'La livraison ne peut pas précéder la commande.'**
  String get orderExpectedBeforeOrder;

  /// No description provided for @orderPurchaseNumber.
  ///
  /// In fr, this message translates to:
  /// **'N° de bon externe (facultatif)'**
  String get orderPurchaseNumber;

  /// No description provided for @orderNote.
  ///
  /// In fr, this message translates to:
  /// **'Remarque (facultative)'**
  String get orderNote;

  /// No description provided for @orderPriceLabel.
  ///
  /// In fr, this message translates to:
  /// **'Prix unitaire ({unit})'**
  String orderPriceLabel(String unit);

  /// No description provided for @orderPriceInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Entrez un prix valide, en DZD.'**
  String get orderPriceInvalid;

  /// No description provided for @orderLineAmount.
  ///
  /// In fr, this message translates to:
  /// **'Montant : {amount}'**
  String orderLineAmount(String amount);

  /// No description provided for @orderTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total : {amount}'**
  String orderTotal(String amount);

  /// No description provided for @orderMissingPrices.
  ///
  /// In fr, this message translates to:
  /// **'{count} ligne(s) sans prix'**
  String orderMissingPrices(String count);

  /// No description provided for @orderLate.
  ///
  /// In fr, this message translates to:
  /// **'Livraison prévue après la date de besoin : {numbers}'**
  String orderLate(String numbers);

  /// No description provided for @orderConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Commander {count} demande(s)'**
  String orderConfirm(String count);

  /// No description provided for @orderSplitConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Créer {count} bon(s)'**
  String orderSplitConfirm(String count);

  /// No description provided for @orderPreviewError.
  ///
  /// In fr, this message translates to:
  /// **'Les montants n\'ont pas pu être calculés.'**
  String get orderPreviewError;

  /// No description provided for @orderRemoveRefused.
  ///
  /// In fr, this message translates to:
  /// **'Retirer les demandes refusées'**
  String get orderRemoveRefused;

  /// No description provided for @orderDoneTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bons créés'**
  String get orderDoneTitle;

  /// No description provided for @orderCreated.
  ///
  /// In fr, this message translates to:
  /// **'Bon {number} créé ({requests}).'**
  String orderCreated(String number, String requests);

  /// No description provided for @orderOpenPurchaseOrder.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir le bon'**
  String get orderOpenPurchaseOrder;

  /// No description provided for @orderNeedsNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Connexion nécessaire pour commander.'**
  String get orderNeedsNetwork;

  /// No description provided for @purchaseOrderTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bon de commande {number}'**
  String purchaseOrderTitle(String number);

  /// No description provided for @purchaseOrderSite.
  ///
  /// In fr, this message translates to:
  /// **'Chantier'**
  String get purchaseOrderSite;

  /// No description provided for @purchaseOrderLines.
  ///
  /// In fr, this message translates to:
  /// **'Demandes commandées'**
  String get purchaseOrderLines;

  /// No description provided for @purchaseOrderTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total : {amount}'**
  String purchaseOrderTotal(String amount);

  /// No description provided for @purchaseOrderCopy.
  ///
  /// In fr, this message translates to:
  /// **'Copier le texte'**
  String get purchaseOrderCopy;

  /// No description provided for @purchaseOrderCopied.
  ///
  /// In fr, this message translates to:
  /// **'Texte copié.'**
  String get purchaseOrderCopied;

  /// No description provided for @purchaseOrderWhatsapp.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer par WhatsApp'**
  String get purchaseOrderWhatsapp;

  /// No description provided for @purchaseOrderShareHeader.
  ///
  /// In fr, this message translates to:
  /// **'Bon de commande {number} du {date}'**
  String purchaseOrderShareHeader(String number, String date);

  /// No description provided for @purchaseOrderShareSite.
  ///
  /// In fr, this message translates to:
  /// **'Chantier : {site}'**
  String purchaseOrderShareSite(String site);

  /// No description provided for @purchaseOrderShareLine.
  ///
  /// In fr, this message translates to:
  /// **'- {product} : {quantity}'**
  String purchaseOrderShareLine(String product, String quantity);

  /// No description provided for @purchaseOrderShareExpected.
  ///
  /// In fr, this message translates to:
  /// **'livraison prévue le {date}'**
  String purchaseOrderShareExpected(String date);

  /// No description provided for @orderEditAction.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la commande'**
  String get orderEditAction;

  /// No description provided for @orderEditTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commande {number}'**
  String orderEditTitle(String number);

  /// No description provided for @orderEditSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer la commande'**
  String get orderEditSave;

  /// No description provided for @orderEditDone.
  ///
  /// In fr, this message translates to:
  /// **'Commande modifiée'**
  String get orderEditDone;

  /// No description provided for @orderEditNothing.
  ///
  /// In fr, this message translates to:
  /// **'Rien n\'a changé.'**
  String get orderEditNothing;

  /// No description provided for @orderEditOnline.
  ///
  /// In fr, this message translates to:
  /// **'Connexion nécessaire pour modifier ou annuler la commande.'**
  String get orderEditOnline;

  /// No description provided for @orderEditPriceHint.
  ///
  /// In fr, this message translates to:
  /// **'Le nouveau prix recalcule le montant de la commande et de ses livraisons.'**
  String get orderEditPriceHint;

  /// No description provided for @orderCancelAction.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la commande'**
  String get orderCancelAction;

  /// No description provided for @orderCancelTitle.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la commande'**
  String get orderCancelTitle;

  /// No description provided for @orderCancelConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la commande'**
  String get orderCancelConfirm;

  /// No description provided for @orderCancelDone.
  ///
  /// In fr, this message translates to:
  /// **'Commande annulée : la demande redevient validée.'**
  String get orderCancelDone;

  /// No description provided for @siteFormCreateTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau chantier'**
  String get siteFormCreateTitle;

  /// No description provided for @siteFormEditTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le chantier'**
  String get siteFormEditTitle;

  /// No description provided for @siteFormCode.
  ///
  /// In fr, this message translates to:
  /// **'Code du chantier'**
  String get siteFormCode;

  /// No description provided for @siteFormCodeHelp.
  ///
  /// In fr, this message translates to:
  /// **'Unique, non modifiable ensuite (ex. ECO-001).'**
  String get siteFormCodeHelp;

  /// No description provided for @siteFormCodeSuggest.
  ///
  /// In fr, this message translates to:
  /// **'Proposer un code'**
  String get siteFormCodeSuggest;

  /// No description provided for @siteFormCodeInvalid.
  ///
  /// In fr, this message translates to:
  /// **'3 à 30 caractères : majuscules, chiffres et tirets.'**
  String get siteFormCodeInvalid;

  /// No description provided for @siteFormName.
  ///
  /// In fr, this message translates to:
  /// **'Nom du chantier'**
  String get siteFormName;

  /// No description provided for @siteFormNameAr.
  ///
  /// In fr, this message translates to:
  /// **'Nom en arabe (facultatif)'**
  String get siteFormNameAr;

  /// No description provided for @siteFormRequired.
  ///
  /// In fr, this message translates to:
  /// **'Champ obligatoire.'**
  String get siteFormRequired;

  /// No description provided for @siteFormNumberInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Nombre invalide.'**
  String get siteFormNumberInvalid;

  /// No description provided for @siteFormDelayInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Nombre entier de jours, 1 au minimum.'**
  String get siteFormDelayInvalid;

  /// No description provided for @siteFormDelayLabel.
  ///
  /// In fr, this message translates to:
  /// **'Délai (jours)'**
  String get siteFormDelayLabel;

  /// No description provided for @siteFormOdsDate.
  ///
  /// In fr, this message translates to:
  /// **'Date de l\'ODS de démarrage'**
  String get siteFormOdsDate;

  /// No description provided for @siteFormNoDate.
  ///
  /// In fr, this message translates to:
  /// **'Aucune date'**
  String get siteFormNoDate;

  /// No description provided for @siteFormLatitude.
  ///
  /// In fr, this message translates to:
  /// **'Latitude'**
  String get siteFormLatitude;

  /// No description provided for @siteFormLongitude.
  ///
  /// In fr, this message translates to:
  /// **'Longitude'**
  String get siteFormLongitude;

  /// No description provided for @siteFormCoordinatesTogether.
  ///
  /// In fr, this message translates to:
  /// **'La latitude et la longitude vont ensemble.'**
  String get siteFormCoordinatesTogether;

  /// No description provided for @siteFormChoose.
  ///
  /// In fr, this message translates to:
  /// **'Choisir'**
  String get siteFormChoose;

  /// No description provided for @siteFormSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer le chantier'**
  String get siteFormSave;

  /// No description provided for @siteFormCreate.
  ///
  /// In fr, this message translates to:
  /// **'Créer le chantier'**
  String get siteFormCreate;

  /// No description provided for @siteFormCreated.
  ///
  /// In fr, this message translates to:
  /// **'Chantier créé'**
  String get siteFormCreated;

  /// No description provided for @siteFormUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Chantier modifié'**
  String get siteFormUpdated;

  /// No description provided for @siteFormOnline.
  ///
  /// In fr, this message translates to:
  /// **'Connexion nécessaire pour gérer les chantiers.'**
  String get siteFormOnline;

  /// No description provided for @siteFormNothing.
  ///
  /// In fr, this message translates to:
  /// **'Rien n\'a changé.'**
  String get siteFormNothing;

  /// No description provided for @siteFormReloaded.
  ///
  /// In fr, this message translates to:
  /// **'Ce chantier a été modifié entre-temps : les valeurs ont été rechargées, vérifiez puis enregistrez.'**
  String get siteFormReloaded;

  /// No description provided for @siteActionEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le chantier'**
  String get siteActionEdit;

  /// No description provided for @siteActionMembers.
  ///
  /// In fr, this message translates to:
  /// **'Gérer les personnes affectées'**
  String get siteActionMembers;

  /// No description provided for @siteActionArchive.
  ///
  /// In fr, this message translates to:
  /// **'Archiver le chantier'**
  String get siteActionArchive;

  /// No description provided for @siteActionRestore.
  ///
  /// In fr, this message translates to:
  /// **'Restaurer le chantier'**
  String get siteActionRestore;

  /// No description provided for @siteArchiveMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le chantier {name} passe en lecture seule. Vous pourrez le restaurer.'**
  String siteArchiveMessage(String name);

  /// No description provided for @siteArchiveDone.
  ///
  /// In fr, this message translates to:
  /// **'Chantier archivé'**
  String get siteArchiveDone;

  /// No description provided for @siteRestoreDone.
  ///
  /// In fr, this message translates to:
  /// **'Chantier restauré'**
  String get siteRestoreDone;

  /// No description provided for @siteMembersManageTitle.
  ///
  /// In fr, this message translates to:
  /// **'Personnes affectées'**
  String get siteMembersManageTitle;

  /// No description provided for @siteMembersAdd.
  ///
  /// In fr, this message translates to:
  /// **'Affecter une personne'**
  String get siteMembersAdd;

  /// No description provided for @siteMembersSearch.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un compte'**
  String get siteMembersSearch;

  /// No description provided for @siteMembersNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucune personne affectée.'**
  String get siteMembersNone;

  /// No description provided for @siteMembersNoneToAdd.
  ///
  /// In fr, this message translates to:
  /// **'Aucun autre compte actif à affecter.'**
  String get siteMembersNoneToAdd;

  /// No description provided for @siteMembersRemoveTitle.
  ///
  /// In fr, this message translates to:
  /// **'Retirer cette personne ?'**
  String get siteMembersRemoveTitle;

  /// No description provided for @siteMembersRemoveMessage.
  ///
  /// In fr, this message translates to:
  /// **'{name} ne verra plus ce chantier.'**
  String siteMembersRemoveMessage(String name);

  /// No description provided for @siteMembersRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get siteMembersRemove;

  /// No description provided for @siteMembersAssigned.
  ///
  /// In fr, this message translates to:
  /// **'Personne affectée'**
  String get siteMembersAssigned;

  /// No description provided for @siteMembersRemoved.
  ///
  /// In fr, this message translates to:
  /// **'Personne retirée'**
  String get siteMembersRemoved;

  /// No description provided for @siteTypesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Types d\'ouvrage'**
  String get siteTypesTitle;

  /// No description provided for @siteTypesNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau type'**
  String get siteTypesNew;

  /// No description provided for @siteTypesEditTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le type'**
  String get siteTypesEditTitle;

  /// No description provided for @siteTypesNameFr.
  ///
  /// In fr, this message translates to:
  /// **'Nom en français'**
  String get siteTypesNameFr;

  /// No description provided for @siteTypesNameAr.
  ///
  /// In fr, this message translates to:
  /// **'Nom en arabe (facultatif)'**
  String get siteTypesNameAr;

  /// No description provided for @siteTypesNameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Le nom est obligatoire.'**
  String get siteTypesNameRequired;

  /// No description provided for @siteTypesInactive.
  ///
  /// In fr, this message translates to:
  /// **'Désactivé'**
  String get siteTypesInactive;

  /// No description provided for @siteTypesSystem.
  ///
  /// In fr, this message translates to:
  /// **'Type de départ'**
  String get siteTypesSystem;

  /// No description provided for @siteTypesActivate.
  ///
  /// In fr, this message translates to:
  /// **'Réactiver'**
  String get siteTypesActivate;

  /// No description provided for @siteTypesDeactivate.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver'**
  String get siteTypesDeactivate;

  /// No description provided for @siteTypesDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get siteTypesDelete;

  /// No description provided for @siteTypesDeleteMessage.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le type {name} ? Aucun chantier ne doit l\'utiliser.'**
  String siteTypesDeleteMessage(String name);

  /// No description provided for @siteTypesSaved.
  ///
  /// In fr, this message translates to:
  /// **'Type enregistré'**
  String get siteTypesSaved;

  /// No description provided for @siteTypesDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Type supprimé'**
  String get siteTypesDeleted;

  /// No description provided for @siteTypesEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun type d\'ouvrage.'**
  String get siteTypesEmpty;

  /// No description provided for @catalogOnline.
  ///
  /// In fr, this message translates to:
  /// **'Connexion nécessaire pour gérer le catalogue.'**
  String get catalogOnline;

  /// No description provided for @catalogProducts.
  ///
  /// In fr, this message translates to:
  /// **'Produits'**
  String get catalogProducts;

  /// No description provided for @catalogSuppliers.
  ///
  /// In fr, this message translates to:
  /// **'Fournisseurs'**
  String get catalogSuppliers;

  /// No description provided for @catalogLoadMore.
  ///
  /// In fr, this message translates to:
  /// **'Voir plus'**
  String get catalogLoadMore;

  /// No description provided for @productsSearch.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un produit'**
  String get productsSearch;

  /// No description provided for @productsAllCategories.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les catégories'**
  String get productsAllCategories;

  /// No description provided for @productsStateAll.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get productsStateAll;

  /// No description provided for @productsStateActive.
  ///
  /// In fr, this message translates to:
  /// **'Actifs'**
  String get productsStateActive;

  /// No description provided for @productsStateInactive.
  ///
  /// In fr, this message translates to:
  /// **'Désactivés'**
  String get productsStateInactive;

  /// No description provided for @productsMissingPrice.
  ///
  /// In fr, this message translates to:
  /// **'Sans prix'**
  String get productsMissingPrice;

  /// No description provided for @productsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun produit.'**
  String get productsEmpty;

  /// No description provided for @productsNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau produit'**
  String get productsNew;

  /// No description provided for @productsEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le produit'**
  String get productsEdit;

  /// No description provided for @productsActivate.
  ///
  /// In fr, this message translates to:
  /// **'Réactiver'**
  String get productsActivate;

  /// No description provided for @productsDeactivate.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver'**
  String get productsDeactivate;

  /// No description provided for @productsActivated.
  ///
  /// In fr, this message translates to:
  /// **'Produit réactivé'**
  String get productsActivated;

  /// No description provided for @productsDeactivated.
  ///
  /// In fr, this message translates to:
  /// **'Produit désactivé'**
  String get productsDeactivated;

  /// No description provided for @productsInactiveBadge.
  ///
  /// In fr, this message translates to:
  /// **'Désactivé'**
  String get productsInactiveBadge;

  /// No description provided for @productPrice.
  ///
  /// In fr, this message translates to:
  /// **'{price} DZD / {unit}'**
  String productPrice(String price, String unit);

  /// No description provided for @productNoPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix à saisir'**
  String get productNoPrice;

  /// No description provided for @productFormCreateTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau produit'**
  String get productFormCreateTitle;

  /// No description provided for @productFormNameFr.
  ///
  /// In fr, this message translates to:
  /// **'Nom en français'**
  String get productFormNameFr;

  /// No description provided for @productFormNameAr.
  ///
  /// In fr, this message translates to:
  /// **'Nom en arabe (facultatif)'**
  String get productFormNameAr;

  /// No description provided for @productFormNameArHelp.
  ///
  /// In fr, this message translates to:
  /// **'Sans nom arabe, le nom français est affiché.'**
  String get productFormNameArHelp;

  /// No description provided for @productFormCategory.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get productFormCategory;

  /// No description provided for @productFormUnits.
  ///
  /// In fr, this message translates to:
  /// **'Unités autorisées'**
  String get productFormUnits;

  /// No description provided for @productFormDefaultUnit.
  ///
  /// In fr, this message translates to:
  /// **'Unité par défaut'**
  String get productFormDefaultUnit;

  /// No description provided for @productFormBagMass.
  ///
  /// In fr, this message translates to:
  /// **'Masse d\'un sac (kg)'**
  String get productFormBagMass;

  /// No description provided for @productFormBagMassHelp.
  ///
  /// In fr, this message translates to:
  /// **'50 pour le ciment CPJ 42,5. Obligatoire avec l\'unité « sac ».'**
  String get productFormBagMassHelp;

  /// No description provided for @productFormPrices.
  ///
  /// In fr, this message translates to:
  /// **'Prix (DZD)'**
  String get productFormPrices;

  /// No description provided for @productFormPricesHelp.
  ///
  /// In fr, this message translates to:
  /// **'Une commande copie ce prix ; le changer ici ne modifie aucune commande existante.'**
  String get productFormPricesHelp;

  /// No description provided for @productFormPriceFor.
  ///
  /// In fr, this message translates to:
  /// **'Prix par {unit}'**
  String productFormPriceFor(String unit);

  /// No description provided for @productFormPriceConverted.
  ///
  /// In fr, this message translates to:
  /// **'Converti automatiquement pour : {units}.'**
  String productFormPriceConverted(String units);

  /// No description provided for @productFormNameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Le nom du produit est obligatoire.'**
  String get productFormNameRequired;

  /// No description provided for @productFormUnitsRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez au moins une unité.'**
  String get productFormUnitsRequired;

  /// No description provided for @productFormDefaultRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez l\'unité par défaut.'**
  String get productFormDefaultRequired;

  /// No description provided for @productFormPriceRequired.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez le prix.'**
  String get productFormPriceRequired;

  /// No description provided for @productFormPriceInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Prix invalide (2 décimales au plus, supérieur à 0).'**
  String get productFormPriceInvalid;

  /// No description provided for @productFormBagMassInvalid.
  ///
  /// In fr, this message translates to:
  /// **'La masse d\'un sac doit être supérieure à 0 (trois décimales au plus).'**
  String get productFormBagMassInvalid;

  /// No description provided for @productFormSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer le produit'**
  String get productFormSave;

  /// No description provided for @productFormCreate.
  ///
  /// In fr, this message translates to:
  /// **'Créer le produit'**
  String get productFormCreate;

  /// No description provided for @productFormCreated.
  ///
  /// In fr, this message translates to:
  /// **'Produit créé'**
  String get productFormCreated;

  /// No description provided for @productFormUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Produit modifié'**
  String get productFormUpdated;

  /// No description provided for @productFormReloaded.
  ///
  /// In fr, this message translates to:
  /// **'Ce produit a été modifié entre-temps : les valeurs ont été rechargées, vérifiez puis enregistrez.'**
  String get productFormReloaded;

  /// No description provided for @productFormBagMassChangeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Changer la masse du sac ?'**
  String get productFormBagMassChangeTitle;

  /// No description provided for @productFormBagMassChangeMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les quantités déjà saisies ne changent pas. Les conversions sac, kg et t des demandes ouvertes sont recalculées avec la nouvelle masse ({mass} kg), l\'historique garde l\'ancienne valeur.'**
  String productFormBagMassChangeMessage(String mass);

  /// No description provided for @productFormBagMassChangeConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Changer la masse'**
  String get productFormBagMassChangeConfirm;

  /// No description provided for @suppliersSearch.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un fournisseur'**
  String get suppliersSearch;

  /// No description provided for @suppliersEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun fournisseur.'**
  String get suppliersEmpty;

  /// No description provided for @suppliersNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau fournisseur'**
  String get suppliersNew;

  /// No description provided for @suppliersEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le fournisseur'**
  String get suppliersEdit;

  /// No description provided for @suppliersActivated.
  ///
  /// In fr, this message translates to:
  /// **'Fournisseur réactivé'**
  String get suppliersActivated;

  /// No description provided for @suppliersDeactivated.
  ///
  /// In fr, this message translates to:
  /// **'Fournisseur désactivé'**
  String get suppliersDeactivated;

  /// No description provided for @supplierProductsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun produit} =1{1 produit} other{{count} produits}}'**
  String supplierProductsCount(int count);

  /// No description provided for @supplierFormName.
  ///
  /// In fr, this message translates to:
  /// **'Nom du fournisseur'**
  String get supplierFormName;

  /// No description provided for @supplierFormPhone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone (facultatif)'**
  String get supplierFormPhone;

  /// No description provided for @supplierFormPhoneHelp.
  ///
  /// In fr, this message translates to:
  /// **'Format algérien : 05, 06 ou 07 suivi de 8 chiffres.'**
  String get supplierFormPhoneHelp;

  /// No description provided for @supplierFormProducts.
  ///
  /// In fr, this message translates to:
  /// **'Produits fournis (facultatif)'**
  String get supplierFormProducts;

  /// No description provided for @supplierFormChooseProducts.
  ///
  /// In fr, this message translates to:
  /// **'Choisir les produits'**
  String get supplierFormChooseProducts;

  /// No description provided for @supplierFormSearchProducts.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher dans les produits'**
  String get supplierFormSearchProducts;

  /// No description provided for @supplierFormNameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Le nom du fournisseur est obligatoire.'**
  String get supplierFormNameRequired;

  /// No description provided for @supplierFormPhoneInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Numéro invalide : 05, 06 ou 07 suivi de 8 chiffres.'**
  String get supplierFormPhoneInvalid;

  /// No description provided for @supplierFormCreated.
  ///
  /// In fr, this message translates to:
  /// **'Fournisseur créé'**
  String get supplierFormCreated;

  /// No description provided for @supplierFormUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Fournisseur modifié'**
  String get supplierFormUpdated;

  /// No description provided for @supplierFormReloaded.
  ///
  /// In fr, this message translates to:
  /// **'Ce fournisseur a été modifié entre-temps : les valeurs ont été rechargées, vérifiez puis enregistrez.'**
  String get supplierFormReloaded;

  /// No description provided for @supplierFormSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer le fournisseur'**
  String get supplierFormSave;

  /// No description provided for @supplierFormCreate.
  ///
  /// In fr, this message translates to:
  /// **'Créer le fournisseur'**
  String get supplierFormCreate;

  /// No description provided for @supplierFormDone.
  ///
  /// In fr, this message translates to:
  /// **'Terminé'**
  String get supplierFormDone;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

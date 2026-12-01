namespace Chantier.Core.Exceptions;

/// <summary>
/// Codes d'erreur metier stables du contrat d'API (docs/api/codes-erreur.md).
/// Un code existant ne change jamais de sens ni de nom.
/// </summary>
public static class ErrorCodes
{
    public const string Validation = "VALIDATION";
    public const string DateInvalide = "DATE_INVALIDE";
    public const string QuantiteInvalide = "QUANTITE_INVALIDE";
    public const string CurseurInvalide = "CURSEUR_INVALIDE";
    public const string NonAuthentifie = "NON_AUTHENTIFIE";
    public const string IdentifiantsInvalides = "IDENTIFIANTS_INVALIDES";
    public const string RefreshInvalide = "REFRESH_INVALIDE";
    public const string AccesRetire = "ACCES_RETIRE";
    public const string Interdit = "INTERDIT";
    public const string Introuvable = "INTROUVABLE";
    public const string ConflitVersion = "CONFLIT_VERSION";
    public const string LotTropGrand = "LOT_TROP_GRAND";
    public const string CodeChantierExistant = "CODE_CHANTIER_EXISTANT";
    public const string ZoneExistante = "ZONE_EXISTANTE";
    public const string ChantierArchive = "CHANTIER_ARCHIVE";
    public const string CompteDesactive = "COMPTE_DESACTIVE";
    public const string MotDePasseFaible = "MOT_DE_PASSE_FAIBLE";
    public const string MotDePasseAChanger = "MOT_DE_PASSE_A_CHANGER";
    public const string EntiteNonSynchronisable = "ENTITE_NON_SYNCHRONISABLE";
    public const string TropDEssais = "TROP_D_ESSAIS";
    public const string TropDeRequetes = "TROP_DE_REQUETES";
    public const string ErreurInterne = "ERREUR_INTERNE";
    public const string ErreurTemporaire = "ERREUR_TEMPORAIRE";
    public const string UniteObligatoire = "UNITE_OBLIGATOIRE";
    public const string UnitesIncompatibles = "UNITES_INCOMPATIBLES";
    public const string ExpressionInvalide = "EXPRESSION_INVALIDE";
    public const string TransitionInterdite = "TRANSITION_INTERDITE";
    public const string DemandeVerrouillee = "DEMANDE_VERROUILLEE";
    public const string DemandeNonOuverte = "DEMANDE_NON_OUVERTE";
    public const string CommandeExistante = "COMMANDE_EXISTANTE";
    public const string BonDeCommandePartage = "BON_DE_COMMANDE_PARTAGE";
    public const string PrixProduitManquant = "PRIX_PRODUIT_MANQUANT";
    public const string ProduitHorsCatalogue = "PRODUIT_HORS_CATALOGUE";
    public const string PrixModifie = "PRIX_MODIFIE";
    public const string ProduitDifferent = "PRODUIT_DIFFERENT";
    public const string QuantiteEntiereRequise = "QUANTITE_ENTIERE_REQUISE";
    public const string UniteNonAutorisee = "UNITE_NON_AUTORISEE";
    public const string MasseSacObligatoire = "MASSE_SAC_OBLIGATOIRE";
    public const string ProduitExistant = "PRODUIT_EXISTANT";
    public const string FournisseurExistant = "FOURNISSEUR_EXISTANT";
    public const string ProduitInactif = "PRODUIT_INACTIF";
    public const string FournisseurInactif = "FOURNISSEUR_INACTIF";
    public const string ZoneHorsChantier = "ZONE_HORS_CHANTIER";
    public const string LivraisonDejaRattachee = "LIVRAISON_DEJA_RATTACHEE";
    public const string PhotosTropNombreuses = "PHOTOS_TROP_NOMBREUSES";
    public const string PhotoDejaEnvoyee = "PHOTO_DEJA_ENVOYEE";
    public const string FichierTropGros = "FICHIER_TROP_GROS";
    public const string TypeFichierRefuse = "TYPE_FICHIER_REFUSE";
    public const string IdentifiantExistant = "IDENTIFIANT_EXISTANT";
    public const string DernierAdministrateur = "DERNIER_ADMINISTRATEUR";
    public const string RoleExistant = "ROLE_EXISTANT";
    public const string RoleVerrouille = "ROLE_VERROUILLE";
    public const string MetierExistant = "METIER_EXISTANT";
    public const string SousStatutExistant = "SOUS_STATUT_EXISTANT";
    public const string SousStatutUtilise = "SOUS_STATUT_UTILISE";
    public const string SousStatutIncompatible = "SOUS_STATUT_INCOMPATIBLE";
    public const string SousStatutInactif = "SOUS_STATUT_INACTIF";
    public const string ModeleExistant = "MODELE_EXISTANT";
    public const string TypeLocalExistant = "TYPE_LOCAL_EXISTANT";
    public const string TypeLocalUtilise = "TYPE_LOCAL_UTILISE";
    public const string TypeOuvrageExistant = "TYPE_OUVRAGE_EXISTANT";
    public const string TypeOuvrageUtilise = "TYPE_OUVRAGE_UTILISE";
    public const string PrixUniteExistant = "PRIX_UNITE_EXISTANT";
    public const string MetierInactif = "METIER_INACTIF";
    public const string TiersInactif = "TIERS_INACTIF";
    public const string OuvrierNonAffecte = "OUVRIER_NON_AFFECTE";
    public const string MetierNonAttribue = "METIER_NON_ATTRIBUE";
    public const string ZoneArchivee = "ZONE_ARCHIVEE";
    public const string TacheVerrouillee = "TACHE_VERROUILLEE";
    public const string TacheDejaPayee = "TACHE_DEJA_PAYEE";
    public const string PaieNonConfiguree = "PAIE_NON_CONFIGUREE";
    public const string TarifManquant = "TARIF_MANQUANT";
    public const string PourcentageInvalide = "POURCENTAGE_INVALIDE";
    public const string FichePayee = "FICHE_PAYEE";
    public const string MontantInvalide = "MONTANT_INVALIDE";
}

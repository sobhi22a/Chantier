using Chantier.Core.Exceptions;

namespace Chantier.WebApi.Errors;

/// <summary>
/// Catalogue des codes d'erreur : statut, titre et message francais par defaut (docs/api/codes-erreur.md).
/// Les clients traduisent par <c>code</c> ; le message francais ne sert que de repli.
/// Aucun message ne contient de nom, d'identifiant de connexion ni de telephone (CA-017.2).
/// </summary>
public static class ErrorCatalog
{
    public sealed record Entry(int Status, string Title, string Detail);

    private static readonly Dictionary<string, Entry> Entries = new(StringComparer.Ordinal)
    {
        [ErrorCodes.Validation] = new(400, "Données invalides", "Une ou plusieurs valeurs sont invalides."),
        [ErrorCodes.DateInvalide] = new(400, "Date invalide", "La date est incomplète ou impossible."),
        [ErrorCodes.QuantiteInvalide] = new(422, "Quantité invalide", "La quantité doit être supérieure à zéro."),
        [ErrorCodes.CurseurInvalide] = new(400, "Curseur invalide", "Le curseur de synchronisation est illisible."),
        [ErrorCodes.NonAuthentifie] = new(401, "Non authentifié", "Connexion requise."),
        [ErrorCodes.IdentifiantsInvalides] = new(401, "Identifiants invalides", "Identifiant ou mot de passe incorrect, ou compte inactif. Contactez votre administrateur."),
        [ErrorCodes.RefreshInvalide] = new(401, "Session expirée", "Session expirée. Reconnectez-vous."),
        [ErrorCodes.AccesRetire] = new(401, "Accès retiré", "Accès retiré, contactez votre administrateur."),
        [ErrorCodes.Interdit] = new(403, "Action non autorisée", "Action non autorisée pour votre rôle."),
        [ErrorCodes.Introuvable] = new(404, "Introuvable", NotFoundException.DefaultMessage),
        [ErrorCodes.ConflitVersion] = new(409, "Conflit de version", "La ressource a été modifiée entre-temps."),
        [ErrorCodes.LotTropGrand] = new(413, "Lot trop volumineux", "Le lot envoyé est trop volumineux."),
        [ErrorCodes.CodeChantierExistant] = new(422, "Code de chantier déjà utilisé", "Ce code de chantier existe déjà."),
        [ErrorCodes.ZoneExistante] = new(422, "Zone déjà existante", "Une zone identique existe déjà sur ce chantier."),
        [ErrorCodes.ChantierArchive] = new(422, "Chantier archivé", "Ce chantier est archivé : il est en lecture seule."),
        [ErrorCodes.CompteDesactive] = new(422, "Compte désactivé", "Ce compte est désactivé."),
        [ErrorCodes.MotDePasseFaible] = new(422, "Mot de passe faible", "Le mot de passe ne respecte pas la politique de sécurité."),
        [ErrorCodes.MotDePasseAChanger] = new(403, "Changement de mot de passe requis", "Vous devez choisir un nouveau mot de passe avant de continuer."),
        [ErrorCodes.EntiteNonSynchronisable] = new(422, "Entité non synchronisable", "Cette entité ne peut pas être synchronisée."),
        [ErrorCodes.TropDEssais] = new(429, "Trop d'essais", "Trop d'essais, réessayez plus tard."),
        [ErrorCodes.TropDeRequetes] = new(429, "Trop de requêtes", "Trop de requêtes, réessayez dans un instant."),
        [ErrorCodes.ErreurInterne] = new(500, "Erreur interne", "Une erreur inattendue est survenue. Si elle persiste, communiquez l'identifiant de trace au support."),
        [ErrorCodes.ErreurTemporaire] = new(503, "Service momentanément indisponible", "Le serveur n'a pas pu traiter la demande à cet instant (accès concurrents). Rien n'a été enregistré : réessayez dans un instant."),
        [ErrorCodes.UniteObligatoire] = new(422, "Unité obligatoire", "Une quantité doit toujours avoir une unité."),
        [ErrorCodes.UnitesIncompatibles] = new(422, "Unités incompatibles", "Des unités différentes ne peuvent pas être additionnées."),
        [ErrorCodes.ExpressionInvalide] = new(422, "Expression invalide", "L'expression de métré est invalide."),
        [ErrorCodes.TransitionInterdite] = new(422, "Transition interdite", "Ce changement de statut n'est pas autorisé."),
        [ErrorCodes.DemandeVerrouillee] = new(422, "Demande verrouillée", "Demande validée : la quantité et le produit ne se modifient plus. Annulez-la et créez-en une nouvelle."),
        [ErrorCodes.DemandeNonOuverte] = new(422, "Demande fermée", "Cette demande n'accepte plus de livraison."),
        [ErrorCodes.CommandeExistante] = new(422, "Commande existante", "Cette demande est déjà commandée."),
        [ErrorCodes.ProduitDifferent] = new(422, "Produit différent", "Le produit de la livraison n'est pas celui de la demande."),
        [ErrorCodes.QuantiteEntiereRequise] = new(422, "Nombre entier requis", "Nombre entier requis pour cette unité."),
        [ErrorCodes.UniteNonAutorisee] = new(422, "Unité non autorisée", "Cette unité n'est pas autorisée pour ce produit."),
        [ErrorCodes.MasseSacObligatoire] = new(422, "Masse du sac obligatoire", "La masse d'un sac est obligatoire quand l'unité « sac » est autorisée."),
        [ErrorCodes.ProduitExistant] = new(422, "Produit déjà existant", "Un produit de même nom existe déjà."),
        [ErrorCodes.FournisseurExistant] = new(422, "Fournisseur déjà existant", "Un fournisseur de même nom existe déjà."),
        [ErrorCodes.ProduitInactif] = new(422, "Produit désactivé", "Ce produit est désactivé : il ne peut plus être demandé ni livré."),
        [ErrorCodes.FournisseurInactif] = new(422, "Fournisseur désactivé", "Ce fournisseur est désactivé : il ne peut plus recevoir de commande."),
        [ErrorCodes.BonDeCommandePartage] = new(422, "Bon de commande partagé", "Ce bon de commande regroupe d'autres demandes : son fournisseur ne change pas."),
        [ErrorCodes.PrixProduitManquant] = new(422, "Prix manquant", "Le produit n'a pas de prix : saisissez-le sur sa fiche."),
        [ErrorCodes.ProduitHorsCatalogue] = new(422, "Produit hors catalogue", "Ajoutez ce produit au catalogue avec son prix avant de le commander."),
        [ErrorCodes.PrixModifie] = new(422, "Prix modifié", "Le prix a changé : vérifiez le nouveau montant avant de commander."),
        [ErrorCodes.ZoneHorsChantier] = new(422, "Zone hors chantier", "Cette zone n'appartient pas à ce chantier."),
        [ErrorCodes.LivraisonDejaRattachee] = new(422, "Livraison déjà rattachée", "Cette livraison est déjà rattachée à une demande."),
        [ErrorCodes.PhotosTropNombreuses] = new(422, "Trop de photos", "Le nombre maximal de photos est atteint."),
        [ErrorCodes.PhotoDejaEnvoyee] = new(409, "Photo déjà envoyée", "Cette photo a déjà été envoyée avec un autre contenu."),
        [ErrorCodes.FichierTropGros] = new(413, "Fichier trop volumineux", "Le fichier est trop volumineux."),
        [ErrorCodes.TypeFichierRefuse] = new(415, "Type de fichier refusé", "Seules les images JPEG sont acceptées."),
        [ErrorCodes.IdentifiantExistant] = new(422, "Identifiant déjà utilisé", "Identifiant déjà utilisé."),
        [ErrorCodes.DernierAdministrateur] = new(422, "Dernier administrateur", "Il doit rester au moins un administrateur actif."),
        [ErrorCodes.RoleExistant] = new(422, "Rôle déjà existant", "Un rôle de même nom existe déjà."),
        [ErrorCodes.RoleVerrouille] = new(422, "Rôle verrouillé", "Les droits de l'administrateur ne se modifient pas."),
        [ErrorCodes.SousStatutExistant] = new(422, "Sous-statut déjà existant", "Un sous-statut de même nom existe déjà pour ce statut."),
        [ErrorCodes.SousStatutUtilise] = new(422, "Sous-statut conservé", "Des demandes portent ce sous-statut : désactivez-le."),
        [ErrorCodes.SousStatutIncompatible] = new(422, "Sous-statut d'un autre statut", "Ce sous-statut ne correspond pas au statut de la demande."),
        [ErrorCodes.SousStatutInactif] = new(422, "Sous-statut désactivé", "Ce sous-statut est désactivé."),
        [ErrorCodes.ModeleExistant] = new(422, "Modèle déjà existant", "Un modèle de même nom existe déjà."),
        [ErrorCodes.TypeLocalExistant] = new(422, "Type de local déjà existant", "Un type de local de même nom existe déjà."),
        [ErrorCodes.TypeLocalUtilise] = new(422, "Type de local conservé", "Ce type de local ne peut pas être retiré : il est utilisé ou fait partie des types de départ."),
        [ErrorCodes.ZoneUtilisee] = new(422, "Zone utilisée", "Cette zone est utilisée par une tâche ou une demande : archivez-la au lieu de la supprimer."),
        [ErrorCodes.UniteExistante] = new(422, "Unité déjà existante", "Une unité de même nom existe déjà."),
        [ErrorCodes.TypeOuvrageExistant] = new(422, "Type d'ouvrage déjà existant", "Un type d'ouvrage de même nom existe déjà."),
        [ErrorCodes.TypeOuvrageUtilise] = new(422, "Type d'ouvrage conservé", "Ce type d'ouvrage ne peut pas être retiré : il est utilisé ou fait partie des types de départ."),
        [ErrorCodes.PrixUniteExistant] = new(422, "Prix déjà saisi", "Cette unité a déjà un prix par défaut."),
        [ErrorCodes.MetierExistant] = new(422, "Métier déjà existant", "Un métier de même nom existe déjà."),
        [ErrorCodes.MetierInactif] = new(422, "Métier désactivé", "Ce métier est désactivé : il ne peut plus être attribué."),
        [ErrorCodes.TiersInactif] = new(422, "Personne désactivée", "Cette personne est désactivée : elle ne peut pas être affectée."),
        [ErrorCodes.OuvrierNonAffecte] = new(422, "Ouvrier non affecté", "Affectez d'abord cette personne au chantier."),
        [ErrorCodes.MetierNonAttribue] = new(422, "Métier non attribué", "Cette personne n'a pas ce métier."),
        [ErrorCodes.ZoneArchivee] = new(422, "Zone archivée", "Cette zone est archivée : aucune nouvelle tâche."),
        [ErrorCodes.TacheVerrouillee] = new(422, "Tâche verrouillée", "Cette tâche est réceptionnée ou annulée : elle ne se modifie plus."),
        [ErrorCodes.TacheDejaPayee] = new(422, "Tâche sur une fiche de paie", "Cette tâche est sur une fiche de paie : elle ne change plus."),
        [ErrorCodes.PaieNonConfiguree] = new(422, "Paie non réglée", "Réglez d'abord la paie de cette personne."),
        [ErrorCodes.TarifManquant] = new(422, "Prix unitaire manquant", "Il manque un prix unitaire pour payer ces tâches."),
        [ErrorCodes.PourcentageInvalide] = new(422, "Pourcentage invalide", "La part payée ne peut pas dépasser l'avancement du travail."),
        [ErrorCodes.FichePayee] = new(422, "Fiche payée", "Cette fiche de paie est payée : elle ne change plus."),
        [ErrorCodes.MontantInvalide] = new(422, "Montant invalide", "Les retenues dépassent ce qui est dû : le net serait négatif."),
        [ErrorCodes.CaisseDejaOuverte] = new(422, "Caisse déjà ouverte", "Ce chef a déjà une caisse ouverte sur ce chantier."),
        [ErrorCodes.ChefNonAffecte] = new(422, "Chef non affecté", "Ce chef n'est pas affecté à ce chantier."),
        [ErrorCodes.CaisseOuverteSurChantier] = new(422, "Caisse ouverte", "Clôturez d'abord la caisse ouverte sur ce chantier."),
        [ErrorCodes.CaisseCloturee] = new(422, "Caisse clôturée", "Cette caisse est clôturée."),
        [ErrorCodes.TitulaireDesactive] = new(422, "Titulaire désactivé", "Le compte de ce chef est désactivé : il ne peut pas recevoir d'argent."),
        [ErrorCodes.JustificatifOuMotifObligatoire] = new(422, "Justificatif obligatoire", "Ajoutez une photo ou un motif."),
        [ErrorCodes.AutoControleInterdit] = new(422, "Contrôle interdit", "Vous ne pouvez pas contrôler ou confirmer votre propre opération."),
        [ErrorCodes.ClotureImpossible] = new(422, "Clôture impossible", "Solde non nul, remise à confirmer ou dépense à contrôler : réglez-les avant de clôturer."),
        [ErrorCodes.MontantSuperieurAuDisponible] = new(422, "Montant trop grand", "Le montant dépasse le disponible de cette caisse."),
        [ErrorCodes.CategorieExistante] = new(422, "Catégorie existante", "Une catégorie de même nom existe déjà."),
        [ErrorCodes.CategorieSysteme] = new(422, "Catégorie du système", "Cette catégorie du système ne se désactive pas et exige toujours une personne."),
    };

    public static Entry Get(string code) =>
        Entries.TryGetValue(code, out var entry) ? entry : new Entry(422, "Règle métier non respectée", "Une règle métier n'est pas respectée.");

    /// <summary>Code par defaut d'une reponse generee par le framework (route inconnue, 401 sans corps, etc.).</summary>
    public static string CodeForStatus(int status) => status switch
    {
        401 => ErrorCodes.NonAuthentifie,
        403 => ErrorCodes.Interdit,
        404 => ErrorCodes.Introuvable,
        409 => ErrorCodes.ConflitVersion,
        413 => ErrorCodes.LotTropGrand,
        429 => ErrorCodes.TropDeRequetes,
        >= 500 => ErrorCodes.ErreurInterne,
        _ => ErrorCodes.Validation,
    };

    /// <summary>URI stable de type d'erreur (RFC 9457), derivee du code.</summary>
    public static string TypeUri(string code) =>
        $"https://chantier.local/errors/{code.ToLowerInvariant().Replace('_', '-')}";
}

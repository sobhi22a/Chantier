# Caisse par chef de chantier : besoins métier

**Slug :** `caisse-chef-chantier` · **Priorité :** Indispensable · **Auteur :** expert-metier-chantier · **Date :** 01/12/2026 · **Version :** 1.2 (alimentation depuis le mobile ajoutée, hypothèses à valider)

## Contexte terrain
- **Demande :** le directeur général (DG) ouvre une caisse à chaque chef de chantier, veut voir comment elle est gérée et comment le chef dépense l'argent.
- **Situation réelle.** Dimanche 29/11/2026, 6 h 30. Coulage prévu jeudi. Le chef doit acheter du fil d'attache à la quincaillerie, payer en main propre les manœuvres qui déchargent le camion de ciment, régler un transporteur particulier et donner une avance de 5 000 DA à un manœuvre. Il a les espèces dans la poche, un téléphone, peu de réseau.
  La moitié de ces dépenses n'a **aucun reçu**. Le soir il note sur un carnet ; à la fin du mois le DG découvre un total, des trous, et une avance oubliée que la paie n'a pas retenue.
- **Chef sur deux chantiers :** il a une caisse par chantier, donc **une enveloppe par caisse**. Les deux sont dans la même sacoche : l'écran doit toujours dire sur quelle caisse il dépense.
- **Quand une caisse est vide**, le chef paie souvent de sa poche et se fait rembourser plus tard.
- **Piège de saisie :** beaucoup comptent oralement en **centimes** (5 000 DA se dit « 500 000 »). L'application ne saisit que des **dinars** et doit le rappeler.
- **Chaîne à suivre :** remise d'argent (`ALM`) → confirmation par le chef → dépense (`DEC`) avec preuve ou motif → contrôle par la direction → comptage (`ARR`) → restitution (`RET`) → clôture.
- **Appui sur le socle** (`docs/metier/socle.md`) : chantier courant, un chef ne voit que ses chantiers, saisie hors ligne, « Envois en attente » et « À vérifier », français et arabe.
- **Mots affichés :** « Dépense » (le numéro reste `DEC`), « Alimentation », « Rendre de l'argent », « Comptage de caisse » (arrêté).

## Décisions prises (réponses de l'utilisateur, 01/12/2026)
| N° | Question | Décision |
|---|---|---|
| Q-CAI-01 | Qui remet l'argent et contrôle ? | Tous les comptes **Direction et Admin** ; le **contrôle** des dépenses peut être accordé à un autre rôle |
| Q-CAI-02 | Une caisse par quoi ? | **Une caisse et un solde par couple (chef, chantier)** |
| Q-CAI-03 | Argent donné à un ouvrier ou un sous-traitant | **Personne obligatoire**, choisie dans la liste ; retenue saisie **à la main** sur la paie depuis la liste des avances |
| Q-CAI-04 | Dépense rejetée, argent manquant | Le montant rejeté revient au solde, **le chef le doit** ; pour chaque écart, **la direction choisit** « perte » ou « à la charge du chef » |
| D-CAI-05 | Alimenter depuis le mobile (« on peut alimenter la caisse avec mobile mais il faut que ce soit synchronisé pour apparaître au chef de chantier ») | **Direction et Admin alimentent aussi depuis le mobile** (lot 2), même sans réseau. Le chef ne voit la remise qu'après synchronisation, et il **confirme toujours** avant que le montant compte |
| D-CAI-06 | Personnes sur le téléphone (**provisoire**, à valider ou changer après les essais) | Noms et métiers des personnes du chantier sur le téléphone ; personne absente : « Journalier occasionnel », puis correction sur le web |

## Hypothèses prises (à valider)
| N° | Hypothèse | Paramétrable |
|---|---|---|
| H-CAI-01 | Une seule caisse **ouverte** par couple (chef, chantier). Après clôture, une nouvelle peut être ouverte. Titulaire : ChefChantier actif, affecté à ce chantier non archivé. Le chantier d'une caisse ne change jamais. | non |
| H-CAI-02 | Une remise d'argent ou une restitution compte seulement quand **celui qui reçoit** confirme. Jamais de confirmation d'office. | non |
| H-CAI-03 | Solde insuffisant : la dépense est **acceptée et signalée « Dépassement »** (le fait a eu lieu). Un solde négatif signifie en principe que le chef a avancé de sa poche : la prochaine alimentation de cette caisse le compense. | non |
| H-CAI-04 | Contrôle **après** la dépense. Pas d'accord préalable. Un seuil « gros montant » signale la dépense à la direction. | seuil : oui, vide par défaut |
| H-CAI-05 | Preuve : 1 à 5 photos (facture, bon, reçu écrit à la main, décharge signée), **sinon** un motif « sans reçu » pris dans une liste. | liste : oui |
| H-CAI-06 | Avant de rejeter, le contrôleur peut demander un complément (« À compléter ») : le chef ajoute une photo ou une explication et renvoie. | non |
| H-CAI-07 | Le contrôleur peut annuler un contrôle (Approuvée ou Rejetée → Saisie), avec motif, tant que la caisse est ouverte. | non |
| H-CAI-08 | Date de dépense : aujourd'hui par défaut, jamais future (heure d'Algérie). Au-delà de **7 jours** en arrière, ou avant l'ouverture de la caisse : avertissement, pas de blocage. | 7 jours : oui |
| H-CAI-09 | Bénéficiaire obligatoire **seulement** pour les catégories payées à une personne ; facultatif pour les autres (vitesse de saisie). | par catégorie |
| H-CAI-10 | Saisie en **dinars**, 2 décimales au maximum ; plus de 2 décimales refusées (pas d'arrondi silencieux). Tout calcul éventuel s'arrondit au centime « loin de zéro ». | non |
| H-CAI-11 | Le comptage porte sur **une caisse**, avec réseau, une fois partis les envois de cette caisse et traitées ses alimentations en attente. Un seul comptage en attente par caisse. Aucune fréquence imposée. | non |
| H-CAI-12 | Chef parti, compte désactivé ou injoignable : avec motif, la direction peut enregistrer une restitution « constatée par la direction » (confirmée d'office, seule exception à H-CAI-02), annuler une restitution contestée, déclarer un comptage à sa place, puis clôturer. | non |
| H-CAI-13 | Direction et Admin voient les caisses de **tous** les chantiers, même sans y être affectés (comme la paie). Un rôle auquel le contrôle est accordé ne voit et ne contrôle que les caisses de **ses chantiers affectés**. | non |
| H-CAI-14 | `CAI`, `ALM`, `DEC`, `RET`, `ARR` sont numérotés **par chantier** et toujours affichés avec son code : `CH-ECO-UV18 / ALM-002`. Deux caisses d'un même chantier partagent les suites : les numéros d'une caisse peuvent sauter. | non |
| H-CAI-15 | La direction consulte et contrôle sur le **web**, y compris depuis un navigateur de téléphone (listes lisibles en petit écran). Dans l'application mobile, elle ne fait qu'**alimenter** (D-CAI-05). | non |
| H-CAI-16 | Seuil « solde bas » réglé caisse par caisse, vide par défaut (aucun montant inventé). | oui |
| H-CAI-17 | Achats en espèces de matériaux : la dépense ne crée pas de livraison. La livraison s'enregistre à part (« non rattachée »). | non |
| H-CAI-18 | Plafond légal des paiements en espèces, valeur d'un reçu écrit à la main, droits de timbre éventuels : **à confirmer** (comptable de l'entreprise ; textes au Journal officiel, joradp.dz). Aucun chiffre n'est codé. | oui |
| H-CAI-19 | **Aucun transfert direct** entre deux caisses, même du même chef : restitution sur l'une, puis alimentation sur l'autre. | non |
| H-CAI-20 | Une dépense se saisit sur la caisse du chantier qui en profite. Une dépense commune à deux chantiers fait **deux dépenses**, montants saisis par le chef (aucun partage automatique). | non |
| H-CAI-21 | Caisse proposée : celle du **chantier courant** ; s'il n'en a pas, choix obligatoire (aucune caisse préchoisie si le chef en a plusieurs). Changer de caisse ne change pas le chantier courant. | non |
| H-CAI-22 | Tant qu'une caisse est ouverte, sont **refusés** : retirer le titulaire de ce chantier, changer son rôle, archiver le chantier. La désactivation du compte reste toujours possible (puis H-CAI-12). Une fois retiré, le chef ne voit plus ses anciennes caisses de ce chantier. | non |
| H-CAI-23 | Une dépense arrivée après la clôture de sa caisse ne peut être reportée que sur une **nouvelle caisse du même chef et du même chantier**, jamais sur un autre chantier. | non |
| H-CAI-24 | L'alerte de doublon et le rappel des avances regardent **toutes les caisses du chef**. La liste des avances de la paie additionne toutes les caisses, de tous les chefs. | non |
| H-CAI-25 | Les totaux par chef portent sur les caisses **ouvertes** ; une case « Inclure les clôturées » ajoute les autres. | non |
| H-CAI-26 | Sur mobile : pas d'ouverture de caisse, pas d'annulation d'une remise déjà envoyée, pas de contrôle ni de clôture (web). | non |
| H-CAI-27 | Le téléphone de la direction reçoit seulement les caisses ouvertes (chef, chantier, numéro) et leurs alimentations : ni solde, ni dépense, ni photo, ni personne payée. | non |
| H-CAI-28 | Avant envoi, la remise se corrige ou s'abandonne sur le téléphone. La date de remise saisie est conservée (ce n'est pas la date d'envoi). Tout passe par le serveur : aucun échange direct d'un téléphone à l'autre. | non |
| H-CAI-29 | Remise refusée à l'envoi : gardée dans « À vérifier » jusqu'à ce que la direction la ressaisisse ou l'abandonne. | non |
| H-CAI-30 | Alimenter la caisse d'un titulaire désactivé est refusé (web et mobile) : il ne pourrait pas confirmer. | non |
| H-CAI-31 | Une remise datée du jour d'un comptage validé ou avant, arrivée après, est marquée « Antérieure au comptage ». | non |

## Droits par rôle (synthèse)
O = autorisé, — = refusé, « siennes » = ses propres caisses seulement.

| Action | Admin | Direction | ConducteurTravaux | Achats | ChefChantier | ChefEquipe |
|---|---|---|---|---|---|---|
| Voir toutes les caisses, totaux par chef, journaux, justificatifs | O | O | — (1) | — (1) | — | — |
| Voir ses caisses, journaux, justificatifs | — | — | — | — | siennes | — |
| Ouvrir, clôturer, régler le seuil | O | O | — | — | — | — |
| Alimenter (web et mobile) | O | O | — | — | — | — |
| Annuler une alimentation non confirmée (web) | O | O | — | — | — | — |
| Sur mobile : liste des caisses ouvertes et de leurs alimentations, sans solde | O | O | — | — | — | — |
| Confirmer ou contester une alimentation | — | — | — | — | siennes | — |
| Saisir, corriger, annuler, renvoyer une dépense | — | — | — | — | siennes | — |
| Approuver, demander un complément, rejeter, annuler un contrôle | O | O | — (1) | — (1) | — | — |
| Créer ou annuler une restitution | — (2) | — (2) | — | — | siennes | — |
| Confirmer ou contester une restitution | O | O | — | — | — | — |
| Déclarer, annuler un comptage | — (2) | — (2) | — | — | siennes | — |
| Valider ou refuser un comptage | O | O | — | — | — | — |
| Tenir la liste des catégories | O | O | — | — | — | — |
| Liste des avances par personne | O | O | — (3) | — (3) | siennes | — |
| Exporter, imprimer | O | O | — | — | siennes | — |

(1) Non attribué par défaut. L'Admin peut accorder le **contrôle des dépenses** : le rôle voit alors les caisses, journaux et justificatifs de ses chantiers affectés seulement (H-CAI-13).
(2) Sauf action « constatée par la direction » (H-CAI-12).
(3) Visible aussi des rôles auxquels l'Admin a accordé la paie.

Règle transversale : **personne ne contrôle sa propre dépense** et personne ne confirme un transfert qu'il a lui-même envoyé. La caisse d'un autre est « introuvable » pour qui n'a pas le droit de la voir, même s'il travaille sur le même chantier.

## User stories

### US-CAI-001 : Ouvrir une caisse à un chef sur un chantier  ·  Indispensable  ·  Lot 1
En tant que directeur général, je veux ouvrir une caisse à un chef pour un chantier, avec un premier montant, afin de savoir ce que je lui ai confié et pour où.

**Critères d'acceptation**
- CA-CAI-001.1 (nominal) : Étant donné `chef2.dev` sans caisse sur « École UV18 », quand je choisis ce chef et ce chantier, je saisis 200 000,00 et j'appuie sur « Ouvrir », alors la caisse `CH-ECO-UV18 / CAI-001` est **Ouverte**, avec `ALM-001` de 200 000,00 DZD **À confirmer**, solde **0,00**, date du jour, mode Espèces, mon nom et l'heure.
- CA-CAI-001.2 (champs) : Sans titulaire, sans chantier ou sans montant, ouverture refusée avec le champ signalé. Montant 0, négatif ou à 3 décimales : refusé. Date future ou incomplète : `DATE_INVALIDE`.
- CA-CAI-001.3 (déjà ouverte) : Étant donné une caisse ouverte pour ce chef sur ce chantier, quand j'en ouvre une seconde, alors `CAISSE_DEJA_OUVERTE` et rien n'est créé. Le même chef peut recevoir une caisse sur **un autre** chantier ; deux chefs d'un même chantier ont chacun la leur.
- CA-CAI-001.4 (doublon) : Deux appuis, ou deux directeurs au même instant, donnent une seule caisse et une seule alimentation.
- CA-CAI-001.5 (rôle) : Tout autre rôle que ceux du tableau n'a pas le bouton ; forcé, il reçoit `INTERDIT`. Un titulaire qui n'est pas ChefChantier actif est refusé.
- CA-CAI-001.6 (hors ligne) : N/A : écran web, réseau nécessaire ; sans réseau, message clair et rien n'est perdu de la saisie à l'écran.
- CA-CAI-001.7 (grande liste) : Avec 100 chefs et 50 chantiers, les deux listes se filtrent par nom ou code ; seuls les couples sans caisse ouverte sont proposés.
- CA-CAI-001.8 (chantier) : Chef non affecté au chantier : `CHEF_NON_AFFECTE`. Chantier archivé : `CHANTIER_ARCHIVE`. Si le chef n'a qu'un chantier possible, il est préchoisi.

### US-CAI-002 : Alimenter une caisse et confirmer la réception  ·  Indispensable  ·  Lot 1 (web), lot 2 (mobile)
En tant que directeur général, je veux ajouter de l'argent à une caisse et que le chef confirme, afin qu'aucune remise ne soit contestable.

**Critères d'acceptation**
- CA-CAI-002.1 (alimenter) : Étant donné la caisse UV18 de `chef2.dev` à 142 499,50, quand je l'alimente de 50 000,00, alors `ALM-002` est **À confirmer** et le solde reste 142 499,50 ; l'écran montre « 50 000,00 en attente de confirmation ». Sa caisse OL40 ne change pas.
- CA-CAI-002.2 (confirmer) : Quand le titulaire appuie sur « J'ai reçu » puis confirme le montant et le **nom du chantier** affichés en grand, avec « Remis par [nom] le JJ/MM/AAAA » (2 gestes), alors **Confirmée** et solde 192 499,50.
- CA-CAI-002.3 (contester) : « Contester » exige un motif (Montant différent · Rien reçu · Mauvaise caisse · Autre) ; « Montant différent » exige le montant réellement reçu, « Autre » une remarque. Statut **Contestée**, solde inchangé ; la direction annule (motif) et ressaisit sur la bonne caisse.
- CA-CAI-002.4 (définitif) : Une alimentation confirmée ne se modifie ni ne s'annule ; une erreur se corrige par une restitution ou une nouvelle alimentation. Annuler une confirmée : `TRANSITION_INTERDITE`.
- CA-CAI-002.5 (rappel avant dépense) : Étant donné un solde de 1 000,00 et une alimentation de 20 000,00 à confirmer **sur la caisse choisie**, quand le chef saisit une dépense de 6 000,00, alors le téléphone propose « Confirmez d'abord la réception de 20 000,00 » (1 geste) ou « Pas encore reçu ».
- CA-CAI-002.6 (hors ligne) : Sans réseau, le chef confirme ou conteste ; l'action est « en attente d'envoi » et le solde provisoire en tient compte. Si la direction a annulé l'alimentation entre-temps, la confirmation va dans « À vérifier » avec « Alimentation annulée par la direction » ; le solde reste inchangé.
- CA-CAI-002.7 (doublon) : Deux appuis sur « J'ai reçu » donnent une seule confirmation. Si la direction saisit un second montant identique le même jour sur la même caisse, avertissement « Même montant déjà remis aujourd'hui », non bloquant.
- CA-CAI-002.8 (date, montant) : Montant > 0 ; date de remise complète, jamais future (`DATE_INVALIDE`).
- CA-CAI-002.9 (rôle) : Seul le titulaire confirme ; la direction ne peut pas confirmer à sa place (si le chef est absent, elle annule). La caisse d'un collègue est « introuvable ». Caisse clôturée : `CAISSE_CLOTUREE`.
- CA-CAI-002.10 (grande liste) : N/A : les alimentations en attente sont affichées en tête de « Mes caisses », avec le chantier (en pratique 1 à 3) ; l'historique suit US-CAI-007.

### US-CAI-015 : Alimenter une caisse depuis le téléphone  ·  Indispensable  ·  Lot 2
En tant que directeur général (ou Admin), je veux noter la remise d'argent sur mon téléphone au moment où je la fais, même sans réseau, afin que le chef la confirme dès qu'elle lui parvient.

**Critères d'acceptation**
- CA-CAI-015.1 (nominal) : Quand je touche « Alimenter », je choisis la caisse (chef et chantier), je tape 50 000, « Enregistrer », puis je confirme « 50 000,00 DA pour [chef] · [chantier] », alors la remise est enregistrée avec la date du jour, le mode Espèces et mon nom.
- CA-CAI-015.2 (rapidité) : **5 gestes**, moins de 30 s. Aucune caisse n'est préchoisie. Changer la date ou le mode, ajouter une référence ou une remarque coûte un geste de plus chacun.
- CA-CAI-015.3 (en attente d'envoi) : Sans réseau, la remise affiche « ALM · numéro en attente », « **En attente d'envoi : pas encore visible par le chef** », dans mes remises et dans « Envois en attente ». Elle reste après fermeture de l'application et ne change aucun solde.
- CA-CAI-015.4 (synchronisation) : Une fois envoyée, elle reçoit son numéro et affiche « Envoyée : à confirmer par le chef ». Le chef **ne la voit qu'après la synchronisation de son propre téléphone** ; le solde ne change qu'après son « J'ai reçu » (US-CAI-002).
- CA-CAI-015.5 (corriger, abandonner) : Avant envoi, je corrige ou j'abandonne (confirmation). Après envoi, ni l'un ni l'autre sur le téléphone : « Pour annuler, utilisez le web ».
- CA-CAI-015.6 (suivi) : Après synchronisation, je vois Confirmée, Contestée (motif, montant reçu) ou Annulée, avec la date.
- CA-CAI-015.7 (refus à l'envoi) : Si la caisse a été clôturée (`CAISSE_CLOTUREE`), si le titulaire est désactivé (`TITULAIRE_DESACTIVE`) ou si mon droit est retiré (`INTERDIT`), la remise va dans « À vérifier » avec chef, chantier, montant, date et motif. Choix : « Ressaisir sur une autre caisse » (préremplie, sans caisse choisie) ou « Abandonner » avec le rappel « Si l'argent a déjà été remis, ressaisissez-le ou reprenez-le ». Le chef ne voit rien d'une remise refusée.
- CA-CAI-015.8 (doublon) : Deux appuis ou un renvoi : une seule remise. Un même montant, le même jour, sur la même caisse, connu du téléphone : avertissement « Même montant déjà remis aujourd'hui », non bloquant. Deux directeurs hors ligne notant la même remise : les deux arrivent, marquées « Doublon possible » ; le chef voit qui a remis chacune et conteste celle en trop (« Rien reçu »).
- CA-CAI-015.9 (montant, date) : Montant 0, négatif ou à 3 décimales refusé ; mention « en dinars, pas en centimes ». Date par pastilles ou calendrier, jamais future ni incomplète (`DATE_INVALIDE`).
- CA-CAI-015.10 (rôle, chantier) : Seuls Direction et Admin ont le bouton, pour les caisses de tous les chantiers. Un chef, un contrôleur délégué ou tout autre rôle ne l'a pas ; forcé : `INTERDIT`. Personne n'alimente sa propre caisse.
- CA-CAI-015.11 (grande liste) : Avec 120 caisses, les 5 dernières alimentées sont en tête ; la recherche par nom de chef ou code de chantier répond en moins de 2 s sans réseau.
- CA-CAI-015.12 (liste ancienne) : La liste porte « Données du JJ/MM/AAAA HH:MM ». Une caisse ouverte sur le web n'apparaît qu'après synchronisation. Jamais synchronisé : « Synchronisez pour voir les caisses ».
- CA-CAI-015.13 (confidentialité) : Le téléphone ne porte aucun solde, dépense, photo ni personne payée des chefs (H-CAI-27). Un autre compte sur le même appareil ne voit ni la liste ni les remises en attente, et ne les envoie jamais. Droit retiré : la liste disparaît à la synchronisation suivante.
- CA-CAI-015.14 (arabe, soleil) : Comme CA-CAI-003.13.

### US-CAI-003 : Saisir une dépense  ·  Indispensable  ·  Lot 1 (web), lot 2 (mobile)
En tant que chef de chantier, je veux noter une dépense en moins de 30 secondes, au moment où je paie, sur la bonne caisse.

**Critères d'acceptation**
- CA-CAI-003.1 (nominal) : Étant donné le chantier courant « École UV18 » où j'ai une caisse, quand je touche « + Dépense », je tape 45 000, je touche « Matériaux » puis « Photo du reçu », je prends la photo et je la garde, alors la dépense est enregistrée sur la caisse UV18, à la date du jour, statut **Saisie**, avec un numéro `DEC` de ce chantier ; seul le solde de cette caisse baisse de 45 000,00. Le chantier ne se saisit pas : c'est celui de la caisse.
- CA-CAI-003.2 (rapidité) : Le cas nominal prend **6 gestes** (« + Dépense », montant, catégorie, « Photo du reçu », prise, « Garder » qui enregistre) ; sans reçu, **5 gestes** (« + Dépense », montant, catégorie, « Sans reçu », motif qui enregistre). Moins de 30 s. Changer de caisse, de date, ajouter un bénéficiaire ou une remarque coûte un geste de plus chacun.
- CA-CAI-003.3 (dinars) : Sous le champ, le montant s'affiche en grand et formaté (« 45 000,00 DA ») avec la mention « en dinars, pas en centimes ». « 12500,50 » et « 12500.50 » donnent 12 500,50. Un montant supérieur au disponible de la caisse demande confirmation (« Vérifiez le montant : en dinars ? ») sans bloquer.
- CA-CAI-003.4 (dépassement) : Étant donné une caisse à 5 000,00, quand j'y enregistre 6 000,00, alors le téléphone avertit, la dépense est acceptée, marquée **Dépassement**, et le solde affiche −1 000,00, **même si une autre de mes caisses a de l'argent**. La marque reste après une alimentation.
- CA-CAI-003.5 (montant, catégorie) : Montant vide, 0, négatif ou à 3 décimales : refusé sur le champ. Sans catégorie : enregistrement impossible. « Divers » exige une remarque.
- CA-CAI-003.6 (date) : Choix par pastilles « Aujourd'hui · Hier · Autre date » (calendrier), jamais au clavier. Date future, incomplète (`../11/2026`) ou impossible : `DATE_INVALIDE`. Le 01/12/2026, une dépense du 24/11 passe sans message ; du 23/11 : avertissement « Plus de 7 jours ».
- CA-CAI-003.7 (hors ligne) : Sans réseau, la dépense est gardée avec « DEC · numéro en attente » et le code du chantier, visible dans la caisse et dans « Envois en attente » ; aucun message d'échec.
- CA-CAI-003.8 (double appui, renvoi) : Deux appuis ou deux envois de la même saisie donnent **une** dépense et **un** numéro.
- CA-CAI-003.9 (saisie en double) : Étant donné une dépense non annulée, sur **n'importe laquelle de mes caisses**, de même montant, même date et même catégorie (et même bénéficiaire s'il est renseigné), quand j'enregistre, alors avertissement « Déjà saisie ? » avec le chantier, « Voir » ou « C'est une autre dépense » ; jamais de blocage. Le contrôleur voit la marque « Doublon possible ».
- CA-CAI-003.10 (rôle, chantier) : Seul le titulaire saisit dans sa caisse. La caisse d'un autre est « introuvable ». Sans aucune caisse ouverte, le bouton est absent avec le message « Aucune caisse ouverte ».
- CA-CAI-003.11 (simultané) : Avec un solde de 5 000,00, deux dépenses de 3 000,00 arrivant au même instant sur la même caisse sont toutes deux comptées ; le solde est −1 000,00 et une seule est marquée Dépassement.
- CA-CAI-003.12 (grande liste) : Les catégories tiennent sur un écran ; les bénéficiaires récents (8) sont des pastilles ; la recherche d'une personne parmi 200 répond en moins de 2 s sans réseau.
- CA-CAI-003.13 (arabe, soleil) : Libellés et catégories en français et arabe ; montants et numéros de gauche à droite ; boutons de 56 dp, montant d'au moins 24 sp.
- CA-CAI-003.14 (choix de la caisse) : Avec deux caisses, l'en-tête de la saisie affiche en grand le **nom et le code du chantier** et le solde ; la caisse du chantier courant est préchoisie ; l'autre se choisit en 1 geste. Si le chantier courant n'a pas de caisse, aucune n'est préchoisie et je dois en choisir une (1 geste). Avec une seule caisse, aucun geste.
- CA-CAI-003.15 (dépense commune) : Un transport de 7 000,50 pour les deux chantiers se saisit en deux dépenses (4 000,00 sur UV18, 3 000,50 sur OL40) ; aucun partage automatique.

### US-CAI-004 : Garder la preuve ou dire pourquoi il n'y en a pas  ·  Indispensable  ·  Lot 1 (web), lot 2 (mobile)
En tant que directeur général, je veux voir un justificatif ou un motif pour chaque dépense afin de distinguer un reçu manquant d'une dépense douteuse.

**Critères d'acceptation**
- CA-CAI-004.1 (obligation) : Sans photo **et** sans motif, enregistrement impossible (`JUSTIFICATIF_OU_MOTIF_OBLIGATOIRE`). Motifs : Vendeur sans reçu · Transporteur ou particulier · Reçu perdu · Payé en main propre · Autre (remarque obligatoire).
- CA-CAI-004.2 (hors ligne) : Une dépense annoncée « avec photo » est acceptée même si l'image n'est pas encore partie ; elle porte « Photo en attente » jusqu'à réception, puis la marque disparaît. L'image n'est jamais perdue si l'envoi échoue.
- CA-CAI-004.3 (photo pas arrivée) : Quand le contrôleur approuve une dépense « Photo en attente », une confirmation « La photo n'est pas encore arrivée » est demandée.
- CA-CAI-004.4 (ajout tardif) : Le chef peut ajouter une photo à une dépense Saisie, À compléter ou **Approuvée** (sans toucher au montant) ; l'ajout est daté et signé. Impossible sur Rejetée ou Annulée.
- CA-CAI-004.5 (limites) : Au plus 5 photos ; la 6e est refusée. Un fichier qui n'est pas une image est refusé avec un message clair.
- CA-CAI-004.6 (renvoi) : Une photo renvoyée après coupure n'apparaît qu'une fois.
- CA-CAI-004.7 (droits) : Seuls le titulaire et ceux qui ont le droit de voir cette caisse ouvrent la photo ; pour tout autre, « introuvable ».
- CA-CAI-004.8 (date, unité) : N/A : la photo n'a ni date saisie ni quantité.
- CA-CAI-004.9 (grande liste) : 30 dépenses avec photo en attente partent une à une sans figer l'écran ; le journal n'affiche que des vignettes.

### US-CAI-005 : Donner de l'argent à un ouvrier ou à un sous-traitant  ·  Indispensable  ·  Lot 1 (liste), lot 3 (affichage sur la fiche de paie)
En tant que directeur général, je veux savoir à qui les chefs ont donné de l'argent afin de ne pas le payer deux fois.

**Critères d'acceptation**
- CA-CAI-005.1 (nominal) : « Avance ouvrier » (bouton direct sur la caisse affichée) : montant, choix de la personne, photo de la décharge signée ou motif, **6 gestes** au plus. La dépense porte la personne choisie.
- CA-CAI-005.2 (obligation) : Pour les catégories « Avance ouvrier » et « Paiement ouvrier ou sous-traitant », la personne se choisit dans la liste des personnes **du chantier de la caisse** ; un nom tapé à la main est refusé. Personne absente : sur le web, le chef l'ajoute au chantier (droit existant). **Sur le mobile, aucun ajout** (D-CAI-06, provisoire) : le chef saisit « Journalier occasionnel » avec le nom, puis corrige sur le web vers « Avance ouvrier » une fois la personne ajoutée. Un vrai journalier de passage reste « Journalier occasionnel ».
- CA-CAI-005.10 (à rattacher) : Tant qu'elle n'est pas corrigée, cette dépense **ne figure pas dans la liste des avances**. La correction se fait tant qu'elle est Saisie ou À compléter ; le contrôleur peut « Demander un complément » pour la faire rattacher, ou annuler son contrôle si elle est déjà Approuvée.
- CA-CAI-005.3 (rappel) : Au choix de la personne, le téléphone affiche « Déjà donné ce mois sur vos caisses : 8 000,00 DA » (toutes ses caisses ; jamais le salaire ni les évaluations).
- CA-CAI-005.4 (liste) : La liste « Avances par personne et par mois » additionne, **toutes caisses et tous chefs**, les dépenses Saisies, À compléter et Approuvées de ces catégories, selon la date de la dépense, avec le détail par chantier ; les Rejetées figurent à part, les Annulées sont exclues (calcul §5).
- CA-CAI-005.5 (paie) : La retenue se saisit à la main sur la fiche de paie ; aucun montant de fiche ne change tout seul. Au lot 3, la fiche affiche le total des avances du mois à côté de la retenue.
- CA-CAI-005.6 (hors ligne, doublon) : La liste des personnes (**nom et métiers seulement**, jamais téléphone, adresse ni tarif) est disponible sans réseau ; une seconde avance à la même personne, le même jour, du même montant, sur n'importe laquelle de mes caisses, déclenche « Déjà saisie ? ».
- CA-CAI-005.7 (unité, date) : Montant en DZD, date complète (mêmes règles que US-CAI-003).
- CA-CAI-005.8 (rôle, chantier) : Un chef ne voit que les avances de ses caisses ; les rôles sans droit ne voient rien. Un rôle à contrôle accordé n'obtient pas la liste de la paie. Une personne d'un autre chantier que celui de la caisse n'est pas proposée.
- CA-CAI-005.9 (grande liste) : Avec 200 personnes, liste filtrable par nom, chantier, chef et mois, avec total.

### US-CAI-006 : Corriger ou annuler une dépense  ·  Indispensable  ·  Lot 1 (web), lot 2 (mobile)
En tant que chef de chantier, je veux corriger une erreur avant le contrôle afin que chaque caisse tombe juste.

**Critères d'acceptation**
- CA-CAI-006.1 (corriger) : Sur une dépense **Saisie** ou **À compléter**, je modifie montant, date, catégorie, bénéficiaire, remarque, photos ; le numéro ne change pas, l'ancienne valeur reste dans l'historique, le solde de la caisse est recalculé.
- CA-CAI-006.2 (mauvaise caisse) : La caisse d'une dépense ne se modifie pas. « Mettre sur une autre caisse » annule la dépense et la recrée, en un seul geste de confirmation, sur une autre de mes caisses ouvertes (montant, date, catégorie, photos conservés ; nouveau numéro du chantier choisi). La personne payée est à rechoisir si elle n'est pas sur ce chantier.
- CA-CAI-006.3 (annuler) : Motif obligatoire (Erreur de saisie · Saisie en double · Achat rendu · Mauvaise caisse · Autre). La ligne reste visible, barrée, hors de tous les totaux ; numéro non réutilisé.
- CA-CAI-006.4 (verrouillage) : Sur Approuvée, Rejetée ou Annulée : ni modification, ni annulation, ni changement de caisse (`TRANSITION_INTERDITE`), seule la photo s'ajoute sur une Approuvée.
- CA-CAI-006.5 (hors ligne, conflit) : Corriger, annuler et changer de caisse marchent sans réseau. Si la dépense a été contrôlée entre-temps, le serveur garde le contrôle, ma version va dans « À vérifier » avec les deux valeurs, et **aucune** copie n'est créée sur l'autre caisse.
- CA-CAI-006.6 (jamais envoyée) : Corriger une dépense pas encore partie, y compris sa caisse, modifie la saisie en attente, sans conflit ni numéro perdu.
- CA-CAI-006.7 (doublon) : Deux appuis : une seule annulation, une seule copie, solde rétabli une seule fois.
- CA-CAI-006.8 (montant, date) : Mêmes refus que US-CAI-003.
- CA-CAI-006.9 (rôle, chantier) : Seul le titulaire ; la direction ne modifie jamais le montant d'une dépense. Caisse clôturée : `CAISSE_CLOTUREE`.
- CA-CAI-006.10 (grande liste) : N/A : une dépense à la fois.

### US-CAI-007 : Voir mes caisses  ·  Indispensable  ·  Lot 1 (web), lot 2 (mobile)
En tant que chef de chantier, je veux voir combien je dois avoir dans chaque enveloppe et où est passé le reste.

**Critères d'acceptation**
- CA-CAI-007.1 (nominal) : L'écran affiche la caisse du chantier courant : chantier en grand, **Solde**, **Disponible** s'il y a une restitution en attente, alimentations à confirmer, dépenses « À compléter » ou rejetées avec leur motif, puis le journal (date, numéro, catégorie, montant signé, statut en icône **et** texte, solde après la ligne).
- CA-CAI-007.2 (solde négatif) : Un solde négatif affiche « −1 000,00 DA : à vous rembourser (à vérifier) », jamais le seul signe moins en petit.
- CA-CAI-007.3 (hors ligne) : Sans réseau, affichage et changement de caisse en moins de 2 s, avec « Provisoire » sur les caisses qui ont des envois en attente et « Données du JJ/MM/AAAA HH:MM » (calcul §3).
- CA-CAI-007.4 (confidentialité) : Le téléphone d'un chef ne reçoit que ses caisses (celui de la direction : CA-CAI-015.13) ; un autre compte sur le même appareil ne les voit pas.
- CA-CAI-007.5 (clôturées) : Une caisse clôturée reste consultable par son titulaire tant qu'il est affecté au chantier.
- CA-CAI-007.6 (date, doublon) : Dates complètes affichées ; aucune ligne en double après une synchronisation reprise.
- CA-CAI-007.7 (grande liste) : Avec 1 000 opérations, les 20 plus récentes en moins de 2 s, chargement au défilement, filtres par mois et statut.
- CA-CAI-007.8 (rôle) : Un rôle sans aucun droit sur la caisse n'a aucun menu Caisse.
- CA-CAI-007.9 (plusieurs caisses) : Avec deux caisses ou plus, une pastille par caisse (code du chantier et solde) et un « Total de mes caisses » (248 749,25 pour 192 499,50 et 56 249,75). Le total est une information : on ne dépense jamais « sur le total ».

### US-CAI-008 : Suivre les caisses par chef  ·  Indispensable  ·  Lot 1
En tant que directeur général, je veux voir pour chaque chef le total de ses caisses puis le détail par chantier, afin de savoir où est mon argent.

**Critères d'acceptation**
- CA-CAI-008.1 (nominal) : Une ligne **par chef** : nombre de caisses ouvertes, reçu, rendu, dépensé, solde, disponible, à contrôler (nombre et montant), rejeté. Elle se déplie en **une ligne par caisse** : chantier, mêmes montants, dernier comptage (date et écart), **dernière opération reçue le** JJ/MM/AAAA HH:MM, marques « Solde bas », « Négatif », « Dépassement », « Confirmation en attente ». Total général en bas (calcul §6).
- CA-CAI-008.2 (négatif non masqué) : Le total d'un chef additionne les soldes, négatifs compris ; si l'une de ses caisses est négative, la ligne du chef porte la marque même quand le total est positif.
- CA-CAI-008.3 (journal) : La fiche d'une caisse montre son journal complet avec solde après chaque ligne, les photos, les motifs, et les filtres catégorie, statut, période, « sans reçu ».
- CA-CAI-008.4 (saisies pas encore arrivées) : Le tableau rappelle « Les dépenses saisies sans réseau apparaissent à leur arrivée » ; la date de dernière opération permet de repérer un chef silencieux.
- CA-CAI-008.5 (solde bas) : Avec un seuil de 20 000,00 sur une caisse, un solde de 19 999,99 est marqué, 20 000,00 ne l'est pas. Sans seuil, aucune marque.
- CA-CAI-008.6 (rôle, chantier) : Sans le droit, l'écran n'existe pas. Un rôle à contrôle accordé ne voit que les caisses de ses chantiers ; ses totaux ne portent que sur elles. Ouvrir une autre caisse : « introuvable ».
- CA-CAI-008.7 (hors ligne) : N/A : web, réseau nécessaire.
- CA-CAI-008.8 (grande liste) : 50 chefs, 120 caisses et 20 000 opérations : tableau et fiche en moins de 2 s, pagination et tri.
- CA-CAI-008.9 (unité, doublon) : Tous les montants en DZD, 2 décimales, séparateur de milliers ; N/A pour le doublon (lecture).
- CA-CAI-008.10 (filtres) : Filtre par chantier (total des caisses de ce chantier) et case « Inclure les clôturées », décochée par défaut.

### US-CAI-009 : Contrôler les dépenses  ·  Indispensable  ·  Lot 1
En tant que directeur général, je veux approuver ou refuser chaque dépense afin que l'argent soit justifié.

**Critères d'acceptation**
- CA-CAI-009.1 (liste) : « À contrôler » liste les dépenses Saisies des caisses que j'ai le droit de voir : plus anciennes d'abord, avec chef, chantier et marques « Sans reçu », « Photo en attente », « Gros montant », « Dépassement », « Doublon possible », « Ancienne », « Antérieure au comptage ».
- CA-CAI-009.2 (approuver) : 1 geste depuis la ligne : **Approuvée**, avec qui et quand ; le solde ne change pas.
- CA-CAI-009.3 (complément) : « Demander un complément » (remarque obligatoire) : **À compléter**, montant toujours déduit. Le chef ajoute photo, explication ou correction et « Renvoie » : retour à **Saisie**.
- CA-CAI-009.4 (rejeter) : Motif obligatoire (Non justifiée · Dépense non autorisée · Montant incorrect · Doublon · Autre). **Rejetée** : le montant revient dans le solde de cette caisse (le chef en est redevable), il s'ajoute à « Rejeté ».
- CA-CAI-009.5 (se tromper) : « Annuler le contrôle » (motif) ramène à Saisie ; le solde suit. Caisse clôturée : impossible.
- CA-CAI-009.6 (en nombre) : Je sélectionne jusqu'à 50 dépenses et « Approuver » : chacune est tracée ; celles qui ne peuvent plus l'être (annulées, modifiées entre-temps) sont listées avec leur motif. Pas de rejet groupé.
- CA-CAI-009.7 (modifiée entre-temps) : Si le chef a changé le montant pendant que je lisais, mon contrôle est refusé et la nouvelle valeur affichée.
- CA-CAI-009.8 (doublon) : Deux appuis, ou deux contrôleurs : un seul contrôle ; le second voit « Déjà contrôlée ».
- CA-CAI-009.9 (rôle, chantier) : Un chef qui force l'appel reçoit `INTERDIT` ; contrôler sa propre dépense : `AUTO_CONTROLE_INTERDIT`. Un contrôleur délégué sur un chantier non affecté : « introuvable ».
- CA-CAI-009.10 (hors ligne, date, unité) : N/A : web, aucune date ni quantité saisie ; le chef voit le résultat à sa prochaine synchronisation. Un motif ou une remarque obligatoire manquant bloque l'action.
- CA-CAI-009.11 (grande liste) : 500 dépenses à contrôler : pagination, filtres chef, chantier, catégorie, période ; réponse en moins de 2 s.

### US-CAI-010 : Rendre de l'argent à la direction  ·  Indispensable  ·  Lot 1 (web), lot 2 (mobile)
En tant que chef de chantier, je veux noter l'argent que je rends afin qu'il ne me soit plus compté.

**Critères d'acceptation**
- CA-CAI-010.1 (nominal) : Étant donné une caisse à 192 000,00, quand je rends 30 000,00, alors une restitution `RET` **À confirmer** : solde 192 000,00, **disponible 162 000,00**. Après confirmation par la direction : solde et disponible 162 000,00.
- CA-CAI-010.2 (montant) : Pastille « Tout rendre » = disponible de la caisse. Plus que ce disponible, même si une autre caisse a de l'argent : refusé (`MONTANT_SUPERIEUR_AU_DISPONIBLE`). Disponible nul ou négatif : bouton inactif. Montant > 0, date complète non future.
- CA-CAI-010.3 (contester, annuler) : La direction conteste avec motif (le solde ne change pas, le disponible remonte) ; le chef annule avec motif une restitution À confirmer ou Contestée.
- CA-CAI-010.4 (hors ligne, doublon) : Saisie sans réseau possible ; deux appuis ou renvoi : une seule restitution.
- CA-CAI-010.5 (rôle) : Seul le titulaire crée (sauf H-CAI-12) ; seul un autre que lui confirme. Caisse d'un collègue : « introuvable ».
- CA-CAI-010.6 (grande liste) : N/A : suit le journal (US-CAI-007).
- CA-CAI-010.7 (d'une caisse à l'autre) : Pour passer 20 000,00 de UV18 à OL40 : restitution sur UV18, confirmation par la direction, alimentation sur OL40, « J'ai reçu » du chef (calcul §2 bis). Aucun autre moyen (H-CAI-19).

### US-CAI-011 : Travailler sans réseau sans rien perdre  ·  Indispensable  ·  Lot 2
En tant que chef de chantier, je veux saisir toute ma semaine sans réseau, sur toutes mes caisses, et que tout parte correctement.

**Critères d'acceptation**
- CA-CAI-011.1 (nominal) : 40 dépenses sur 2 caisses, 25 photos et 1 confirmation saisies hors ligne partent dans l'ordre de saisie ; chacune existe une fois, sur sa caisse ; les numéros se suivent par chantier ; « À jour » s'affiche avec l'heure.
- CA-CAI-011.2 (refus) : Une dépense refusée (caisse clôturée entre-temps, droit perdu) va dans « À vérifier » avec le motif, le chantier, le montant et les photos conservés. L'argent ayant été dépensé, rien n'est supprimé sans mon choix : « Mettre sur ma nouvelle caisse de ce chantier » si elle existe (H-CAI-23), ou abandonner après confirmation.
- CA-CAI-011.3 (solde remplacé) : À la réponse du serveur, son solde remplace mon solde provisoire sans action de ma part.
- CA-CAI-011.4 (conflit) : Sur un statut (confirmation, contrôle), la version du serveur gagne ; ma saisie reste visible dans « À vérifier ».
- CA-CAI-011.5 (heure) : La date de la dépense est celle choisie ; l'heure du téléphone sert seulement à « saisi le ».
- CA-CAI-011.6 (rôle) : Les saisies d'un utilisateur ne partent jamais sous le compte d'un autre.
- CA-CAI-011.7 (date, unité, doublon) : Les contrôles de US-CAI-003 s'appliquent sur le téléphone **avant** l'envoi ; un renvoi ne crée rien.
- CA-CAI-011.8 (grande file) : 200 saisies et photos en attente : envoi par petits lots, écran fluide, reprise après coupure.
- CA-CAI-011.9 (nouvelle caisse) : Une caisse ouverte par la direction apparaît à la synchronisation suivante ; avant, je ne peux pas dépenser dessus.

### US-CAI-012 : Compter une caisse  ·  Important  ·  Lot 3
En tant que directeur général, je veux que le chef compte les espèces d'une caisse et déclare le montant afin de constater tout écart à une date précise.

**Critères d'acceptation**
- CA-CAI-012.1 (déclarer) : L'écran rappelle « Comptez seulement l'argent de la caisse [chantier] ». Le chef saisit le montant compté (0 accepté) ; **le montant attendu n'est affiché qu'après la saisie**, puis l'écart. Écart non nul : explication obligatoire. Comptage `ARR` **Déclaré**.
- CA-CAI-012.2 (conditions) : Avec des envois en attente ou une alimentation à confirmer **sur cette caisse**, la déclaration est bloquée avec la liste de ce qui reste à faire. Les autres caisses ne bloquent pas. Sans réseau : « Réseau nécessaire pour compter la caisse » (H-CAI-11).
- CA-CAI-012.3 (valider) : Écart nul : « Valider » suffit. Écart non nul : la direction **doit choisir**, sans choix par défaut, « Passer en perte (ou en gain) » qui corrige le solde, ou « Laisser à la charge du chef » qui ne change rien ; motif obligatoire.
- CA-CAI-012.4 (rejetés) : Avant « Passer en perte », l'écran rappelle « Cette caisse porte 8 000,00 DA de dépenses rejetées : ils seraient effacés ».
- CA-CAI-012.5 (entre-temps) : Le montant attendu et l'écart sont figés à la déclaration ; la validation ajoute l'**écart** au solde du moment, elle ne remplace pas le solde par le montant compté (calcul §4, cas D).
- CA-CAI-012.6 (refuser, annuler) : « Refuser » (motif) : le chef recompte, rien ne change. Le chef peut annuler un comptage encore Déclaré (erreur de comptage).
- CA-CAI-012.7 (dépense oubliée) : Une dépense datée du jour d'un comptage validé de sa caisse ou avant, saisie après, est acceptée et marquée **Antérieure au comptage ARR-nnn**, avec au chef « Cet écart a peut-être déjà été pris en compte ».
- CA-CAI-012.8 (pas de cumul) : La caisse montre l'écart de son **dernier** comptage ; les manques laissés au chef ne s'additionnent jamais d'un comptage à l'autre.
- CA-CAI-012.9 (doublon) : Deux appuis : un comptage ; un second comptage alors qu'un est Déclaré sur la même caisse est refusé (`COMPTAGE_EN_COURS`).
- CA-CAI-012.10 (montant, date) : Montant compté négatif ou à 3 décimales refusé ; la date est celle du serveur, non saisie.
- CA-CAI-012.11 (rôle) : Seul le titulaire déclare (sauf H-CAI-12) ; seuls Direction et Admin valident.
- CA-CAI-012.12 (grande liste) : L'historique des comptages se pagine et se filtre par période.
- CA-CAI-012.14 (remise pas encore envoyée) : Avant « Passer en gain », l'écran rappelle « Une remise notée sur un téléphone et pas encore envoyée peut expliquer ce surplus » ; la direction refuse et fait recompter après envoi (calcul §4, cas J). Une remise arrivée après le comptage validé porte « Antérieure au comptage ARR-nnn », visible du chef et de la direction.
- CA-CAI-012.13 (enveloppes mélangées) : Quand le manque d'une caisse égale le surplus d'une autre caisse du même chef, comptées le même jour, la direction voit « Vérifiez les enveloppes » ; elle peut refuser les deux, le chef remet l'argent à sa place et recompte (calcul §4, cas I).

### US-CAI-013 : Clôturer une caisse  ·  Indispensable  ·  Lot 1
En tant que directeur général, je veux clôturer la caisse d'un chef sur un chantier quand il part ou que le chantier s'achève, sans argent dans la nature.

**Critères d'acceptation**
- CA-CAI-013.1 (nominal) : Solde 0,00, aucune alimentation ou restitution À confirmer ou Contestée, aucune dépense Saisie ou À compléter, aucun comptage Déclaré : « Clôturer » : **Clôturée**, avec qui et quand. Les autres caisses du chef ne changent pas.
- CA-CAI-013.2 (impossible) : Sinon `CLOTURE_IMPOSSIBLE` avec la liste précise de ce qui bloque et le montant restant.
- CA-CAI-013.3 (définitif) : Une caisse clôturée est en lecture seule (`CAISSE_CLOTUREE`) ; on peut en ouvrir une nouvelle au même chef sur le même chantier.
- CA-CAI-013.4 (chef absent) : Compte désactivé ou chef injoignable : la direction enregistre une restitution « constatée par la direction » (motif), contrôle les dépenses restantes puis clôture ; à partir du lot 3, un comptage à sa place permet de passer un manque en perte. Tout est tracé à son nom.
- CA-CAI-013.5 (affectation, rôle, archivage) : Étant donné une caisse ouverte, quand l'Admin retire le chef de ce chantier, change son rôle ou archive le chantier, alors l'action est refusée (`CAISSE_OUVERTE_SUR_CHANTIER`) avec la liste des caisses à clôturer. La désactivation du compte reste possible ; la caisse reste ouverte et marquée « Titulaire désactivé ».
- CA-CAI-013.6 (doublon, rôle) : Deux appuis : une clôture. Le chef n'a pas le bouton.
- CA-CAI-013.7 (hors ligne, date, grande liste) : N/A : web ; date donnée par le serveur ; action sur une seule caisse.

### US-CAI-014 : Synthèse, export et impression  ·  Important  ·  Lot 3
En tant que directeur général, je veux le total des dépenses par chantier, catégorie, chef et période, et l'imprimer.

**Critères d'acceptation**
- CA-CAI-014.1 (synthèse) : Totaux « dépensé » (Saisie, À compléter, Approuvée), dont approuvé et à contrôler ; rejeté à part ; « sans reçu » (nombre et montant) ; regroupement par chef, chantier, caisse, catégorie. Les totaux se recoupent entre eux (calcul §6) et comprennent les caisses clôturées de la période.
- CA-CAI-014.2 (période) : Deux dates complètes ; période incomplète ou inversée : `DATE_INVALIDE`. Les totaux suivent la date de la dépense.
- CA-CAI-014.3 (export) : Excel et impression d'un relevé **par caisse** : chef, chantier, solde d'ouverture, lignes, solde de fin, emplacements de signature du chef et de la direction. Impression en français ou arabe.
- CA-CAI-014.4 (droits) : Le chef n'exporte que ses caisses ; mêmes refus que les écrans.
- CA-CAI-014.5 (grande liste) : 5 000 lignes exportées sans erreur.
- CA-CAI-014.6 (hors ligne, doublon) : N/A : web, lecture.

## Champs

### Caisse (ouverture)
| Champ | Obligatoire | Type / unité | Valeurs possibles | Valeur par défaut |
|---|---|---|---|---|
| Numéro | auto | `CAI-nnn` par chantier | | |
| Titulaire | oui | liste | chefs de chantier actifs | aucun |
| Chantier | oui, non modifiable ensuite | liste | chantiers actifs du chef sans caisse ouverte | préchoisi s'il n'y en a qu'un |
| Date d'ouverture | auto | date complète | | aujourd'hui |
| Montant initial | oui | DZD, > 0, 2 décimales | devient la première alimentation | vide |
| Seuil « solde bas » | non | DZD, ≥ 0 | | vide |
| Statut | auto | liste | Ouverte · Clôturée | Ouverte |

### Alimentation et restitution
| Champ | Obligatoire | Type / unité | Valeurs possibles | Valeur par défaut |
|---|---|---|---|---|
| Numéro | auto | `ALM-nnn`, `RET-nnn` par chantier | | « numéro en attente » |
| Caisse | oui | lien | caisses ouvertes | la caisse affichée ; alimentation sur mobile : aucune |
| Saisie par, saisie le | auto | utilisateur, date et heure | affiché au chef : « Remis par » | utilisateur connecté |
| Montant | oui | DZD, > 0 | restitution ≤ disponible de la caisse | vide (« Tout rendre » pour une restitution) |
| Date de remise | oui | date complète, non future | | aujourd'hui |
| Mode | oui | liste | Espèces · Chèque · Virement ou CCP | Espèces |
| Référence (n° de chèque…) | non | texte, 50 | | vide |
| Remarque | non | texte, 200 | | vide |
| Statut | auto | liste | À confirmer · Confirmée · Contestée · Annulée | À confirmer |
| Motif, montant reçu | selon transition | liste, remarque, DZD | voir stories | vide |

### Dépense
| Champ | Obligatoire | Type / unité | Valeurs possibles | Valeur par défaut |
|---|---|---|---|---|
| Numéro | auto | `DEC-nnn` par chantier | | « numéro en attente » |
| Caisse | oui | lien | mes caisses ouvertes | caisse du chantier courant (H-CAI-21) |
| Chantier | auto | celui de la caisse | jamais saisi | |
| Montant | oui | DZD, > 0, 2 décimales | | vide, clavier numérique ouvert |
| Catégorie | oui | liste | voir « Catégories » | aucune (sauf bouton « Avance ouvrier ») |
| Date de la dépense | oui | date complète, non future | pastilles ou calendrier | aujourd'hui |
| Personne payée | oui si catégorie « personne » | liste | personnes du chantier de la caisse | aucune |
| Bénéficiaire (texte) | non | texte, 100 | récents proposés | vide |
| Remarque | non (oui si Divers) | texte, 200 | | vide |
| Photos | oui, sinon motif | 0 à 5 images | | aucune |
| Motif « sans reçu » | oui si aucune photo | liste | voir CA-CAI-004.1 | aucun |
| Statut | auto | liste | Saisie · À compléter · Approuvée · Rejetée · Annulée | Saisie |
| Marques | auto | calculées | Dépassement · Gros montant · Doublon possible · Photo en attente · Antérieure au comptage | |
| Créée, modifiée, contrôlée par et le ; saisi le | auto | | | |

### Comptage de caisse (arrêté)
| Champ | Obligatoire | Type / unité | Valeurs possibles | Valeur par défaut |
|---|---|---|---|---|
| Numéro | auto | `ARR-nnn` par chantier | | |
| Caisse | oui | lien | caisse ouverte | la caisse affichée |
| Montant compté | oui | DZD, ≥ 0 | | vide |
| Montant attendu, écart | calculé | DZD, écart signé | | figés à la déclaration |
| Explication du chef | oui si écart | texte, 200 | | vide |
| Traitement de l'écart | oui si écart (direction) | liste | Passer en perte ou en gain · Laisser à la charge du chef | aucun (choix volontaire) |
| Statut | auto | liste | Déclaré · Validé · Refusé · Annulé | Déclaré |

### Catégories (liste commune, tenue par la direction ; désactivation, jamais de suppression)
| Catégorie | Personne obligatoire |
|---|---|
| Matériaux | non |
| Outillage et consommables (fil, clous, disques) | non |
| Transport et déchargement | non |
| Carburant | non |
| Location et réparation | non |
| Restauration | non |
| Journalier occasionnel | non (nom libre) |
| Avance ouvrier | **oui** |
| Paiement ouvrier ou sous-traitant | **oui** |
| Divers | non (remarque obligatoire) |

Champs d'une catégorie : nom français (obligatoire, unique), nom arabe, « personne obligatoire » (non par défaut), actif.

## Règles de calcul
Tous les calculs sont faits par le serveur, en DZD, 2 décimales. Cas recalculés ; ils seront reportés dans `calculs.md` après validation. Les règles 1 à 4 portent sur **une seule caisse**.

1. **Solde** = alimentations Confirmées − restitutions Confirmées − dépenses (Saisies + À compléter + Approuvées) + écarts de comptage « passés en perte ou en gain » (avec leur signe).
2. **Disponible** = solde − restitutions À confirmer.
3. **Solde provisoire** (téléphone) = dernier solde du serveur + effet des saisies en attente sur cette caisse (dépense : −montant ; correction : ancien − nouveau ; annulation : +montant ; confirmation d'alimentation : +montant). Une restitution en attente ne réduit que le disponible. « Mettre sur une autre caisse » : +montant sur l'une, −montant sur l'autre. Une alimentation en attente d'envoi sur le téléphone de la direction ne change aucun solde.
4. **Écart de comptage** = montant compté − montant attendu ; montant attendu = disponible à la déclaration. Négatif = manque, positif = surplus.
5. **Total d'un chef** = somme des soldes de ses caisses ouvertes, négatifs compris. **Total d'un chantier** = somme des soldes des caisses ouvertes de ce chantier.
6. **Avances d'une personne sur un mois** = somme des dépenses Saisies, À compléter et Approuvées des catégories « personne », toutes caisses.
7. **Dépensé** = Saisies + À compléter + Approuvées ; rejeté et annulé hors total.
- La marque **Dépassement** est posée si le solde de la caisse, juste après l'arrivée (ou la correction) de cette dépense sur le serveur, est inférieur à 0. D'autres opérations ne la changent pas.
- Le journal d'une caisse se classe par date d'opération puis ordre d'arrivée ; son dernier solde est égal au solde de la caisse.

### Caisses des exemples
| Repère | Caisse | Titulaire |
|---|---|---|
| K1 | `CH-ECO-UV18 / CAI-001` | `chef2.dev` |
| K2 | `CH-LOG-OL40 / CAI-001` | `chef2.dev` |
| K3 | `CH-ECO-UV18 / CAI-002` | `chef.dev` |

### §1 Vie des deux caisses de `chef2.dev`
| N° | Date | Caisse | Opération | Statut après | Montant | Solde K1 | Solde K2 |
|---|---|---|---|---|---|---|---|
| 1 | 23/11 | K1 | UV18 ALM-001 saisie | À confirmer | 200 000,00 | 0,00 | |
| 2 | 23/11 | K1 | UV18 ALM-001 | Confirmée | 200 000,00 | 200 000,00 | |
| 3 | 23/11 | K2 | OL40 ALM-001 saisie | À confirmer | 60 000,00 | 200 000,00 | 0,00 |
| 4 | 23/11 | K2 | OL40 ALM-001 | Confirmée | 60 000,00 | 200 000,00 | 60 000,00 |
| 5 | 24/11 | K1 | UV18 DEC-001, Matériaux, photo | Saisie | 45 000,00 | 155 000,00 | 60 000,00 |
| 6 | 25/11 | K1 | UV18 DEC-001 | Approuvée | 45 000,00 | 155 000,00 | 60 000,00 |
| 7 | 26/11 | K1 | UV18 DEC-002, Transport, photo | Saisie | 12 500,50 | 142 499,50 | 60 000,00 |
| 8 | 28/11 | K1 | UV18 DEC-003, Divers, sans reçu | Saisie | 8 000,00 | 134 499,50 | 60 000,00 |
| 9 | 28/11 | K1 | UV18 DEC-003 | À compléter | 8 000,00 | 134 499,50 | 60 000,00 |
| 10 | 29/11 | K1 | UV18 DEC-003 | Rejetée | 8 000,00 | **142 499,50** | 60 000,00 |
| 11 | 29/11 | K1 | UV18 ALM-002 saisie | À confirmer | 50 000,00 | 142 499,50 | 60 000,00 |
| 12 | 29/11 | K1 | UV18 ALM-002 | Confirmée | 50 000,00 | **192 499,50** | 60 000,00 |
| 13 | 30/11 | K2 | OL40 DEC-001, Transport et déchargement | Saisie | 3 750,25 | 192 499,50 | **56 249,75** |

Contrôle à la ligne 13 :
- K1 : 200 000,00 + 50 000,00 − (45 000,00 + 12 500,50) = **192 499,50**.
- K2 : 60 000,00 − 3 750,25 = **56 249,75**.
- Total de `chef2.dev` : 192 499,50 + 56 249,75 = **248 749,25** = 310 000,00 reçus − 61 250,75 dépensés.

### §2 Dépassement, confirmation tardive, arrivées simultanées
| Cas | Calcul | Résultat |
|---|---|---|
| K3 à 5 000,00, dépense 6 000,00 | 5 000 − 6 000 | **−1 000,00**, marque Dépassement |
| puis alimentation 20 000,00 à confirmer | inchangé | −1 000,00 |
| puis confirmée | −1 000 + 20 000 | **19 000,00**, la marque reste |
| Solde 1 000,00, alimentation 20 000,00 confirmée avant une dépense de 6 000,00 | 21 000 − 6 000 | 15 000,00, sans marque |
| Même cas, dépense avant la confirmation | 1 000 − 6 000 puis + 20 000 | −5 000,00 (marque), puis 15 000,00 |
| Solde 5 000,00, deux dépenses de 3 000,00 au même instant | 2 000,00 puis −1 000,00 | une seule marque |
| Deux caisses : 10 000,00 et 2 000,00 ; dépense de 3 000,00 sur la seconde | 2 000 − 3 000 | **−1 000,00** (marque) ; la première reste 10 000,00 ; total 9 000,00 |
| Dépense commune de 7 000,50 à la ligne 13 : 4 000,00 sur K1, 3 000,50 sur K2 | 192 499,50 − 4 000,00 ; 56 249,75 − 3 000,50 | K1 **188 499,50**, K2 **53 249,25** |
| Solde 100,00, trois dépenses de 33,33 | 100 − 99,99 | **0,01** |

### §2 bis Passer 20 000,00 de K1 à K2 (départ : ligne 13)
| Étape | K1 solde / disponible | K2 solde | Total du chef |
|---|---|---|---|
| UV18 RET-001 sur K1, à confirmer | 192 499,50 / 172 499,50 | 56 249,75 | 248 749,25 |
| Confirmée par la direction | 172 499,50 / 172 499,50 | 56 249,75 | 228 749,25 |
| OL40 ALM-002 sur K2, à confirmer | 172 499,50 / 172 499,50 | 56 249,75 | 228 749,25 |
| Confirmée par le chef | 172 499,50 / 172 499,50 | **76 249,75** | **248 749,25** |

### §2 ter Remise notée sans réseau par la direction (cas indépendant, caisse à 1 000,00)
| Heure | Événement | Solde sur le serveur | Le chef voit la remise ? |
|---|---|---|---|
| 10 h 00 | La direction remet 50 000,00 et les note sans réseau | 1 000,00 | non |
| 11 h 00 | Le chef dépense 6 000,00 ; la dépense part | **−5 000,00**, marque Dépassement | non |
| 12 h 00 | Le téléphone de la direction envoie la remise | −5 000,00 | pas avant sa synchronisation |
| 13 h 00 | Le chef synchronise | −5 000,00 | oui, à confirmer |
| 13 h 05 | « J'ai reçu » | 1 000,00 − 6 000,00 + 50 000,00 = **45 000,00** | confirmée ; la marque Dépassement reste |

### §3 Solde provisoire sans réseau
K1 : solde du serveur 142 499,50 (ligne 10) ; en attente : dépenses 3 200,00 et 750,00, confirmation d'ALM-002 de 50 000,00.

| Étape | Calcul | Provisoire |
|---|---|---|
| Deux dépenses | 142 499,50 − 3 200,00 − 750,00 | 138 549,50 |
| Confirmation | + 50 000,00 | **188 549,50** |
| Correction de DEC-002 de 12 500,50 à 12 000,50 | + 500,00 | **189 049,50** |
| Restitution de 10 000,00 en attente | disponible = 189 049,50 − 10 000,00 | disponible **179 049,50** |
| Dépense de 1 000,00 en attente sur K2 (60 000,00) | 60 000,00 − 1 000,00 | K2 **59 000,00**, K1 inchangée |
| Cette dépense mise sur K1 avant l'envoi | K1 : 189 049,50 − 1 000,00 | K1 **188 049,50**, K2 60 000,00 |

### §4 Comptage de K1 (départ : ligne 12, solde et disponible 192 499,50)
| Cas | Compté | Écart | Traitement | Solde après |
|---|---|---|---|---|
| A | 192 000,00 | −499,50 | Passer en perte | **192 000,00** |
| B | 192 000,00 | −499,50 | À la charge du chef | **192 499,50**, manque affiché 499,50 |
| C : les 8 000,00 rejetés ont vraiment été dépensés | 184 000,00 | −8 499,50 (8 000,00 + 499,50) | À la charge du chef | **192 499,50** : le chef doit toujours |
| C bis | 184 000,00 | −8 499,50 | Passer en perte | **184 000,00** : le rejet est effacé, rappel obligatoire |
| D : après déclaration du cas A, nouvelle dépense 2 000,00 (solde 190 499,50) puis validation en perte | 192 000,00 | −499,50 | Passer en perte | 190 499,50 − 499,50 = **190 000,00** |
| E : restitution 30 000,00 à confirmer (attendu 162 499,50) | 162 499,50 | 0,00 | Valider | 192 499,50, disponible 162 499,50 |
| F : surplus | 193 000,00 | +500,50 | Passer en gain | **193 000,00** |
| G : après A, dépense oubliée de 499,50 datée avant le comptage | | | marque « Antérieure au comptage » | **191 500,50** alors que le chef a 192 000,00 ; après rejet : 192 000,00 |
| H : deux comptages successifs, même manque laissé au chef | 192 000,00 deux fois | −499,50 | À la charge du chef | manque affiché **499,50**, jamais 999,00 |

**Cas I, enveloppes mélangées (ligne 13).**

| Caisse | Attendu | Compté | Écart |
|---|---|---|---|
| K1 | 192 499,50 | 189 499,50 | −3 000,00 |
| K2 | 56 249,75 | 59 249,75 | +3 000,00 |
| Total | 248 749,25 | 248 749,25 | 0,00 |

La direction refuse les deux, le chef remet 3 000,00 dans l'enveloppe de K1 et recompte : écarts 0,00, soldes inchangés.

**Cas J, remise de 50 000,00 pas encore envoyée par le téléphone de la direction (K1, ligne 12).**

| Chemin | Calcul | Solde |
|---|---|---|
| Comptage 242 499,50, attendu 192 499,50 | écart +50 000,00 | 192 499,50 |
| Erreur : passer en gain, puis la remise arrive et est confirmée | 242 499,50 + 50 000,00 | **292 499,50**, soit 50 000,00 de trop |
| Correct : refuser, envoyer, confirmer la remise | 192 499,50 + 50 000,00 | **242 499,50** |
| Puis recompter 242 499,50 | écart 0,00 | 242 499,50 |

### §4 bis Restitution et clôture de K1 (départ : cas A, solde 192 000,00, DEC-002 encore Saisie)
| Étape | Solde | Disponible | Résultat |
|---|---|---|---|
| Restitution de 30 000,00 à confirmer | 192 000,00 | 162 000,00 | |
| Confirmée | 162 000,00 | 162 000,00 | |
| Restitution de 162 000,00 à confirmer | 162 000,00 | 0,00 | |
| Confirmée | 0,00 | 0,00 | clôture refusée : DEC-002 à contrôler |
| Variante 1 : DEC-002 approuvée | 0,00 | 0,00 | **clôture acceptée** ; K2 reste ouverte |
| Variante 2 : DEC-002 rejetée | 12 500,50 | 12 500,50 | clôture refusée : restitution ou comptage |
| Variante 2 (lot 3) : comptage 0,00, écart −12 500,50 passé en perte | 0,00 | 0,00 | **clôture acceptée** |

### §5 Avances et paie (cas indépendant de §1 ; Rachid M., affecté ici aux deux chantiers, novembre 2026)
| Date | Caisse | Montant | Statut | Compte |
|---|---|---|---|---|
| 25/11 | K1 | 5 000,00 | Approuvée | oui |
| 28/11 | K1 | 2 000,00 | Annulée | non |
| 30/11 | K3 | 1 500,00 | Saisie | oui |
| 30/11 | K2 | 3 000,00 | Saisie | oui |

- Liste de la direction : 5 000,00 + 1 500,00 + 3 000,00 = **9 500,00** (UV18 6 500,00 ; OL40 3 000,00).
- Rappel à `chef2.dev` (K1 et K2) : **8 000,00**. Rappel à `chef.dev` (K3) : **1 500,00**.
- Paie : salaire du mois 40 000,00, sans absence, tâche ni prime ; retenue saisie à la main 9 500,00 ; net **30 500,00 DZD**.

### §6 Vue de la direction et synthèse (ligne 13 de §1, K3 à 5 000,00 sans dépense)
| Chef / caisse | Reçu | Dépensé | Solde | À contrôler | Rejeté |
|---|---|---|---|---|---|
| **`chef2.dev`** (2 caisses) | **310 000,00** | **61 250,75** | **248 749,25** | 2 : 16 250,75 | 8 000,00 |
| K1 École UV18 | 250 000,00 | 57 500,50 | 192 499,50 | 1 : 12 500,50 | 8 000,00 |
| K2 40 logements | 60 000,00 | 3 750,25 | 56 249,75 | 1 : 3 750,25 | 0,00 |
| **`chef.dev`** (K3) | **5 000,00** | **0,00** | **5 000,00** | 0 | 0,00 |
| **Total général** | **315 000,00** | **61 250,75** | **253 749,25** | 2 : 16 250,75 | 8 000,00 |

| Vue | Détail | Total |
|---|---|---|
| Solde par chantier | UV18 (K1 + K3) 197 499,50 + OL40 (K2) 56 249,75 | **253 749,25** |
| Dépensé par chantier | UV18 57 500,50 + OL40 3 750,25 | **61 250,75** |
| Dépensé par catégorie | Matériaux 45 000,00 + Transport et déchargement 16 250,75 | **61 250,75** |
| Dépensé par contrôle | Approuvé 45 000,00 + à contrôler 16 250,75 | **61 250,75** |

## Statuts et droits
| Objet | Transition | Qui | Motif | Hors ligne |
|---|---|---|---|---|
| Caisse | Ouverte → Clôturée | Direction | non | non |
| Alimentation | saisie → À confirmer | Direction | non | oui sur mobile (« En attente d'envoi » : état du téléphone, pas un statut) |
| Alimentation | À confirmer → Confirmée | titulaire | non | oui |
| Alimentation | À confirmer → Contestée | titulaire | **oui** | oui |
| Alimentation | À confirmer ou Contestée → Annulée | Direction | **oui** | non |
| Restitution | À confirmer → Confirmée ou Contestée | Direction | contestation : **oui** | non |
| Restitution | À confirmer ou Contestée → Annulée | titulaire | **oui** | oui |
| Dépense | Saisie → Approuvée | contrôleur | non | non |
| Dépense | Saisie → À compléter | contrôleur | **oui** | non |
| Dépense | À compléter → Saisie | titulaire (« Renvoyer ») | non | oui |
| Dépense | Saisie ou À compléter → Rejetée | contrôleur | **oui** | non |
| Dépense | À compléter → Approuvée | contrôleur | non | non |
| Dépense | Saisie ou À compléter → Annulée | titulaire | **oui** | oui |
| Dépense | Approuvée ou Rejetée → Saisie | contrôleur, caisse ouverte | **oui** | non |
| Comptage | Déclaré → Validé | Direction | **oui** si écart | non |
| Comptage | Déclaré → Refusé | Direction | **oui** | non |
| Comptage | Déclaré → Annulé | titulaire | **oui** | non |

« Direction » = Direction et Admin. « Contrôleur » = Direction, Admin, ou rôle auquel le contrôle est accordé (sur ses chantiers). Tout le reste : `TRANSITION_INTERDITE`. Les actions « constatées par la direction » suivent H-CAI-12. Chaque transition garde qui, quand, ancien et nouveau statut, motif. Rien n'est effacé.

## Hors ligne
| Sans réseau (mobile) | Réseau nécessaire |
|---|---|
| Choisir et changer de caisse | Ouvrir, contrôler, clôturer ; alimenter depuis le web |
| Direction : noter une alimentation, la corriger ou l'abandonner avant envoi ; consulter les caisses ouvertes et les remises déjà reçues | Direction : annuler une remise envoyée ; faire apparaître la remise chez le chef |
| Saisir, corriger, annuler, renvoyer une dépense ; la mettre sur une autre caisse ; photos | Confirmer une restitution |
| Confirmer ou contester une alimentation | Déclarer et valider un comptage |
| Créer ou annuler une restitution | Voir une photo déjà envoyée et non gardée sur le téléphone |
| Consulter soldes (provisoires), journaux, personnes et catégories | Recevoir les décisions de la direction et les nouvelles caisses |

## Écrans attendus (mobile / web)
| Écran | Plateforme | Action principale | Gestes / temps visé |
|---|---|---|---|
| Mes caisses (pastilles par chantier, solde, à confirmer, à compléter, journal) | mobile + web | + Dépense, Avance ouvrier, Rendre | 1 geste depuis l'accueil |
| Nouvelle dépense (chantier de la caisse en en-tête) | mobile + web | Photo du reçu / Sans reçu | 5 à 6 gestes, moins de 30 s |
| Alimenter (direction) | mobile + web | Choisir la caisse, montant, confirmer | 5 gestes, moins de 30 s |
| Remises de la direction (en attente d'envoi, à confirmer, confirmées, contestées) | mobile | Corriger ou abandonner avant envoi | 1 geste |
| Réception d'une alimentation | mobile + web | J'ai reçu / Contester | 2 gestes |
| Détail d'une dépense | mobile + web | Corriger, annuler, mettre sur une autre caisse, compléter | 1 geste |
| Caisses par chef (totaux, dépliage par chantier) | web | Ouvrir, Alimenter, Clôturer | lecture en 10 s |
| Fiche d'une caisse | web | Journal, comptages, export | lecture |
| À contrôler | web | Approuver | 1 geste |
| Avances par personne | web | Consulter par mois | lecture |
| Comptage d'une caisse | mobile (réseau) + web | Déclarer | moins de 30 s |
| Synthèse | web | Filtrer, exporter | lecture |
| Catégories | web | Créer, désactiver | une page |

Exemple « Mes caisses » :
- En haut, pastilles « UV18 · 192 499,50 » et « OL40 · 56 249,75 », total en petit.
- Chantier de la caisse choisie et solde en très grand.
- Alimentations à confirmer, puis deux gros boutons « + DÉPENSE » et « AVANCE OUVRIER » ; « Rendre » en bouton secondaire.

## Découpage en lots
| Lot | Contenu | Stories | Condition |
|---|---|---|---|
| 1 : la caisse et son contrôle (serveur et web) | Ouverture par chef et chantier, alimentation, dépense **avec photo**, personne payée, journal, vue par chef, contrôle, restitution, **clôture**, refus de retrait et d'archivage, liste des avances, droits | 001 à 010, 013 | La direction peut voir, contrôler et clôturer |
| 2 : le terrain (mobile) | Mes caisses, choix de la caisse, dépense et photo sans réseau, confirmation, restitution, **alimentation par la direction**, « À vérifier » | 002, 003, 004, 006, 007, 010, 011, 015 | **Pas d'essai avec de l'argent réel par les chefs avant ce lot** |
| 3 : arrêter les comptes | Comptage, avances sur la fiche de paie, synthèse, export, impression | 012, 014, 005.5 | Obligatoire avant la première fin de mois |
| Plus tard (Souhaitable) | Demande d'argent par le chef, dépense liée à une livraison, accord préalable au-delà d'un plafond, notifications, sous-caisse du chef d'équipe, transfert direct entre caisses | | |

Avant le lot 3, une caisse ne se clôture que si tout l'argent est justifié ou rendu : aucun passage en perte.
Le plan découpe le lot 1 en passes 1A et 1B ; seule la passe 1A est lancée (01/12/2026). L'alimentation depuis le mobile relève du lot 2.

## Revue du brouillon de plan (`docs/plans/caisse-chef-chantier.md`)
| N° | Point | Constat | Sévérité | Règle retenue |
|---|---|---|---|---|
| R-01 | RG-3, arrêté | Un manque validé corrige toujours le solde : un montant rejeté mais déjà dépensé disparaît sans décision | Bloquant | Choix « perte » ou « à la charge » (Q-CAI-04) |
| R-02 | Catégorie Main-d'œuvre, hors périmètre | Avance sans personne identifiée alors que la paie existe : risque de payer deux fois | Bloquant | Personne obligatoire, liste des avances (Q-CAI-03) |
| R-03 | RG-2, RG-3 | Argent rendu mais pas confirmé : toujours compté comme disponible, comptage faux | Majeur | « Disponible » (calcul 2) |
| R-04 | §7 | Le comptage n'a ni règle hors ligne ni condition (envois en attente, alimentation à confirmer, opérations entre déclaration et validation) | Majeur | US-CAI-012 |
| R-05 | Arrêté | Dépense oubliée saisie après un manque validé : déduite deux fois | Majeur | Marque « Antérieure au comptage » |
| R-06 | Statuts `DEC` | Rejet sans possibilité de fournir le reçu ; contrôle erroné impossible à corriger | Majeur | « À compléter », « Annuler le contrôle » |
| R-07 | §9 | Le lot 1 exige photo ou motif et « voir le reçu », mais les photos de reçus arrivent au lot 2 | Majeur | Photos dès le lot 1 |
| R-08 | RG-6, hors ligne | La photo part après la dépense : refuser à ce moment perdrait la saisie | Majeur | Marque « Photo en attente » |
| R-09 | RG-11, §9 | Chef parti : lui seul peut rendre l'argent ; clôture seulement au lot 3 | Majeur | H-CAI-12, clôture au lot 1 |
| R-10 | §8 mobile | La saisie décrite dépasse 6 gestes ; rien contre l'erreur centimes / dinars | Majeur | CA-CAI-003.2 et .3 |
| R-11 | §8 web | Le DG voit un solde ancien sans le savoir quand le chef est hors ligne | Mineur | Date de dernière opération reçue |
| R-12 | RG-5 | « Dépassement » non défini (ordre d'arrivée, alimentation pas encore confirmée) | Mineur | Définition et rappel CA-CAI-002.5 |
| R-13 | RG-8 | Erreur d'imputation : tout ressaisir, photo perdue | Mineur | « Mettre sur une autre caisse » |
| R-14 | §7 | Dépense refusée gardée mais sans issue alors que l'argent est sorti | Mineur | CA-CAI-011.2 |
| R-15 | RG-10 | Numérotation par caisse et `CAI` globale : écart à la règle « numérotation par chantier », devenu inutile | Mineur | Tout par chantier (H-CAI-14) |
| R-16 | Catégories | Manquent déchargement, consommables, réparation, journalier, avance | Mineur | Liste ci-dessus |
| R-17 | §3, cas chiffré | Calculs exacts (192 499,50 ; −499,50 ; 192 000,00 ; −1 000,00). Incomplet : état 134 499,50 absent, aucune restitution, clôture, hors ligne ni deuxième caisse ; le comptage à 192 000,00 suppose que les 8 000,00 rejetés sont dans la poche | Mineur | Cas §1 à §6 |
| R-18 | RG-4 | Arrondir un montant saisi le modifierait sans le dire | Suggestion | Refus au-delà de 2 décimales (H-CAI-10) |
| R-19 | RG-1, H-2, §4 à §10 | Le plan prévoit une caisse par chef, tous chantiers : contraire à la décision Q-CAI-02 | Bloquant | Une caisse par couple (chef, chantier) |

### À prévoir par l'architecte (à reporter dans le plan)
- Chantier porté par la caisse et non par le choix à la saisie ; une seule caisse ouverte par couple (chef, chantier).
- Numérotation `CAI`, `ALM`, `DEC`, `RET`, `ARR` par chantier.
- Droits : tout voir pour Direction et Admin ; contrôle délégable limité aux chantiers affectés.
- Refus nouveaux dans les fonctions existantes : retrait d'affectation, changement de rôle, archivage du chantier.
- Le téléphone d'un chef reçoit toutes ses caisses ; « Mettre sur une autre caisse » hors ligne, en tout ou rien.
- Lot 2 : alimentation créée hors ligne par Direction ou Admin, sans doublon au renvoi ; leur téléphone reçoit les caisses ouvertes et leurs alimentations, sans solde ; refus gardé dans « À vérifier » ; code `TITULAIRE_DESACTIVE` (web aussi) ; marques « Doublon possible » et « Antérieure au comptage » sur une alimentation.
- Statut de dépense « À compléter » ; annulation d'un contrôle ; statut de comptage « Annulé » ; traitement de l'écart.
- Personne payée liée à la liste des personnes ; liste des avances toutes caisses.
- Actions « constatées par la direction ».
- Codes en plus de ceux du plan : `CHEF_NON_AFFECTE`, `CAISSE_OUVERTE_SUR_CHANTIER`, `MONTANT_SUPERIEUR_AU_DISPONIBLE`, `COMPTAGE_EN_COURS`.
- Les mots à l'écran : « Saisie », « Approuvée », « Rejetée », « Annulée » (au féminin : une dépense).

## Messages et vocabulaire (arabe à faire relire)
| Français | Arabe | Français | Arabe |
|---|---|---|---|
| Caisse | الصندوق | Mes caisses | صناديقي |
| Solde | الرصيد | Total de mes caisses | مجموع صناديقي |
| Disponible | المبلغ المتاح | Provisoire | مؤقت |
| Alimentation | تموين الصندوق | J'ai reçu | استلمت المبلغ |
| Contester | اعتراض | Dépense | مصروف |
| Montant (en dinars) | المبلغ (بالدينار) | Bénéficiaire | المستفيد |
| Photo du reçu | صورة الوصل | Sans reçu | بدون وصل |
| Avance ouvrier | تسبيق للعامل | Rendre de l'argent | إرجاع المبلغ |
| Mettre sur une autre caisse | تحويل إلى صندوق آخر | Chantier | الورشة |
| Comptage de caisse | جرد الصندوق | Écart | الفارق |
| Dépassement | تجاوز الرصيد | Clôturer | إغلاق |
| Approuver | موافقة | Rejeter | رفض |
| À compléter | يحتاج إلى استكمال | À confirmer | بانتظار التأكيد |
| Matériaux | مواد | Outillage et consommables | أدوات ومستهلكات |
| Transport et déchargement | النقل والتفريغ | Carburant | الوقود |
| Location et réparation | الكراء والتصليح | Restauration | الإطعام |
| Journalier occasionnel | عامل مياوم | Divers | متنوعات |
| Alimenter | تموين | Remis par | سلّمه |
| En attente d'envoi | بانتظار الإرسال | Pas encore visible par le chef | لا يظهر بعد لرئيس الورشة |
| Envoyée : à confirmer par le chef | أُرسل: بانتظار تأكيد رئيس الورشة | À vérifier | للمراجعة |
| Ressaisir sur une autre caisse | إعادة الإدخال في صندوق آخر | Abandonner | التخلي |
| Pour annuler, utilisez le web | للإلغاء استعمل الموقع | Synchronisez pour voir les caisses | قم بالمزامنة لرؤية الصناديق |

| Code | Français | Arabe |
|---|---|---|
| `CAISSE_DEJA_OUVERTE` | Ce chef a déjà une caisse ouverte sur ce chantier. | لدى هذا المسؤول صندوق مفتوح في هذه الورشة. |
| `CHEF_NON_AFFECTE` | Ce chef n'est pas affecté à ce chantier. | رئيس الورشة غير معيَّن في هذه الورشة. |
| `CAISSE_OUVERTE_SUR_CHANTIER` | Clôturez d'abord la caisse ouverte sur ce chantier. | أغلق أولاً الصندوق المفتوح في هذه الورشة. |
| `CAISSE_CLOTUREE` | Cette caisse est clôturée. | هذا الصندوق مغلق. |
| `TITULAIRE_DESACTIVE` | Le compte de ce chef est désactivé : il ne peut pas recevoir d'argent. | حساب رئيس الورشة معطَّل: لا يمكنه استلام المبلغ. |
| `JUSTIFICATIF_OU_MOTIF_OBLIGATOIRE` | Ajoutez une photo ou un motif. | أضف صورة أو سبباً. |
| `AUTO_CONTROLE_INTERDIT` | Vous ne pouvez pas contrôler votre propre dépense. | لا يمكنك مراقبة مصروفك الخاص. |
| `CLOTURE_IMPOSSIBLE` | La caisse ne peut pas encore être clôturée. | لا يمكن إغلاق الصندوق بعد. |
| `MONTANT_SUPERIEUR_AU_DISPONIBLE` | Le montant dépasse le disponible de cette caisse. | المبلغ يتجاوز المبلغ المتاح في هذا الصندوق. |
| `COMPTAGE_EN_COURS` | Un comptage attend déjà la direction. | يوجد جرد بانتظار الإدارة. |

## Données de test (fictives)
- Date de référence : 01/12/2026. Chantiers `CH-ECO-UV18` et `CH-LOG-OL40` (`docs/metier/socle.md`).
- Nouveau compte `chef2.dev`, Karim Z. (fictif), ChefChantier, affecté aux deux chantiers : titulaire de K1 et K2 (§1).
- `chef.dev` (UV18 seulement) : titulaire de K3, ouverte le 30/11 avec `UV18 ALM-003` de 5 000,00 confirmée. `nonaffecte.dev` : sans caisse.
- `direction.dev` remet et contrôle ; `conducteur.dev`, `achats.dev`, `equipe.dev` : aucun accès par défaut.
- Bénéficiaires fictifs : Quincaillerie Lambda, Transporteur Kappa. Personne payée : Rachid M. (manœuvre fictif, §5).
- Jeu volumineux (120 caisses, 20 000 opérations) créé par les essais, pas chargé en démonstration.

### Cas négatifs
| Saisie | Résultat attendu |
|---|---|
| Montant vide, 0, −5 ou 100,005 | refusé sur le champ |
| Dépense datée 02/12/2026 le 01/12/2026, `../11/2026` ou 31/11/2026 | `DATE_INVALIDE` |
| Dépense le 02/12 à 00 h 30, heure d'Algérie, datée 02/12 | acceptée |
| Dépense sans photo ni motif | `JUSTIFICATIF_OU_MOTIF_OBLIGATOIRE` |
| « Avance ouvrier » sans personne | refusé |
| Seconde caisse pour `chef2.dev` sur UV18 | `CAISSE_DEJA_OUVERTE` |
| Caisse pour `chef.dev` sur OL40 | `CHEF_NON_AFFECTE` |
| `chef.dev` ouvre K1 (même chantier) ou K2, ou y saisit une dépense | « introuvable » |
| `chef2.dev` approuve sa dépense | `INTERDIT` |
| Modifier `UV18 DEC-001` (Approuvée) ou la mettre sur K2 | `TRANSITION_INTERDITE` |
| Restitution de 200 000,00 sur K1 (192 499,50 disponibles, 248 749,25 au total) | `MONTANT_SUPERIEUR_AU_DISPONIBLE` |
| Retirer `chef2.dev` de OL40, changer son rôle ou archiver OL40, K2 ouverte | `CAISSE_OUVERTE_SUR_CHANTIER` |
| `conducteur.dev`, contrôle accordé, retiré de OL40, ouvre K2 | « introuvable » |
| Même dépense envoyée deux fois | une seule, un seul numéro |
| `direction.dev` note 10 000,00 sur K3 sans réseau ; `chef.dev` synchronise avant l'envoi | rien chez le chef, solde 5 000,00 |
| Puis envoi, synchronisation de `chef.dev`, sans « J'ai reçu » | à confirmer, solde 5 000,00 ; après confirmation 15 000,00 |
| La même remise envoyée deux fois | une seule, un seul numéro |
| K3 clôturée avant l'envoi de la remise | `CAISSE_CLOTUREE`, gardée dans « À vérifier » |
| Remise vers un titulaire désactivé | `TITULAIRE_DESACTIVE` |
| Remise mobile de 0, ou datée du 02/12/2026 le 01/12/2026 | refusée sur le champ ; `DATE_INVALIDE` |
| `chef.dev` ou un contrôleur délégué force une alimentation | `INTERDIT` |

## Hors périmètre
- Comptabilité (journal comptable, comptes, TVA), rapprochement bancaire, caisse centrale de l'entreprise.
- Transfert direct entre deux caisses (H-CAI-19).
- Sur mobile pour la direction : ouvrir, annuler une remise envoyée, voir les soldes et dépenses, contrôler, clôturer.
- Ajout d'une personne depuis le mobile (D-CAI-06, à revoir après les essais).
- Retenue automatique sur la paie, paiement d'une fiche de paie depuis la caisse.
- Quantités et unités sur une dépense : aucune quantité structurée ; le matériau reçu se suit par la livraison.
- Billetage (nombre de billets par valeur), devises autres que le dinar.
- Demande d'alimentation par le chef, accord préalable, notifications, sous-caisses.

## Questions ouvertes (non bloquantes, à poser à un vrai chef et à la direction)
- [chef] Q-CAI-05 : combien de dépenses par jour, de quel montant, et quelle part sans reçu ?
- [chef] Q-CAI-06 : payez-vous de votre poche quand la caisse est vide ? Un remboursement à part est-il attendu ?
- [chef] Q-CAI-07 : la liste des catégories vous parle-t-elle ? Que manque-t-il ?
- [direction] Q-CAI-08 : à quelle fréquence compter les caisses (chaque semaine, fin de mois, à l'improviste) ?
- [direction] Q-CAI-09 : à partir de quel montant une dépense est-elle « grosse » ? Quel seuil de solde bas ?
- [direction] Q-CAI-10 : qui remet réellement les espèces (le DG, un caissier, un chauffeur) ? Faut-il noter ce porteur ?
- [comptable] Q-CAI-11 : plafond des paiements en espèces, valeur d'un reçu écrit à la main, pièces à garder et durée de conservation : à confirmer sur les textes en vigueur (Journal officiel, joradp.dz ; Direction générale des impôts).
- [arabophone du terrain] Q-CAI-12 : relire le vocabulaire arabe.
- [chef, direction] Q-CAI-13 : avec deux caisses, tenez-vous deux enveloppes ? Passez-vous souvent de l'argent de l'une à l'autre (H-CAI-19) ?
- [direction] Q-CAI-14 : avant d'alimenter depuis le téléphone, avez-vous besoin d'y voir le solde de la caisse (H-CAI-27) ?

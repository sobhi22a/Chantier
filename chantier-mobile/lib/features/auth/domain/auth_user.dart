import 'package:equatable/equatable.dart';

/// Permissions du serveur (catalogue `PermissionResources` du backend). L'interface n'affiche
/// que ce que le serveur autorise ; le serveur refuse de toute facon (CA-003).
abstract final class Permissions {
  // Chantiers, personnes affectees et types d'ouvrage (en ligne, memes droits que le web).
  static const String sitesCreate = 'Sites.Create';
  static const String sitesUpdate = 'Sites.Update';
  static const String sitesDelete = 'Sites.Delete';
  static const String siteMembersUpdate = 'SiteMembers.Update';
  static const String usersView = 'Users.View';
  static const String siteTypesCreate = 'SiteTypes.Create';
  static const String siteTypesUpdate = 'SiteTypes.Update';
  static const String siteTypesDelete = 'SiteTypes.Delete';

  // Catalogue (en ligne) : produits et fournisseurs.
  static const String productsView = 'Products.View';
  static const String productsCreate = 'Products.Create';
  static const String productsUpdate = 'Products.Update';
  static const String suppliersView = 'Suppliers.View';
  static const String suppliersCreate = 'Suppliers.Create';
  static const String suppliersUpdate = 'Suppliers.Update';

  static const String zonesCreate = 'Zones.Create';
  static const String zonesUpdate = 'Zones.Update';
  static const String zonesDelete = 'Zones.Delete';
  static const String roomTypesCreate = 'RoomTypes.Create';
  static const String contractAmountView = 'ContractAmount.View';

  // Equipe : ouvriers du chantier et travaux par zone (en ligne).
  static const String unitsUpdate = 'Units.Update';
  static const String tasksView = 'Tasks.View';
  static const String tasksCreate = 'Tasks.Create';
  static const String tasksUpdate = 'Tasks.Update';
  static const String tasksApprove = 'Tasks.Approve';
  static const String siteTiersView = 'SiteTiers.View';

  /// Pointage (ADR 0027) : saisie hors ligne.
  static const String attendanceUpdate = 'Attendance.Update';
  static const String siteTiersUpdate = 'SiteTiers.Update';
  static const String tiersView = 'Tiers.View';
  static const String tiersCreate = 'Tiers.Create';
  static const String tiersUpdate = 'Tiers.Update';

  // Demandes de materiaux (ADR 0012) : le serveur refuse de toute facon, l'interface masque.
  static const String requestsView = 'Requests.View';
  static const String requestsCreate = 'Requests.Create';
  static const String requestsUpdate = 'Requests.Update';
  static const String requestsUpdateAny = 'Requests.UpdateAny';
  static const String requestsApprove = 'Requests.Approve';
  static const String requestsCancel = 'Requests.Cancel';
  static const String requestsCancelAny = 'Requests.CancelAny';
  static const String requestsReceive = 'Requests.Receive';

  // Livraisons, photos des bons et contact fournisseur (ADR 0012, 0013).
  static const String deliveriesView = 'Deliveries.View';
  static const String deliveriesCreate = 'Deliveries.Create';
  static const String deliveriesUpdate = 'Deliveries.Update';
  static const String deliveriesAttach = 'Deliveries.Attach';
  static const String deliveryPhotosCreate = 'DeliveryPhotos.Create';
  static const String deliveryPhotosView = 'DeliveryPhotos.View';
  static const String supplierPhoneView = 'SupplierPhone.View';
  static const String ordersCreate = 'Orders.Create';
  static const String ordersUpdate = 'Orders.Update';
  static const String ordersCancel = 'Orders.Cancel';
  static const String pricesView = 'Prices.View';

  // Caisse du chef de chantier (ADR 0023, 0026) : le mobile n'agit que pour le titulaire.
  static const String cashBoxesUse = 'CashBoxes.Use';

  // Suivi des caisses par la direction, en ligne seulement.
  static const String cashBoxesViewAll = 'CashBoxes.ViewAll';
  static const String cashBoxesManage = 'CashBoxes.Manage';

  // Categories de depense : le chef les gere depuis « Nouvelle depense » (en ligne).
  static const String cashCategoriesUpdate = 'CashCategories.Update';
  static const String cashExpensesControl = 'CashExpenses.Control';
}

/// Utilisateur connecte, tel que memorise sur le telephone pour la session hors ligne.
///
/// Ne contient **jamais** de telephone ni de jeton : le telephone n'est renvoye qu'a son
/// titulaire par `GET /auth/me` et n'est pas conserve (CA-017.4).
class AuthUser extends Equatable {
  const AuthUser({
    required this.id,
    required this.userName,
    required this.fullName,
    required this.role,
    required this.language,
    required this.mustChangePassword,
    required this.permissions,
    required this.permissionsVersion,
  });

  factory AuthUser.fromJson(Map<String, Object?> json) => AuthUser(
    id: json['id']! as String,
    userName: json['userName']! as String,
    fullName: json['fullName']! as String,
    role: json['role']! as String,
    language: json['language']! as String,
    mustChangePassword: json['mustChangePassword']! as bool,
    permissions: List<String>.from(json['permissions']! as List),
    permissionsVersion: json['permissionsVersion']! as String,
  );

  final String id;
  final String userName;
  final String fullName;

  /// Nom stable du role (`ChefChantier`...) ; traduit par l'interface.
  final String role;

  /// `fr` ou `ar` : langue du compte.
  final String language;
  final bool mustChangePassword;
  final List<String> permissions;
  final String permissionsVersion;

  bool can(String permission) => permissions.contains(permission);

  /// Montant global du chantier : visible **seulement** du directeur general (role Direction),
  /// meme si le serveur l'envoie a d'autres roles.
  bool get canViewContractAmount =>
      role == 'Direction' && can(Permissions.contractAmountView);

  AuthUser copyWith({bool? mustChangePassword}) => AuthUser(
    id: id,
    userName: userName,
    fullName: fullName,
    role: role,
    language: language,
    mustChangePassword: mustChangePassword ?? this.mustChangePassword,
    permissions: permissions,
    permissionsVersion: permissionsVersion,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'userName': userName,
    'fullName': fullName,
    'role': role,
    'language': language,
    'mustChangePassword': mustChangePassword,
    'permissions': permissions,
    'permissionsVersion': permissionsVersion,
  };

  @override
  List<Object?> get props => [
    id,
    userName,
    fullName,
    role,
    language,
    mustChangePassword,
    permissions,
    permissionsVersion,
  ];

  /// Journaux : identifiant technique seulement, jamais le nom (CT-14).
  @override
  String toString() => 'AuthUser($id)';
}

/// Pourquoi l'utilisateur doit se (re)connecter.
enum SessionEnd {
  /// Jetons refuses ou session hors ligne trop ancienne (> 14 jours) : saisies conservees.
  expired,

  /// Compte desactive (`ACCES_RETIRE`) : donnees chantier effacees.
  accessRevoked,
}

/// Resultat de la restauration de session au demarrage.
class RestoredSession extends Equatable {
  const RestoredSession.signedIn(AuthUser this.user) : ended = null;

  const RestoredSession.signedOut([this.ended]) : user = null;

  final AuthUser? user;
  final SessionEnd? ended;

  @override
  List<Object?> get props => [user, ended];
}

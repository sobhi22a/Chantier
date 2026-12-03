import 'package:chantier_mobile/database/converters/date_only_text.dart';
import 'package:chantier_mobile/database/converters/decimal_text.dart';
import 'package:chantier_mobile/database/converters/string_list_text.dart';
import 'package:drift/drift.dart';

/// Depense d'une caisse (entite `cashExpense`, ADR 0023, 0026) : le titulaire seulement.
///
/// **Pas de cle etrangere vers `cash_boxes`** (meme convention que le reste de la caisse).
/// Une depense creee hors ligne existe d'abord ici avec `isPending = true`, `version = 0`,
/// `id = clientId`, `number = null` ; la synchronisation la remplace par la version du serveur
/// (meme `clientId`). Une correction, une annulation, un renvoi ou un changement de caisse
/// **encore en attente d'envoi** sont appliques directement a cette ligne (optimiste) : le
/// serveur reste juge, un `conflict` au retour remplace la ligne par son etat reel.
@DataClassName('CashExpenseRow')
@TableIndex(name: 'idx_cash_expenses_box', columns: {#cashBoxId})
class CashExpenses extends Table {
  TextColumn get id => text()();
  TextColumn get clientId => text().nullable()();
  DateTimeColumn get clientCreatedAt => dateTime().nullable()();
  TextColumn get cashBoxId => text()();
  TextColumn get siteId => text()();
  TextColumn get siteCode => text()();
  TextColumn get holderUserId => text()();
  TextColumn get holderName => text()();

  /// `DEC-003`... ; `null` tant que le serveur n'a pas donne le numero.
  TextColumn get number => text().nullable()();
  TextColumn get amount => text().map(const DecimalTextConverter())();
  TextColumn get date => text().map(const DateOnlyTextConverter())();
  TextColumn get categoryId => text()();
  TextColumn get categoryNameFr => text()();
  TextColumn get categoryNameAr => text().nullable()();
  TextColumn get tierId => text().nullable()();

  /// Nom de la personne payee (categorie « avec personne ») ou beneficiaire saisi.
  TextColumn get beneficiaryName => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get noProofReasonCode => text().nullable()();

  /// `Submitted`, `NeedsInfo`, `Approved`, `Rejected`, `Cancelled`.
  TextColumn get status => text()();

  TextColumn get reviewReasonCode => text().nullable()();
  TextColumn get reviewNote => text().nullable()();
  DateTimeColumn get reviewedAt => dateTime().nullable()();
  TextColumn get reviewedByName => text().nullable()();
  TextColumn get holderReply => text().nullable()();

  TextColumn get cancelReasonCode => text().nullable()();
  TextColumn get cancelNote => text().nullable()();
  DateTimeColumn get cancelledAt => dateTime().nullable()();
  TextColumn get cancelledByName => text().nullable()();

  /// « Mettre sur une autre caisse » : reference a l'autre depense, chacune facultative.
  TextColumn get movedToExpenseId => text().nullable()();
  TextColumn get movedToCashBoxId => text().nullable()();
  TextColumn get movedToSiteCode => text().nullable()();
  TextColumn get movedToNumber => text().nullable()();
  TextColumn get movedFromExpenseId => text().nullable()();
  TextColumn get movedFromCashBoxId => text().nullable()();
  TextColumn get movedFromSiteCode => text().nullable()();
  TextColumn get movedFromNumber => text().nullable()();

  IntColumn get photoCount => integer().withDefault(const Constant(0))();
  IntColumn get pendingPhotoCount => integer().withDefault(const Constant(0))();

  /// `Overdraft`, `LargeAmount`, `NoProof`, `PhotoPending`, `PossibleDuplicate`, `Old`.
  TextColumn get marks => text()
      .map(const StringListTextConverter())
      .withDefault(const Constant('[]'))();

  /// Version serveur (`rowversion`) : comparee **numeriquement** (ADR 0009). `0` = locale.
  IntColumn get version => integer()();
  BoolColumn get isPending => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get createdByName => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  TextColumn get updatedByName => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {cashBoxId, clientId},
  ];
}

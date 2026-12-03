import 'package:chantier_mobile/database/converters/decimal_text.dart';
import 'package:chantier_mobile/database/converters/string_list_text.dart';
import 'package:drift/drift.dart';

/// Caisse d'un chef sur un chantier (entite `cashBox`, ADR 0023, 0026).
///
/// **Pas de cle etrangere vers `sites`** : la direction reçoit des caisses de chantiers où elle
/// n'est pas affectee (le code et le nom du chantier sont donc portes par la ligne elle-meme,
/// jamais lus par une jointure). Jamais nettoyee comme orpheline.
///
/// * Titulaire (`CashBoxes.Use`) : forme **complete**, tous les montants presents.
/// * Direction (`CashBoxes.Manage`) : forme **reduite**, [balance] et les autres montants sont
///   `null` (aucun montant, contrat §7) ; seulement les caisses **ouvertes** ; pierre tombale a
///   la cloture.
@DataClassName('CashBoxRow')
class CashBoxes extends Table {
  TextColumn get id => text()();
  TextColumn get clientId => text().nullable()();
  TextColumn get number => text()();
  TextColumn get siteId => text()();
  TextColumn get siteCode => text()();
  TextColumn get siteName => text()();
  TextColumn get siteNameAr => text().nullable()();
  TextColumn get holderUserId => text()();
  TextColumn get holderName => text()();

  /// `Open`, `Closed`.
  TextColumn get status => text()();
  TextColumn get openedOn => text().nullable()();
  DateTimeColumn get closedAt => dateTime().nullable()();
  TextColumn get closedByName => text().nullable()();

  // --- Montants : presents pour le titulaire seulement (forme reduite = tous `null`) ---------
  TextColumn get lowBalanceThreshold =>
      text().nullable().map(const DecimalTextConverter())();
  TextColumn get balance =>
      text().nullable().map(const DecimalTextConverter())();
  TextColumn get available =>
      text().nullable().map(const DecimalTextConverter())();
  TextColumn get pendingFundingAmount =>
      text().nullable().map(const DecimalTextConverter())();
  TextColumn get pendingReturnAmount =>
      text().nullable().map(const DecimalTextConverter())();
  TextColumn get receivedAmount =>
      text().nullable().map(const DecimalTextConverter())();
  TextColumn get returnedAmount =>
      text().nullable().map(const DecimalTextConverter())();
  TextColumn get spentAmount =>
      text().nullable().map(const DecimalTextConverter())();
  IntColumn get toControlCount => integer().nullable()();
  TextColumn get toControlAmount =>
      text().nullable().map(const DecimalTextConverter())();
  TextColumn get rejectedAmount =>
      text().nullable().map(const DecimalTextConverter())();
  DateTimeColumn get lastHolderOperationAt => dateTime().nullable()();

  /// `Negative`, `Overdraft`, `LowBalance`, `PendingConfirmation`, `HolderDisabled` (titulaire
  /// seulement ; vide pour la direction).
  TextColumn get marks => text()
      .map(const StringListTextConverter())
      .withDefault(const Constant('[]'))();

  /// Version serveur (`rowversion`) : comparee **numeriquement** (ADR 0009).
  IntColumn get version => integer()();
  DateTimeColumn get createdAt => dateTime().nullable()();
  TextColumn get createdByName => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

import 'package:chantier_mobile/database/converters/date_only_text.dart';
import 'package:chantier_mobile/database/converters/decimal_text.dart';
import 'package:chantier_mobile/database/converters/string_list_text.dart';
import 'package:drift/drift.dart';

/// Remise d'argent entre la direction et un chef (entite `cashTransfer`, ADR 0023, 0026).
///
/// **Pas de cle etrangere vers `cash_boxes`** (meme raison que les caisses : la direction voit
/// des transferts de caisses de chantiers où elle n'est pas affectee). Une remise creee hors
/// ligne existe d'abord ici avec `isPending = true`, `version = 0`, `id = clientId` ; la
/// synchronisation la remplace par la version du serveur (meme `clientId`).
@DataClassName('CashTransferRow')
@TableIndex(name: 'idx_cash_transfers_box', columns: {#cashBoxId})
class CashTransfers extends Table {
  TextColumn get id => text()();
  TextColumn get clientId => text().nullable()();
  DateTimeColumn get clientCreatedAt => dateTime().nullable()();
  TextColumn get cashBoxId => text()();
  TextColumn get siteId => text()();
  TextColumn get siteCode => text()();

  /// `Funding` (la direction remet) ou `Return` (le chef rend).
  TextColumn get kind => text()();

  /// `ALM-002`... ; `null` tant que le serveur n'a pas donne le numero.
  TextColumn get number => text().nullable()();
  TextColumn get amount => text().map(const DecimalTextConverter())();
  TextColumn get date => text().map(const DateOnlyTextConverter())();

  /// `Cash`, `Cheque`, `BankTransfer`.
  TextColumn get paymentMode => text()();
  TextColumn get reference => text().nullable()();
  TextColumn get note => text().nullable()();

  /// `AwaitingConfirmation`, `Confirmed`, `Disputed`, `Cancelled`.
  TextColumn get status => text()();
  BoolColumn get observedByDirection =>
      boolean().withDefault(const Constant(false))();

  TextColumn get disputeReasonCode => text().nullable()();
  TextColumn get disputeNote => text().nullable()();
  TextColumn get disputeReceivedAmount =>
      text().nullable().map(const DecimalTextConverter())();
  DateTimeColumn get disputedAt => dateTime().nullable()();
  TextColumn get disputedByName => text().nullable()();

  DateTimeColumn get confirmedAt => dateTime().nullable()();
  TextColumn get confirmedByName => text().nullable()();

  TextColumn get cancelReasonCode => text().nullable()();
  TextColumn get cancelNote => text().nullable()();
  DateTimeColumn get cancelledAt => dateTime().nullable()();
  TextColumn get cancelledByName => text().nullable()();

  /// `PossibleDuplicate` au plus.
  TextColumn get marks => text()
      .map(const StringListTextConverter())
      .withDefault(const Constant('[]'))();

  /// Version serveur (`rowversion`) : comparee **numeriquement** (ADR 0009). `0` = locale.
  IntColumn get version => integer()();
  BoolColumn get isPending => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get createdByName => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {cashBoxId, clientId},
  ];
}

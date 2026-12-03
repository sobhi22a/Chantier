import 'package:drift/drift.dart';

/// Fichiers des justificatifs de depense en attente d'envoi : une ligne par fichier du dossier
/// prive de l'application (ADR 0025, generalisation de `pending_photo_files`). Comme la file
/// d'envoi, cette table n'a **aucune cle etrangere** et n'est **pas** videe a la deconnexion.
@DataClassName('PendingCashPhotoFileRow')
@TableIndex(name: 'idx_pending_cash_photo_files_owner', columns: {#ownerUserId})
class PendingCashPhotoFiles extends Table {
  /// `clientId` de la photo (cree a la prise, pas a l'envoi).
  TextColumn get clientId => text()();
  TextColumn get ownerUserId => text()();
  TextColumn get siteId => text()();

  /// Depense portee (identifiant serveur, ou `clientId` d'une depense en attente).
  TextColumn get expenseId => text()();
  TextColumn get cashBoxId => text()();

  /// Chemin **relatif** au dossier prive du proprietaire (`pending_cash_photos/<clientId>.jpg`).
  TextColumn get relativePath => text()();
  TextColumn get sha256 => text()();
  IntColumn get sizeBytes => integer()();
  TextColumn get contentType =>
      text().withDefault(const Constant('image/jpeg'))();
  DateTimeColumn get takenAt => dateTime()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastErrorCode => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {clientId};
}

import 'package:drift/drift.dart';

/// Metadonnees des justificatifs de depense (entite `cashPhoto`, ADR 0025, 0026). **Jamais les
/// octets** : l'image se charge a la demande, en ligne (`GET /cash-photos/{id}/content`).
///
/// Une photo prise hors ligne a d'abord ici `isPending = true`, `version = 0`, `id = clientId` ;
/// son fichier est dans `pending_cash_photo_files` jusqu'a la confirmation de l'envoi. **Jamais
/// la meme table que les photos de bon** (`delivery_photos`) : routes, droits et synchronisation
/// distincts (ADR 0025) ; une photo de depense n'expire jamais.
@DataClassName('CashPhotoRow')
@TableIndex(name: 'idx_cash_photos_expense', columns: {#expenseId})
class CashPhotos extends Table {
  TextColumn get id => text()();
  TextColumn get clientId => text().nullable()();
  TextColumn get expenseId => text()();
  TextColumn get cashBoxId => text()();
  TextColumn get siteId => text()();
  DateTimeColumn get takenAt => dateTime()();
  TextColumn get contentType =>
      text().withDefault(const Constant('image/jpeg'))();
  IntColumn get sizeBytes => integer().nullable()();

  /// `Pending` (binaire pas encore recu par le serveur) ou `Uploaded`.
  TextColumn get contentStatus =>
      text().withDefault(const Constant('Pending'))();
  IntColumn get version => integer()();
  BoolColumn get isPending => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {expenseId, clientId},
  ];
}

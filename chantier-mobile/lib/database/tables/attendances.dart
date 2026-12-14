import 'package:chantier_mobile/database/converters/date_only_text.dart';
import 'package:drift/drift.dart';

/// Pointage (entite `attendance`, ADR 0027) : une personne **absente, a la demi-journee ou en
/// retard** a une date. Aucune ligne = presente. Le telephone ne garde que le mois en cours et le
/// precedent ; il ne contient ni salaire, ni telephone.
@DataClassName('AttendanceEntryRow')
@TableIndex(name: 'idx_attendances_date', columns: {#date})
class Attendances extends Table {
  TextColumn get id => text()();

  /// Ouvrier (`SiteTier.tierId`) ou compte de l'application (`userId`) : meme identifiant au serveur.
  TextColumn get tierId => text()();
  TextColumn get date => text().map(const DateOnlyTextConverter())();

  /// `Absent`, `HalfDay` ou `Late`.
  TextColumn get type => text()();
  TextColumn get note => text().nullable()();
  TextColumn get recordedByName => text().nullable()();

  /// Version serveur (`rowversion`) : comparee **numeriquement** (ADR 0009).
  IntColumn get version => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {tierId, date},
  ];
}

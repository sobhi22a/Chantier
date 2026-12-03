import 'package:drift/drift.dart';

/// Catalogue des categories de depense de caisse (entite globale `cashCategory`, ADR 0026).
/// Jamais supprimee (desactivee) : aucune pierre tombale.
@DataClassName('CashCategoryRow')
class CashCategories extends Table {
  TextColumn get id => text()();
  TextColumn get nameFr => text()();
  TextColumn get nameAr => text().nullable()();

  /// Une personne payee (ouvrier, sous-traitant) est obligatoire pour cette categorie.
  BoolColumn get requiresPerson =>
      boolean().withDefault(const Constant(false))();

  /// Une remarque est obligatoire pour cette categorie (« Divers »).
  BoolColumn get requiresNote => boolean().withDefault(const Constant(false))();

  /// `WorkerAdvance`... : code stable, facultatif.
  TextColumn get systemCode => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  /// Version serveur (`rowversion`) : comparee **numeriquement** (ADR 0009).
  IntColumn get version => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

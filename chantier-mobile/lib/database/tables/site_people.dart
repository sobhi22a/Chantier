import 'package:drift/drift.dart';

/// Personnes affectees aux chantiers du titulaire (entite `sitePerson`, ADR 0026) : aide a choisir
/// qui est paye hors ligne. Nom et metiers seulement (jamais telephone ni tarif, ADR 0008).
///
/// **Pas de cle etrangere vers `sites`** (comme les tables de caisse) : une personne peut rester
/// connue le temps d'envoyer une avance en attente meme si le chantier est retire ensuite.
/// `id` = identifiant de l'affectation (`SiteTier.Id`, ADR 0026) : un retrait produit une pierre
/// tombale sur cet identifiant, jamais sur `tierId`.
@DataClassName('SitePersonRow')
@TableIndex(name: 'idx_site_people_site', columns: {#siteId})
class SitePeople extends Table {
  TextColumn get id => text()();
  TextColumn get siteId => text()();
  TextColumn get tierId => text()();
  TextColumn get fullName => text()();

  /// Metiers, francais, separes par une virgule (« Maçon, Coffreur ») : affichage seulement.
  TextColumn get tradeNamesFr => text().withDefault(const Constant(''))();
  TextColumn get tradeNamesAr => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  /// Version serveur (`rowversion`) : comparee **numeriquement** (ADR 0009).
  IntColumn get version => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {siteId, tierId},
  ];
}

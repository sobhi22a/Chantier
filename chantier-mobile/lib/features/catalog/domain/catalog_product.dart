import 'package:equatable/equatable.dart';

/// Categories de produit du contrat (`ProductCategory`).
const List<String> productCategories = [
  'Binders',
  'Steel',
  'Masonry',
  'Aggregates',
  'Admixtures',
  'FinishingWorks',
  'Other',
];

/// Unites de mesure du contrat (`MeasureUnit`).
const List<String> measureUnitCodes = [
  'u',
  'ml',
  'm2',
  'm3',
  'kg',
  't',
  'sac',
  'l',
  'h',
  'j',
  'pj',
  'ft',
];

const int productNameMaxLength = 150;

/// Unites qui se convertissent entre elles avec la masse du sac : un seul prix pour toutes.
const List<String> massUnits = ['sac', 'kg', 't'];

bool isMassUnit(String unit) => massUnits.contains(unit);

/// Unites qui demandent un prix : l'unite par defaut, puis une unite par groupe sans conversion
/// avec elle ; les unites deja chiffrees ([priced]) sont gardees de preference. Miroir de la regle
/// du serveur, qui reste juge.
List<String> priceUnits(
  List<String> allowedUnits,
  String defaultUnit, [
  List<String> priced = const [],
]) {
  final chosen = <String>[];
  final candidates = [
    if (defaultUnit.isNotEmpty) defaultUnit,
    ...allowedUnits.where(priced.contains),
    ...allowedUnits,
  ];
  for (final unit in candidates) {
    final covered = chosen.any(
      (other) => other == unit || (isMassUnit(unit) && isMassUnit(other)),
    );
    if (allowedUnits.contains(unit) && !covered) chosen.add(unit);
  }
  return chosen;
}

/// Masse de sac saisie (virgule ou point) : strictement positive, trois decimales au plus.
/// `null` sinon.
double? parseBagMass(String text) {
  final compact = text.replaceAll(RegExp(r'[\s\u00A0]'), '');
  if (!RegExp(r'^\d+([.,]\d{1,3})?$').hasMatch(compact)) return null;
  final value = double.parse(compact.replaceAll(',', '.'));
  return value > 0 ? value : null;
}

/// Telephone algerien : 05, 06 ou 07 suivi de 8 chiffres, espaces facultatifs (le serveur juge).
final RegExp supplierPhonePattern = RegExp(r'^0[5-7](?:\s?\d){8}$');

/// Produit du catalogue tel que le serveur le rend (lu en ligne). Les prix n'existent qu'avec
/// `Prices.View`.
class CatalogProduct extends Equatable {
  const CatalogProduct({
    required this.id,
    required this.nameFr,
    required this.category,
    required this.allowedUnits,
    required this.defaultUnit,
    required this.isActive,
    required this.version,
    this.nameAr,
    this.bagMassKg,
    this.unitPrices = const {},
    this.updatedByName,
  });

  factory CatalogProduct.fromJson(Map<String, Object?> json) => CatalogProduct(
    id: json['id']! as String,
    nameFr: json['nameFr']! as String,
    nameAr: json['nameAr'] as String?,
    category: json['category']! as String,
    allowedUnits: [
      for (final unit in json['allowedUnits']! as List<Object?>)
        unit! as String,
    ],
    defaultUnit: json['defaultUnit']! as String,
    bagMassKg: (json['bagMassKg'] as num?)?.toDouble(),
    isActive: json['isActive']! as bool,
    version: json['version']! as String,
    updatedByName: json['updatedByName'] as String?,
    unitPrices: {
      for (final price in (json['unitPrices'] as List<Object?>? ?? const []))
        (price! as Map)['unit'] as String: ((price)['price']! as num)
            .toDouble(),
    },
  );

  final String id;
  final String nameFr;
  final String? nameAr;
  final String category;
  final List<String> allowedUnits;
  final String defaultUnit;
  final double? bagMassKg;
  final bool isActive;
  final String version;
  final String? updatedByName;

  /// Prix par unite ; vide sans `Prices.View`.
  final Map<String, double> unitPrices;

  String name(String languageCode) =>
      languageCode == 'ar' && (nameAr ?? '').trim().isNotEmpty
      ? nameAr!
      : nameFr;

  @override
  List<Object?> get props => [
    id,
    nameFr,
    nameAr,
    category,
    allowedUnits,
    defaultUnit,
    bagMassKg,
    isActive,
    version,
    unitPrices,
  ];
}

/// Page de produits.
class CatalogProductPage {
  const CatalogProductPage({required this.items, required this.totalCount});

  final List<CatalogProduct> items;
  final int totalCount;
}

/// Saisie d'un produit (creation ou modification) : prix par unite deja valides.
class ProductInput {
  const ProductInput({
    required this.nameFr,
    required this.category,
    required this.allowedUnits,
    required this.defaultUnit,
    required this.unitPrices,
    this.nameAr,
    this.bagMassKg,
  });

  final String nameFr;
  final String? nameAr;
  final String category;
  final List<String> allowedUnits;
  final String defaultUnit;
  final double? bagMassKg;
  final Map<String, double> unitPrices;
}

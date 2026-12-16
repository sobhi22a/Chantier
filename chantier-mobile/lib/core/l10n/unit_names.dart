import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Unite de mesure telle que le serveur la tient : code stable (`m2`, `t`...), noms et symboles
/// affiches, etat. Seuls les libelles se modifient ; les codes et conversions restent ceux du contrat.
class UnitName {
  const UnitName({
    required this.id,
    required this.code,
    required this.nameFr,
    required this.symbolFr,
    required this.version,
    this.nameAr,
    this.symbolAr,
    this.isActive = true,
  });

  factory UnitName.fromJson(Map<String, Object?> json) => UnitName(
    id: json['id']! as String,
    code: json['code']! as String,
    nameFr: json['nameFr']! as String,
    nameAr: json['nameAr'] as String?,
    symbolFr: json['symbolFr']! as String,
    symbolAr: json['symbolAr'] as String?,
    isActive: json['isActive'] as bool? ?? true,
    version: json['version']! as String,
  );

  final String id;
  final String code;
  final String nameFr;
  final String? nameAr;
  final String symbolFr;
  final String? symbolAr;
  final bool isActive;
  final String version;

  /// Nom dans la langue de l'interface (arabe s'il existe).
  String name(String languageCode) => _pick(languageCode, nameFr, nameAr);

  /// Symbole a cote d'une quantite, dans la langue de l'interface.
  String symbol(String languageCode) => _pick(languageCode, symbolFr, symbolAr);

  static String _pick(String languageCode, String fr, String? ar) =>
      languageCode == 'ar' && ar != null && ar.isNotEmpty ? ar : fr;

  Map<String, Object?> toJson() => {
    'id': id,
    'code': code,
    'nameFr': nameFr,
    'nameAr': nameAr,
    'symbolFr': symbolFr,
    'symbolAr': symbolAr,
    'isActive': isActive,
    'version': version,
  };
}

/// Libelles des unites lus du serveur et memorises sur le telephone (disponibles hors ligne). Tant
/// que le serveur n'a rien donne, les ecrans gardent les libelles de l'application.
abstract final class UnitNames {
  static const String _prefsKey = 'units';

  static Map<String, UnitName> _all = const {};
  static SharedPreferences? _prefs;

  static void attach(SharedPreferences prefs) {
    _prefs = prefs;
    final json = prefs.getString(_prefsKey);
    if (json == null) return;
    try {
      _all = {
        for (final item in jsonDecode(json) as List<Object?>)
          (item! as Map<String, Object?>)['code']! as String: UnitName.fromJson(
            item as Map<String, Object?>,
          ),
      };
    } on Object {
      _all = const {};
    }
  }

  static void replace(Iterable<UnitName> units) {
    _all = {for (final unit in units) unit.code: unit};
    unawaited(
      _prefs?.setString(
        _prefsKey,
        jsonEncode([for (final unit in _all.values) unit.toJson()]),
      ),
    );
  }

  /// Symbole du serveur pour [code], ou `null` s'il ne l'a pas encore donne.
  static String? symbol(String languageCode, String code) =>
      _all[code]?.symbol(languageCode);

  /// Une unite desactivee n'est plus proposee a la saisie (inconnue : proposee).
  static bool isActive(String code) => _all[code]?.isActive ?? true;
}

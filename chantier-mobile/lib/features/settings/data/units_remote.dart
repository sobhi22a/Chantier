import 'package:chantier_mobile/core/api/api_clients.dart';
import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/l10n/unit_names.dart';

/// Unites de mesure du serveur, **en ligne seulement** : liste (tous les roles), modification des
/// noms et symboles, activation (`Units.Update`). Toute methode leve une `ApiException` typee.
abstract interface class UnitsRemote {
  /// Unites dans l'ordre du contrat ; les desactivees seulement si [includeInactive].
  Future<List<UnitName>> list({bool includeInactive = false});

  /// Renomme [unit] (`version` : 409 `CONFLIT_VERSION`, 422 `UNITE_EXISTANTE`).
  Future<UnitName> update(
    UnitName unit, {
    required String nameFr,
    required String symbolFr,
    String? nameAr,
    String? symbolAr,
  });

  Future<UnitName> setActive(UnitName unit, {required bool active});

  /// Lit les unites et les memorise pour tous les ecrans ; sans reseau, la liste memorisee reste.
  Future<void> refreshNames();
}

class UnitsRemoteSource implements UnitsRemote {
  UnitsRemoteSource(this._clients);

  final ApiClients _clients;

  static UnitName _from(UnitResponse unit) => UnitName(
    id: unit.id,
    code: unit.code,
    nameFr: unit.nameFr,
    nameAr: unit.nameAr,
    symbolFr: unit.symbolFr,
    symbolAr: unit.symbolAr,
    isActive: unit.isActive,
    version: unit.version,
  );

  static String? _blankToNull(String? value) {
    final text = value?.trim();
    return text == null || text.isEmpty ? null : text;
  }

  @override
  Future<List<UnitName>> list({bool includeInactive = false}) async => [
    for (final unit in (await ApiClients.guard(
      () => _clients.units.unitsList(includeInactive: includeInactive),
    )).items)
      _from(unit),
  ];

  @override
  Future<UnitName> update(
    UnitName unit, {
    required String nameFr,
    required String symbolFr,
    String? nameAr,
    String? symbolAr,
  }) async => _from(
    await ApiClients.guard(
      () => _clients.units.unitsUpdate(
        unitId: unit.id,
        body: UpdateUnitRequest(
          version: unit.version,
          nameFr: nameFr.trim(),
          nameAr: _blankToNull(nameAr),
          symbolFr: symbolFr.trim(),
          symbolAr: _blankToNull(symbolAr),
        ),
      ),
    ),
  );

  @override
  Future<UnitName> setActive(UnitName unit, {required bool active}) async =>
      _from(
        await ApiClients.guard(
          () => active
              ? _clients.units.unitsActivate(unitId: unit.id)
              : _clients.units.unitsDeactivate(unitId: unit.id),
        ),
      );

  @override
  Future<void> refreshNames() async {
    UnitNames.replace(await list(includeInactive: true));
  }
}

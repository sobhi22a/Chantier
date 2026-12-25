import 'package:chantier_mobile/core/api/api_clients.dart';
import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/cash/data/cash_sync_decoder.dart';

/// Gestion des categories de depense depuis « Nouvelle depense » (`CashCategories.Update`),
/// **en ligne seulement** : ajout, modification, desactivation (« supprimer » = desactiver, des
/// depenses la referencent). Chaque methode renvoie la categorie telle que le serveur l'a
/// enregistree et leve une `ApiException` typee.
abstract interface class CashCategoriesRemote {
  Future<CashCategoryRow> create({
    required String nameFr,
    required bool requiresPerson,
    required bool requiresNote,
    String? nameAr,
  });

  /// [current] porte la version lue : une version perimee donne un conflit.
  Future<CashCategoryRow> update(
    CashCategoryRow current, {
    required String nameFr,
    required bool requiresPerson,
    required bool requiresNote,
    String? nameAr,
  });

  Future<CashCategoryRow> setActive(String categoryId, {required bool active});
}

class CashCategoriesRemoteSource implements CashCategoriesRemote {
  CashCategoriesRemoteSource(this._clients);

  final ApiClients _clients;

  static CashCategoryRow _row(CashCategoryResponse response) =>
      cashCategoryRowFromJson(response.toJson(), int.parse(response.version));

  static String? _optional(String? text) {
    final trimmed = text?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  Future<CashCategoryRow> create({
    required String nameFr,
    required bool requiresPerson,
    required bool requiresNote,
    String? nameAr,
  }) async => _row(
    await ApiClients.guard(
      () => _clients.cashCategories.cashCategoriesCreate(
        body: CreateCashCategoryRequest(
          nameFr: nameFr.trim(),
          nameAr: _optional(nameAr),
          requiresPerson: requiresPerson,
          requiresNote: requiresNote,
        ),
      ),
    ),
  );

  @override
  Future<CashCategoryRow> update(
    CashCategoryRow current, {
    required String nameFr,
    required bool requiresPerson,
    required bool requiresNote,
    String? nameAr,
  }) async => _row(
    await ApiClients.guard(
      () => _clients.cashCategories.cashCategoriesUpdate(
        categoryId: current.id,
        body: UpdateCashCategoryRequest(
          version: '${current.version}',
          nameFr: nameFr.trim(),
          nameAr: _optional(nameAr),
          requiresPerson: requiresPerson,
          requiresNote: requiresNote,
        ),
      ),
    ),
  );

  @override
  Future<CashCategoryRow> setActive(
    String categoryId, {
    required bool active,
  }) async => _row(
    await ApiClients.guard(
      () => active
          ? _clients.cashCategories.cashCategoriesActivate(
              categoryId: categoryId,
            )
          : _clients.cashCategories.cashCategoriesDeactivate(
              categoryId: categoryId,
            ),
    ),
  );
}

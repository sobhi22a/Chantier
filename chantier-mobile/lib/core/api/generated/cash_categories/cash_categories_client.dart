// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/cash_category_response.dart';
import '../models/create_cash_category_request.dart';
import '../models/items_response_of_cash_category_response.dart';
import '../models/update_cash_category_request.dart';

part 'cash_categories_client.g.dart';

@RestApi()
abstract class CashCategoriesClient {
  factory CashCategoriesClient(Dio dio, {String? baseUrl}) =
      _CashCategoriesClient;

  /// Liste des catégories, dans l'ordre d'affichage.
  ///
  /// [includeInactive] - Ajouter les catégories désactivées.
  @GET('/api/v1/cash-categories')
  Future<ItemsResponseOfCashCategoryResponse> cashCategoriesList({
    @Query('includeInactive') bool? includeInactive = false,
  });

  /// Ajouter une catégorie (à la suite des autres). 422 `CATEGORIE_EXISTANTE`.
  @POST('/api/v1/cash-categories')
  Future<CashCategoryResponse> cashCategoriesCreate({
    @Body() required CreateCashCategoryRequest body,
  });

  /// Modifier une catégorie : noms, personne ou remarque obligatoires, rang. Les dépenses déjà saisies gardent leur catégorie.
  /// 409 `CONFLIT_VERSION`, 422 `CATEGORIE_EXISTANTE` ou `CATEGORIE_SYSTEME` (« Avance ouvrier » exige toujours une personne).
  @PUT('/api/v1/cash-categories/{categoryId}')
  Future<CashCategoryResponse> cashCategoriesUpdate({
    @Path('categoryId') required String categoryId,
    @Body() required UpdateCashCategoryRequest body,
  });

  /// Remettre une catégorie désactivée à la saisie. Idempotent.
  @POST('/api/v1/cash-categories/{categoryId}/activate')
  Future<CashCategoryResponse> cashCategoriesActivate({
    @Path('categoryId') required String categoryId,
  });

  /// « Supprimer » une catégorie : elle n'est plus proposée à la saisie, les dépenses déjà saisies la gardent (jamais de suppression réelle).
  /// 422 `CATEGORIE_SYSTEME` pour « Avance ouvrier ». Idempotent.
  @POST('/api/v1/cash-categories/{categoryId}/deactivate')
  Future<CashCategoryResponse> cashCategoriesDeactivate({
    @Path('categoryId') required String categoryId,
  });
}

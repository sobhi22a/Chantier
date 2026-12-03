// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/items_response_of_cash_category_response.dart';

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
}

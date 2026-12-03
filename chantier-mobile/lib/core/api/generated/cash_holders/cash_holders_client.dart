// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/cash_holders_response.dart';

part 'cash_holders_client.g.dart';

@RestApi()
abstract class CashHoldersClient {
  factory CashHoldersClient(Dio dio, {String? baseUrl}) = _CashHoldersClient;

  /// Une ligne par chef avec ses totaux (soldes négatifs compris) et le détail par caisse ; total général sur tout le filtre. Demande.
  /// `CashBoxes.ViewAll` ou `CashExpenses.Control` ; seules les caisses visibles comptent. Les dépenses saisies sans réseau apparaissent à.
  /// leur arrivée.
  ///
  /// [siteId] - Caisses d'un chantier.
  ///
  /// [includeClosed] - Ajouter les caisses clôturées.
  ///
  /// [sort] - `holderName` (défaut) ou `-balance`.
  ///
  /// [page] - Numéro de page, à partir de 1.
  ///
  /// [pageSize] - Taille de page (1 à 200).
  @GET('/api/v1/cash-holders')
  Future<CashHoldersResponse> cashHoldersList({
    @Query('includeClosed') bool? includeClosed = false,
    @Query('page') int? page = 1,
    @Query('pageSize') int? pageSize = 50,
    @Query('siteId') String? siteId,
    @Query('sort') String? sort,
  });
}

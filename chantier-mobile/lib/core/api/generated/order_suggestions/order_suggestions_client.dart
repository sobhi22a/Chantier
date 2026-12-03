// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/last_supplier_response.dart';
import '../models/order_preview_request.dart';
import '../models/order_preview_response.dart';

part 'order_suggestions_client.g.dart';

@RestApi()
abstract class OrderSuggestionsClient {
  factory OrderSuggestionsClient(Dio dio, {String? baseUrl}) =
      _OrderSuggestionsClient;

  /// Aperçu d'une commande : prix de la fiche (ou prix saisi), montant de chaque demande et total, calculés par le serveur ; motif des demandes.
  /// qui ne peuvent pas être commandées. Rien n'est écrit : le POST sert seulement à porter les prix saisis. Les montants suivent `Prices.View`.
  @POST('/api/v1/order-suggestions/prices')
  Future<OrderPreviewResponse> orderSuggestionsPrices({
    @Body() required OrderPreviewRequest body,
  });

  /// Dernier fournisseur actif chez qui chaque produit a été commandé ; un produit jamais commandé n'apparaît pas. Aucun prix.
  ///
  /// [productId] - Produits du catalogue (50 au plus), paramètre répété.
  @GET('/api/v1/order-suggestions/suppliers')
  Future<List<LastSupplierResponse>> orderSuggestionsLastSuppliers({
    @Query('productId') List<String>? productId,
  });
}

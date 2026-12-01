// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/create_purchase_order_request.dart';
import '../models/purchase_order_detail_response.dart';
import '../models/purchase_order_response.dart';

part 'purchase_orders_client.g.dart';

@RestApi()
abstract class PurchaseOrdersClient {
  factory PurchaseOrdersClient(Dio dio, {String? baseUrl}) =
      _PurchaseOrdersClient;

  /// Commander plusieurs demandes validées sous un seul bon. Le numéro `BC-nnn` est attribué par le serveur, unique dans le chantier.
  /// Tout ou rien : si une demande ne peut pas être commandée, 422 et `errors` liste chaque demande refusée avec son code.
  /// Un même `clientId` renvoyé donne 200 et le même bon.
  @POST('/api/v1/sites/{siteId}/purchase-orders')
  Future<PurchaseOrderResponse> purchaseOrdersCreate({
    @Path('siteId') required String siteId,
    @Body() required CreatePurchaseOrderRequest body,
  });

  /// Bon de commande complet : fournisseur, chantier et demandes commandées, pour l'imprimer ou saisir les livraisons. Le téléphone du fournisseur.
  /// et les prix suivent les droits `SupplierPhone.View` et `Prices.View`.
  @GET('/api/v1/sites/{siteId}/purchase-orders/{purchaseOrderId}')
  Future<PurchaseOrderDetailResponse> purchaseOrdersGet({
    @Path('siteId') required String siteId,
    @Path('purchaseOrderId') required String purchaseOrderId,
  });
}

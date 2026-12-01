// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'purchase_order_line_response.dart';

part 'purchase_order_response.freezed.dart';
part 'purchase_order_response.g.dart';

/// Bon de commande : numero, fournisseur, date et demandes. Aucun prix : les montants se lisent sur chaque demande, avec `Prices.View`.
@Freezed()
abstract class PurchaseOrderResponse with _$PurchaseOrderResponse {
  const factory PurchaseOrderResponse({
    required String id,
    required String number,
    required String supplierId,
    required String? supplierName,
    required DateTime orderDate,
    required List<PurchaseOrderLineResponse> lines,
  }) = _PurchaseOrderResponse;

  factory PurchaseOrderResponse.fromJson(Map<String, Object?> json) =>
      _$PurchaseOrderResponseFromJson(json);
}

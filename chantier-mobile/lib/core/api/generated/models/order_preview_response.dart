// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'order_preview_line_response.dart';
import 'purchase_order_commercial_response.dart';

part 'order_preview_response.freezed.dart';
part 'order_preview_response.g.dart';

/// Aperçu d'une commande avant enregistrement : rien n'est écrit, aucun numéro n'est pris. Les montants sont ceux que la commande prendra.
@Freezed()
abstract class OrderPreviewResponse with _$OrderPreviewResponse {
  const factory OrderPreviewResponse({
    required List<OrderPreviewLineResponse> lines,

    /// Total des lignes chiffrées ; absent sans `Prices.View`.
    PurchaseOrderCommercialResponse? commercial,
  }) = _OrderPreviewResponse;

  factory OrderPreviewResponse.fromJson(Map<String, Object?> json) =>
      _$OrderPreviewResponseFromJson(json);
}

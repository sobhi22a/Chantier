// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'purchase_order_commercial_response.freezed.dart';
part 'purchase_order_commercial_response.g.dart';

/// Total d'un bon de commande en DZD : somme des montants des lignes. Les lignes sans prix sont comptees a part, jamais devinees.
@Freezed()
abstract class PurchaseOrderCommercialResponse
    with _$PurchaseOrderCommercialResponse {
  const factory PurchaseOrderCommercialResponse({
    required double total,
    required int unpricedLineCount,
  }) = _PurchaseOrderCommercialResponse;

  factory PurchaseOrderCommercialResponse.fromJson(Map<String, Object?> json) =>
      _$PurchaseOrderCommercialResponseFromJson(json);
}

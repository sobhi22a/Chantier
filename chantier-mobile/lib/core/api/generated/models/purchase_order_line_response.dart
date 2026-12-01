// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'purchase_order_line_response.freezed.dart';
part 'purchase_order_line_response.g.dart';

/// Demande commandee par un bon.
@Freezed()
abstract class PurchaseOrderLineResponse with _$PurchaseOrderLineResponse {
  const factory PurchaseOrderLineResponse({
    required String requestId,
    required String requestNumber,
  }) = _PurchaseOrderLineResponse;

  factory PurchaseOrderLineResponse.fromJson(Map<String, Object?> json) =>
      _$PurchaseOrderLineResponseFromJson(json);
}

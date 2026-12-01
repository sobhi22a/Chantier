// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'purchase_order_line_request.freezed.dart';
part 'purchase_order_line_request.g.dart';

/// Demande à commander et son prix.
@Freezed()
abstract class PurchaseOrderLineRequest with _$PurchaseOrderLineRequest {
  const factory PurchaseOrderLineRequest({
    required String requestId,

    /// Prix unitaire hors taxes en DZD, supérieur à 0, 2 décimales au plus. Facultatif.
    double? unitPrice,
  }) = _PurchaseOrderLineRequest;

  factory PurchaseOrderLineRequest.fromJson(Map<String, Object?> json) =>
      _$PurchaseOrderLineRequestFromJson(json);
}

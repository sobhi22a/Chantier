// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'measure_unit.dart';

part 'order_preview_line_commercial_response.freezed.dart';
part 'order_preview_line_commercial_response.g.dart';

/// Prix qu'une demande prendrait si elle était commandée maintenant.
@Freezed()
abstract class OrderPreviewLineCommercialResponse
    with _$OrderPreviewLineCommercialResponse {
  const factory OrderPreviewLineCommercialResponse({
    /// Prix appliqué : celui saisi, sinon celui de la fiche.
    required double unitPrice,
    required MeasureUnit priceUnit,
    required double amount,

    /// Prix de la fiche produit, dans la même unité.
    required double productUnitPrice,
  }) = _OrderPreviewLineCommercialResponse;

  factory OrderPreviewLineCommercialResponse.fromJson(
    Map<String, Object?> json,
  ) => _$OrderPreviewLineCommercialResponseFromJson(json);
}

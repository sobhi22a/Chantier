// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'order_preview_line_request.freezed.dart';
part 'order_preview_line_request.g.dart';

/// Demande à chiffrer.
@Freezed()
abstract class OrderPreviewLineRequest with _$OrderPreviewLineRequest {
  const factory OrderPreviewLineRequest({
    required String requestId,

    /// Prix saisi, s'il diffère de la fiche produit.
    double? unitPrice,
  }) = _OrderPreviewLineRequest;

  factory OrderPreviewLineRequest.fromJson(Map<String, Object?> json) =>
      _$OrderPreviewLineRequestFromJson(json);
}

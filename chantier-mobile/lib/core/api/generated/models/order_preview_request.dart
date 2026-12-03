// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'order_preview_line_request.dart';

part 'order_preview_request.freezed.dart';
part 'order_preview_request.g.dart';

/// Demandes à chiffrer avant de les commander.
@Freezed()
abstract class OrderPreviewRequest with _$OrderPreviewRequest {
  const factory OrderPreviewRequest({
    /// 1 à 50 demandes distinctes.
    required List<OrderPreviewLineRequest> lines,
  }) = _OrderPreviewRequest;

  factory OrderPreviewRequest.fromJson(Map<String, Object?> json) =>
      _$OrderPreviewRequestFromJson(json);
}

// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'product_ref_response.dart';
import 'quantity.dart';
import 'request_status.dart';

part 'request_line_summary.freezed.dart';
part 'request_line_summary.g.dart';

/// Resume d'une ligne d'une demande : de quoi la reconnaitre et voir ou elle en est.
@Freezed()
abstract class RequestLineSummary with _$RequestLineSummary {
  const factory RequestLineSummary({
    required String id,
    required int lineNumber,
    required String number,
    required ProductRefResponse product,
    required Quantity quantity,
    required RequestStatus status,
  }) = _RequestLineSummary;

  factory RequestLineSummary.fromJson(Map<String, Object?> json) =>
      _$RequestLineSummaryFromJson(json);
}

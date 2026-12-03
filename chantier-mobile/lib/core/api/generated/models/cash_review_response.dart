// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'cash_review_response.freezed.dart';
part 'cash_review_response.g.dart';

/// Dernier controle d'une depense (complement demande ou rejet).
@Freezed()
abstract class CashReviewResponse with _$CashReviewResponse {
  const factory CashReviewResponse({
    required String? reasonCode,
    required String? note,
    required String? byName,
    required DateTime at,
  }) = _CashReviewResponse;

  factory CashReviewResponse.fromJson(Map<String, Object?> json) =>
      _$CashReviewResponseFromJson(json);
}

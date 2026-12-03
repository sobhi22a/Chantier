// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'cash_category_response.freezed.dart';
part 'cash_category_response.g.dart';

@Freezed()
abstract class CashCategoryResponse with _$CashCategoryResponse {
  const factory CashCategoryResponse({
    required String id,
    required String nameFr,
    required String? nameAr,
    required bool requiresPerson,
    required bool requiresNote,
    required String? systemCode,
    required int sortOrder,
    required bool isActive,
    required String version,
  }) = _CashCategoryResponse;

  factory CashCategoryResponse.fromJson(Map<String, Object?> json) =>
      _$CashCategoryResponseFromJson(json);
}

// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cash_category_response.dart';

part 'items_response_of_cash_category_response.freezed.dart';
part 'items_response_of_cash_category_response.g.dart';

/// Liste sans pagination (petite liste bornee, par exemple les personnes affectees a un chantier).
@Freezed()
abstract class ItemsResponseOfCashCategoryResponse
    with _$ItemsResponseOfCashCategoryResponse {
  const factory ItemsResponseOfCashCategoryResponse({
    required List<CashCategoryResponse> items,
  }) = _ItemsResponseOfCashCategoryResponse;

  factory ItemsResponseOfCashCategoryResponse.fromJson(
    Map<String, Object?> json,
  ) => _$ItemsResponseOfCashCategoryResponseFromJson(json);
}

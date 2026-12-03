// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cash_duplicate_item.dart';

part 'cash_duplicate_check_response.freezed.dart';
part 'cash_duplicate_check_response.g.dart';

/// `advancesThisMonth` : deja donne a la personne ce mois-ci sur mes caisses ; absent sans `tierId`.
@Freezed()
abstract class CashDuplicateCheckResponse with _$CashDuplicateCheckResponse {
  const factory CashDuplicateCheckResponse({
    required List<CashDuplicateItem> duplicates,
    required double? advancesThisMonth,
  }) = _CashDuplicateCheckResponse;

  factory CashDuplicateCheckResponse.fromJson(Map<String, Object?> json) =>
      _$CashDuplicateCheckResponseFromJson(json);
}

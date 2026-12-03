// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'cash_duplicate_item.freezed.dart';
part 'cash_duplicate_item.g.dart';

/// Depense deja saisie qui ressemble a la saisie en cours.
@Freezed()
abstract class CashDuplicateItem with _$CashDuplicateItem {
  const factory CashDuplicateItem({
    required String expenseId,
    required String cashBoxId,
    required String siteCode,
    required String number,
    required double amount,
    required DateTime date,
  }) = _CashDuplicateItem;

  factory CashDuplicateItem.fromJson(Map<String, Object?> json) =>
      _$CashDuplicateItemFromJson(json);
}

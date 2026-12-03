// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'photo_content_status.dart';

part 'cash_expense_photo_item.freezed.dart';
part 'cash_expense_photo_item.g.dart';

/// Photo dans le detail d'une depense : le fichier se lit par `GET /cash-photos/{id}/content`.
@Freezed()
abstract class CashExpensePhotoItem with _$CashExpensePhotoItem {
  const factory CashExpensePhotoItem({
    required String id,
    required PhotoContentStatus contentStatus,
    required int sizeBytes,
    required DateTime takenAt,
    required DateTime createdAt,
    required String? createdByName,
  }) = _CashExpensePhotoItem;

  factory CashExpensePhotoItem.fromJson(Map<String, Object?> json) =>
      _$CashExpensePhotoItemFromJson(json);
}

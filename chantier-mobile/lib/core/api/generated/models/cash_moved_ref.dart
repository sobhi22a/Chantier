// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'cash_moved_ref.freezed.dart';
part 'cash_moved_ref.g.dart';

/// Reference a l'autre depense d'un changement de caisse.
@Freezed()
abstract class CashMovedRef with _$CashMovedRef {
  const factory CashMovedRef({
    required String expenseId,
    required String cashBoxId,
    required String siteCode,
    required String number,
  }) = _CashMovedRef;

  factory CashMovedRef.fromJson(Map<String, Object?> json) =>
      _$CashMovedRefFromJson(json);
}

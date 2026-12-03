// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'cancel_cash_expense_body.freezed.dart';
part 'cancel_cash_expense_body.g.dart';

/// Annulation d'une dépense par le chef.
@Freezed()
abstract class CancelCashExpenseBody with _$CancelCashExpenseBody {
  const factory CancelCashExpenseBody({
    /// Motif de la liste `expenseCancellation`.
    required String reasonCode,

    /// Obligatoire avec le motif `Other`.
    String? reasonNote,
  }) = _CancelCashExpenseBody;

  factory CancelCashExpenseBody.fromJson(Map<String, Object?> json) =>
      _$CancelCashExpenseBodyFromJson(json);
}

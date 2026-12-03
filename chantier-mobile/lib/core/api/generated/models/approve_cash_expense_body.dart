// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'approve_cash_expense_body.freezed.dart';
part 'approve_cash_expense_body.g.dart';

/// Approbation d'une dépense : la version lue évite d'approuver une dépense corrigée entre-temps.
@Freezed()
abstract class ApproveCashExpenseBody with _$ApproveCashExpenseBody {
  const factory ApproveCashExpenseBody({
    /// Version de la dépense lue.
    required String version,
  }) = _ApproveCashExpenseBody;

  factory ApproveCashExpenseBody.fromJson(Map<String, Object?> json) =>
      _$ApproveCashExpenseBodyFromJson(json);
}

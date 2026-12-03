// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'resubmit_cash_expense_body.freezed.dart';
part 'resubmit_cash_expense_body.g.dart';

/// Réponse du chef à une demande de complément.
@Freezed()
abstract class ResubmitCashExpenseBody with _$ResubmitCashExpenseBody {
  const factory ResubmitCashExpenseBody({String? reply}) =
      _ResubmitCashExpenseBody;

  factory ResubmitCashExpenseBody.fromJson(Map<String, Object?> json) =>
      _$ResubmitCashExpenseBodyFromJson(json);
}

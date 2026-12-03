// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'review_cash_expense_body.freezed.dart';
part 'review_cash_expense_body.g.dart';

/// Contrôle d'une dépense avec motif ou remarque : rejet, demande de complément, annulation d'un contrôle.
@Freezed()
abstract class ReviewCashExpenseBody with _$ReviewCashExpenseBody {
  const factory ReviewCashExpenseBody({
    /// Version de la dépense lue.
    required String version,

    /// Rejet seulement : motif de la liste `expenseRejection` de `GET /settings/cash`.
    String? reasonCode,

    /// Obligatoire pour une demande de complément et l'annulation d'un contrôle ; avec le motif `Other` d'un rejet.
    String? reasonNote,
  }) = _ReviewCashExpenseBody;

  factory ReviewCashExpenseBody.fromJson(Map<String, Object?> json) =>
      _$ReviewCashExpenseBodyFromJson(json);
}

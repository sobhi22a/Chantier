// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cash_expense_mark.dart';
import 'cash_ledger_kind.dart';

part 'cash_ledger_line.freezed.dart';
part 'cash_ledger_line.g.dart';

/// Ligne du journal. `effect` signe (0 si la ligne ne compte pas) ; `balanceAfter` calcule sur le journal complet, avant les filtres.
/// `status` : statut d'un transfert ou d'une depense selon `kind`.
@Freezed()
abstract class CashLedgerLine with _$CashLedgerLine {
  const factory CashLedgerLine({
    required CashLedgerKind kind,
    required String id,
    required String number,
    required DateTime date,
    required String? categoryId,
    required String? categoryNameFr,
    required String? categoryNameAr,
    required String? beneficiaryName,
    required double amount,
    required double effect,
    required double balanceAfter,
    required String status,
    required List<CashExpenseMark> marks,
    required DateTime createdAt,
  }) = _CashLedgerLine;

  factory CashLedgerLine.fromJson(Map<String, Object?> json) =>
      _$CashLedgerLineFromJson(json);
}

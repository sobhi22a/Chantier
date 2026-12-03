// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'cash_closure_blockers.freezed.dart';
part 'cash_closure_blockers.g.dart';

/// Ce qui empeche de cloturer une caisse : montant restant et numeros a traiter.
@Freezed()
abstract class CashClosureBlockers with _$CashClosureBlockers {
  const factory CashClosureBlockers({
    required double balance,
    required List<String> pendingTransfers,
    required List<String> expensesToControl,
  }) = _CashClosureBlockers;

  factory CashClosureBlockers.fromJson(Map<String, Object?> json) =>
      _$CashClosureBlockersFromJson(json);
}

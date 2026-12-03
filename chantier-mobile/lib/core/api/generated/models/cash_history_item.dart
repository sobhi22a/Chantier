// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cash_event_source.dart';
import 'cash_event_type.dart';
import 'cash_expense_status.dart';
import 'field_change.dart';

part 'cash_history_item.freezed.dart';
part 'cash_history_item.g.dart';

@Freezed()
abstract class CashHistoryItem with _$CashHistoryItem {
  const factory CashHistoryItem({
    required String id,
    required CashEventType type,
    required CashExpenseStatus? fromStatus,
    required CashExpenseStatus? toStatus,
    required String? reasonCode,
    required String? reasonNote,
    required List<FieldChange>? changes,
    required String? actorName,
    required DateTime occurredAt,
    required DateTime? deviceAt,
    required CashEventSource source,
  }) = _CashHistoryItem;

  factory CashHistoryItem.fromJson(Map<String, Object?> json) =>
      _$CashHistoryItemFromJson(json);
}

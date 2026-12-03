// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_history_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashHistoryItem _$CashHistoryItemFromJson(Map<String, dynamic> json) =>
    _CashHistoryItem(
      id: json['id'] as String,
      type: CashEventType.fromJson(json['type'] as String),
      fromStatus: json['fromStatus'] == null
          ? null
          : CashExpenseStatus.fromJson(json['fromStatus'] as String),
      toStatus: json['toStatus'] == null
          ? null
          : CashExpenseStatus.fromJson(json['toStatus'] as String),
      reasonCode: json['reasonCode'] as String?,
      reasonNote: json['reasonNote'] as String?,
      changes: (json['changes'] as List<dynamic>?)
          ?.map((e) => FieldChange.fromJson(e as Map<String, dynamic>))
          .toList(),
      actorName: json['actorName'] as String?,
      occurredAt: DateTime.parse(json['occurredAt'] as String),
      deviceAt: json['deviceAt'] == null
          ? null
          : DateTime.parse(json['deviceAt'] as String),
      source: CashEventSource.fromJson(json['source'] as String),
    );

Map<String, dynamic> _$CashHistoryItemToJson(_CashHistoryItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'fromStatus': instance.fromStatus,
      'toStatus': instance.toStatus,
      'reasonCode': instance.reasonCode,
      'reasonNote': instance.reasonNote,
      'changes': instance.changes,
      'actorName': instance.actorName,
      'occurredAt': instance.occurredAt.toIso8601String(),
      'deviceAt': instance.deviceAt?.toIso8601String(),
      'source': instance.source,
    };

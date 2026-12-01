// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'zone_worker_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ZoneWorkerResponse _$ZoneWorkerResponseFromJson(Map<String, dynamic> json) =>
    _ZoneWorkerResponse(
      zoneId: json['zoneId'] as String,
      taskId: json['taskId'] as String,
      taskNumber: json['taskNumber'] as String,
      tierId: json['tierId'] as String,
      workerName: json['workerName'] as String,
      tradeId: json['tradeId'] as String,
      tradeNameFr: json['tradeNameFr'] as String,
      tradeNameAr: json['tradeNameAr'] as String?,
      quantity: Quantity.fromJson(json['quantity'] as Map<String, dynamic>),
      status: WorkTaskStatus.fromJson(json['status'] as String),
      progress: (json['progress'] as num).toInt(),
    );

Map<String, dynamic> _$ZoneWorkerResponseToJson(_ZoneWorkerResponse instance) =>
    <String, dynamic>{
      'zoneId': instance.zoneId,
      'taskId': instance.taskId,
      'taskNumber': instance.taskNumber,
      'tierId': instance.tierId,
      'workerName': instance.workerName,
      'tradeId': instance.tradeId,
      'tradeNameFr': instance.tradeNameFr,
      'tradeNameAr': instance.tradeNameAr,
      'quantity': instance.quantity,
      'status': instance.status,
      'progress': instance.progress,
    };

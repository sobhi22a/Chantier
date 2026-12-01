// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'work_task_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorkTaskResponse _$WorkTaskResponseFromJson(Map<String, dynamic> json) =>
    _WorkTaskResponse(
      id: json['id'] as String,
      siteId: json['siteId'] as String,
      clientId: json['clientId'] as String?,
      number: json['number'] as String,
      zone: WorkTaskZone.fromJson(json['zone'] as Map<String, dynamic>),
      tierId: json['tierId'] as String,
      workerName: json['workerName'] as String,
      tradeId: json['tradeId'] as String,
      tradeNameFr: json['tradeNameFr'] as String,
      tradeNameAr: json['tradeNameAr'] as String?,
      quantity: Quantity.fromJson(json['quantity'] as Map<String, dynamic>),
      plannedDate: DateTime.parse(json['plannedDate'] as String),
      completedOn: json['completedOn'] == null
          ? null
          : DateTime.parse(json['completedOn'] as String),
      status: WorkTaskStatus.fromJson(json['status'] as String),
      progress: (json['progress'] as num).toInt(),
      inPayslip: json['inPayslip'] as bool,
      paidPercent: (json['paidPercent'] as num).toInt(),
      note: json['note'] as String?,
      cancelReason: json['cancelReason'] as String?,
      history: (json['history'] as List<dynamic>)
          .map((e) => WorkTaskHistory.fromJson(e as Map<String, dynamic>))
          .toList(),
      version: json['version'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      createdByName: json['createdByName'] as String?,
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      updatedByName: json['updatedByName'] as String?,
    );

Map<String, dynamic> _$WorkTaskResponseToJson(_WorkTaskResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'siteId': instance.siteId,
      'clientId': instance.clientId,
      'number': instance.number,
      'zone': instance.zone,
      'tierId': instance.tierId,
      'workerName': instance.workerName,
      'tradeId': instance.tradeId,
      'tradeNameFr': instance.tradeNameFr,
      'tradeNameAr': instance.tradeNameAr,
      'quantity': instance.quantity,
      'plannedDate': instance.plannedDate.toIso8601String(),
      'completedOn': instance.completedOn?.toIso8601String(),
      'status': instance.status,
      'progress': instance.progress,
      'inPayslip': instance.inPayslip,
      'paidPercent': instance.paidPercent,
      'note': instance.note,
      'cancelReason': instance.cancelReason,
      'history': instance.history,
      'version': instance.version,
      'createdAt': instance.createdAt.toIso8601String(),
      'createdByName': instance.createdByName,
      'updatedAt': instance.updatedAt?.toIso8601String(),
      'updatedByName': instance.updatedByName,
    };

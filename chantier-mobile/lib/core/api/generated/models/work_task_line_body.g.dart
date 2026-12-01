// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'work_task_line_body.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorkTaskLineBody _$WorkTaskLineBodyFromJson(Map<String, dynamic> json) =>
    _WorkTaskLineBody(
      zoneId: json['zoneId'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      clientId: json['clientId'] as String?,
    );

Map<String, dynamic> _$WorkTaskLineBodyToJson(_WorkTaskLineBody instance) =>
    <String, dynamic>{
      'zoneId': instance.zoneId,
      'quantity': instance.quantity,
      'clientId': instance.clientId,
    };

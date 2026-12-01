// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_request_group_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateRequestGroupRequest _$CreateRequestGroupRequestFromJson(
  Map<String, dynamic> json,
) => _CreateRequestGroupRequest(
  lines: (json['lines'] as List<dynamic>)
      .map((e) => RequestLineBody.fromJson(e as Map<String, dynamic>))
      .toList(),
  clientId: json['clientId'] as String?,
  clientCreatedAt: json['clientCreatedAt'] == null
      ? null
      : DateTime.parse(json['clientCreatedAt'] as String),
  note: json['note'] as String?,
);

Map<String, dynamic> _$CreateRequestGroupRequestToJson(
  _CreateRequestGroupRequest instance,
) => <String, dynamic>{
  'lines': instance.lines,
  'clientId': instance.clientId,
  'clientCreatedAt': instance.clientCreatedAt?.toIso8601String(),
  'note': instance.note,
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request_group_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RequestGroupResponse _$RequestGroupResponseFromJson(
  Map<String, dynamic> json,
) => _RequestGroupResponse(
  id: json['id'] as String,
  number: json['number'] as String,
  lines: (json['lines'] as List<dynamic>)
      .map((e) => MaterialRequestResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
  note: json['note'] as String?,
);

Map<String, dynamic> _$RequestGroupResponseToJson(
  _RequestGroupResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'number': instance.number,
  'lines': instance.lines,
  'note': instance.note,
};

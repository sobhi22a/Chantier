// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request_template_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RequestTemplateResponse _$RequestTemplateResponseFromJson(
  Map<String, dynamic> json,
) => _RequestTemplateResponse(
  id: json['id'] as String,
  name: json['name'] as String,
  lines: (json['lines'] as List<dynamic>)
      .map(
        (e) => RequestTemplateLineResponse.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);

Map<String, dynamic> _$RequestTemplateResponseToJson(
  _RequestTemplateResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'lines': instance.lines,
};

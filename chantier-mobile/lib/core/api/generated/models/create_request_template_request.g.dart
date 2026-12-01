// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_request_template_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateRequestTemplateRequest _$CreateRequestTemplateRequestFromJson(
  Map<String, dynamic> json,
) => _CreateRequestTemplateRequest(
  name: json['name'] as String,
  lines: (json['lines'] as List<dynamic>)
      .map((e) => RequestTemplateLineBody.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$CreateRequestTemplateRequestToJson(
  _CreateRequestTemplateRequest instance,
) => <String, dynamic>{'name': instance.name, 'lines': instance.lines};

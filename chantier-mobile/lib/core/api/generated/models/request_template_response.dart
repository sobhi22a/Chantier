// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'request_template_line_response.dart';

part 'request_template_response.freezed.dart';
part 'request_template_response.g.dart';

@Freezed()
abstract class RequestTemplateResponse with _$RequestTemplateResponse {
  const factory RequestTemplateResponse({
    required String id,
    required String name,
    required List<RequestTemplateLineResponse> lines,
  }) = _RequestTemplateResponse;

  factory RequestTemplateResponse.fromJson(Map<String, Object?> json) =>
      _$RequestTemplateResponseFromJson(json);
}

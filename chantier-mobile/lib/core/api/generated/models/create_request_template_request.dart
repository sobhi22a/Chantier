// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'request_template_line_body.dart';

part 'create_request_template_request.freezed.dart';
part 'create_request_template_request.g.dart';

/// Un modèle de demande : un nom et 1 à 30 produits.
@Freezed()
abstract class CreateRequestTemplateRequest
    with _$CreateRequestTemplateRequest {
  const factory CreateRequestTemplateRequest({
    required String name,
    required List<RequestTemplateLineBody> lines,
  }) = _CreateRequestTemplateRequest;

  factory CreateRequestTemplateRequest.fromJson(Map<String, Object?> json) =>
      _$CreateRequestTemplateRequestFromJson(json);
}

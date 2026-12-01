// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'product_ref_response.dart';
import 'quantity.dart';

part 'request_template_line_response.freezed.dart';
part 'request_template_line_response.g.dart';

/// Ligne d'un modele. `ProductActive` faux : le produit a ete desactive, la ligne ne peut plus etre demandee telle quelle.
@Freezed()
abstract class RequestTemplateLineResponse with _$RequestTemplateLineResponse {
  const factory RequestTemplateLineResponse({
    required ProductRefResponse product,
    required Quantity quantity,
    required bool productActive,
  }) = _RequestTemplateLineResponse;

  factory RequestTemplateLineResponse.fromJson(Map<String, Object?> json) =>
      _$RequestTemplateLineResponseFromJson(json);
}

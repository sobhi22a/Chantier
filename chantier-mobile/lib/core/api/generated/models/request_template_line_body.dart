// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'quantity_body.dart';

part 'request_template_line_body.freezed.dart';
part 'request_template_line_body.g.dart';

/// Une ligne de modèle : un produit du catalogue ou un nom libre, et sa quantité.
@Freezed()
abstract class RequestTemplateLineBody with _$RequestTemplateLineBody {
  const factory RequestTemplateLineBody({
    /// Quantité avec son unité.
    required QuantityBody? quantity,

    /// Produit du catalogue (actif). Exactement un de `productId` et `freeProductName`.
    String? productId,

    /// « Autre produit » : nom libre de 3 à 100 caractères.
    String? freeProductName,
  }) = _RequestTemplateLineBody;

  factory RequestTemplateLineBody.fromJson(Map<String, Object?> json) =>
      _$RequestTemplateLineBodyFromJson(json);
}

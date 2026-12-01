// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'priority.dart';
import 'quantity_body.dart';

part 'request_line_body.freezed.dart';
part 'request_line_body.g.dart';

/// Une ligne d'une demande de plusieurs produits.
@Freezed()
abstract class RequestLineBody with _$RequestLineBody {
  const factory RequestLineBody({
    /// Quantité demandée avec son unité.
    required QuantityBody? quantity,

    /// Produit du catalogue (actif). Exactement un de `productId` et `freeProductName`.
    String? productId,

    /// « Autre produit » : nom libre de 3 à 100 caractères.
    String? freeProductName,

    /// Zone du chantier (facultative).
    String? zoneId,

    /// Date de besoin complète (« pour le »).
    DateTime? neededBy,

    /// `Normal` (défaut), `Urgent` ou `Blocking`.
    Priority? priority,

    /// Usage ou remarque de la ligne (200 caractères au plus).
    String? note,
  }) = _RequestLineBody;

  factory RequestLineBody.fromJson(Map<String, Object?> json) =>
      _$RequestLineBodyFromJson(json);
}

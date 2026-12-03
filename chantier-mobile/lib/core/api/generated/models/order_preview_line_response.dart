// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'order_preview_line_commercial_response.dart';

part 'order_preview_line_response.freezed.dart';
part 'order_preview_line_response.g.dart';

/// Une demande de l'aperçu d'une commande.
@Freezed()
abstract class OrderPreviewLineResponse with _$OrderPreviewLineResponse {
  const factory OrderPreviewLineResponse({
    required String requestId,

    /// Produit du catalogue ; absent d'une demande au nom libre.
    String? productId,

    /// Code qui empêche de commander (`PRIX_PRODUIT_MANQUANT`, `PRODUIT_HORS_CATALOGUE`...) ; absent si la ligne est commandable.
    String? blocker,

    /// Prix et montant ; absent sans `Prices.View` ou sans prix.
    OrderPreviewLineCommercialResponse? commercial,
  }) = _OrderPreviewLineResponse;

  factory OrderPreviewLineResponse.fromJson(Map<String, Object?> json) =>
      _$OrderPreviewLineResponseFromJson(json);
}

// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'purchase_order_line_request.freezed.dart';
part 'purchase_order_line_request.g.dart';

/// Demande à commander, au prix de la fiche produit ou à un prix saisi pour cette commande.
@Freezed()
abstract class PurchaseOrderLineRequest with _$PurchaseOrderLineRequest {
  const factory PurchaseOrderLineRequest({
    required String requestId,

    /// Montant affiché à l'aperçu. S'il ne correspond plus au montant calculé, la ligne est refusée (`PRIX_MODIFIE`).
    double? expectedAmount,

    /// Prix propre à cette commande, par unité du prix de la fiche ; absent : celui de la fiche. Demande `Prices.View`.
    double? unitPrice,
  }) = _PurchaseOrderLineRequest;

  factory PurchaseOrderLineRequest.fromJson(Map<String, Object?> json) =>
      _$PurchaseOrderLineRequestFromJson(json);
}

// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'purchase_order_line_request.dart';

part 'create_purchase_order_request.freezed.dart';
part 'create_purchase_order_request.g.dart';

/// Commande groupée : plusieurs demandes validées d'un chantier chez un fournisseur, sous un seul bon (BC-nnn attribué par le serveur). Tout ou rien.
@Freezed()
abstract class CreatePurchaseOrderRequest with _$CreatePurchaseOrderRequest {
  const factory CreatePurchaseOrderRequest({
    /// Identifiant généré par le client : un renvoi des mêmes demandes donne 200 et le même bon.
    required String clientId,

    /// Fournisseur du catalogue, actif (422 `FOURNISSEUR_INACTIF` sinon).
    required String supplierId,

    /// 1 à 50 demandes distinctes du chantier.
    required List<PurchaseOrderLineRequest> lines,

    /// Date de commande complète, pas dans le futur (heure d'Algérie).
    DateTime? orderDate,

    /// Livraison prévue de toutes les demandes du bon, complète et pas avant la date de commande.
    DateTime? expectedDeliveryDate,

    /// Référence externe (comptabilité, bon papier), 50 caractères au plus ; donnée commerciale.
    String? purchaseOrderNumber,

    /// Remarque (200 caractères au plus), visible du chantier : aucun prix.
    String? note,
  }) = _CreatePurchaseOrderRequest;

  factory CreatePurchaseOrderRequest.fromJson(Map<String, Object?> json) =>
      _$CreatePurchaseOrderRequestFromJson(json);
}

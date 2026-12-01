// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'duplicate_ref_response.dart';
import 'order_response.dart';
import 'priority.dart';
import 'product_ref_response.dart';
import 'quantity.dart';
import 'request_delivery_item.dart';
import 'request_history_item.dart';
import 'request_line_summary.dart';
import 'request_status.dart';
import 'request_status_count.dart';
import 'request_sub_status_ref.dart';
import 'status_reason_response.dart';
import 'variance_response.dart';

part 'material_request_detail_response.freezed.dart';
part 'material_request_detail_response.g.dart';

/// Demande et son historique (le detail d'une demande).
@Freezed()
abstract class MaterialRequestDetailResponse
    with _$MaterialRequestDetailResponse {
  const factory MaterialRequestDetailResponse({
    /// Nombre de lignes de la demande par statut, a partir de deux lignes ; absent de la synchronisation.
    List<RequestStatusCount>? groupStatuses,

    /// Livraisons de la demande, annulees comprises ; absentes de la synchronisation (l'entite `delivery` les porte).
    List<RequestDeliveryItem>? deliveries,

    /// Toutes les lignes de la demande, celle-ci comprise, dans leur ordre ; absentes de la synchronisation.
    List<RequestLineSummary>? lines,
    String? id,
    String? siteId,

    /// Code du chantier (liste transversale et REST) ; absent de la synchronisation.
    String? siteCode,

    /// Identifiant genere par le telephone qui a cree la demande (creation hors ligne), sinon `null`.
    String? clientId,
    DateTime? clientCreatedAt,

    /// Numero de la ligne, donne par le serveur : `DEM-014` pour la premiere, `DEM-014/02` ensuite.
    String? number,

    /// En-tete de la demande, partage par ses lignes.
    String? groupId,

    /// Rang de la ligne dans la demande, a partir de 1.
    int? lineNumber,

    /// Nombre de lignes de la demande ; absent de la synchronisation (il serait perime).
    int? lineCount,

    /// Remarque generale de la demande.
    String? groupNote,

    /// Identifiant de creation de la demande (hors ligne ou groupee) : le telephone y rattache ses lignes encore en attente.
    String? groupClientId,
    List<RequestHistoryItem>? history,
    ProductRefResponse? product,

    /// Quantite demandee et son unite.
    Quantity? quantity,
    String? zoneId,

    /// Date de besoin (« pour le »), date complete sans fuseau.
    DateTime? neededBy,
    Priority? priority,
    String? note,
    RequestStatus? status,

    /// Sous-statut libre de la ligne (ADR 0020), sans effet sur les regles.
    RequestSubStatusRef? subStatus,

    /// Motif du refus ou de l'annulation.
    StatusReasonResponse? statusReason,

    /// Recu cumule dans l'unite de la demande ; absent tant que la demande n'est pas commandee.
    Quantity? receivedQuantity,

    /// Reste a livrer, jamais negatif ; absent tant que la demande n'est pas commandee.
    Quantity? remainingQuantity,
    String? updatedByName,

    /// Manque definitif accepte (« solde »).
    bool? isSettled,

    /// Jours de retard par rapport a la date de besoin (date d'Algerie), pour une demande ouverte ; 0 sinon.
    int? overdueDays,
    DuplicateRefResponse? possibleDuplicateOf,

    /// Commande active ; `null` sans commande. Ses champs commerciaux sont absents sans `Prices.View` et de la synchronisation.
    OrderResponse? order,

    /// Demande validee qui a deja une livraison rattachee non annulee (badge « Livraison recue sans commande enregistree »).
    bool? hasDeliveryWithoutOrder,
    String? requestedById,
    String? requestedByName,
    DateTime? archivedAt,
    String? archivedByName,

    /// Jeton de concurrence (entier decimal en chaine), a renvoyer a la modification.
    String? version,
    DateTime? createdAt,
    String? createdByName,
    DateTime? updatedAt,
    VarianceResponse? variance,
  }) = _MaterialRequestDetailResponse;

  factory MaterialRequestDetailResponse.fromJson(Map<String, Object?> json) =>
      _$MaterialRequestDetailResponseFromJson(json);
}

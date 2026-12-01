// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'duplicate_ref_response.dart';
import 'order_response.dart';
import 'priority.dart';
import 'product_ref_response.dart';
import 'quantity.dart';
import 'request_status.dart';
import 'request_status_count.dart';
import 'request_sub_status_ref.dart';
import 'status_reason_response.dart';
import 'variance_response.dart';

part 'material_request_response.freezed.dart';
part 'material_request_response.g.dart';

/// Demande de materiaux telle que renvoyee par l'API (liste, detail, actions). Les clés absentes ne sont pas ecrites.
/// Le statut, le recu, le reste et l'ecart sont calcules par le serveur : un client ne les envoie jamais.
@Freezed()
abstract class MaterialRequestResponse with _$MaterialRequestResponse {
  const factory MaterialRequestResponse({
    required ProductRefResponse product,
    required String siteId,
    required DateTime createdAt,

    /// Jeton de concurrence (entier decimal en chaine), a renvoyer a la modification.
    required String version,
    required String requestedById,

    /// Numero de la ligne, donne par le serveur : `DEM-014` pour la premiere, `DEM-014/02` ensuite.
    required String number,

    /// En-tete de la demande, partage par ses lignes.
    required String groupId,

    /// Rang de la ligne dans la demande, a partir de 1.
    required int lineNumber,

    /// Jours de retard par rapport a la date de besoin (date d'Algerie), pour une demande ouverte ; 0 sinon.
    required int overdueDays,
    required RequestStatus status,
    required Priority priority,

    /// Date de besoin (« pour le »), date complete sans fuseau.
    required DateTime neededBy,
    required String id,

    /// Manque definitif accepte (« solde »).
    required bool isSettled,

    /// Quantite demandee et son unite.
    required Quantity quantity,

    /// Nombre de lignes de la demande par statut, a partir de deux lignes ; absent de la synchronisation.
    List<RequestStatusCount>? groupStatuses,

    /// Identifiant de creation de la demande (hors ligne ou groupee) : le telephone y rattache ses lignes encore en attente.
    String? groupClientId,
    String? note,

    /// Remarque generale de la demande.
    String? groupNote,

    /// Sous-statut libre de la ligne (ADR 0020), sans effet sur les regles.
    RequestSubStatusRef? subStatus,

    /// Motif du refus ou de l'annulation.
    StatusReasonResponse? statusReason,

    /// Recu cumule dans l'unite de la demande ; absent tant que la demande n'est pas commandee.
    Quantity? receivedQuantity,

    /// Reste a livrer, jamais negatif ; absent tant que la demande n'est pas commandee.
    Quantity? remainingQuantity,
    VarianceResponse? variance,
    String? updatedByName,

    /// Nombre de lignes de la demande ; absent de la synchronisation (il serait perime).
    int? lineCount,
    DuplicateRefResponse? possibleDuplicateOf,

    /// Commande active ; `null` sans commande. Ses champs commerciaux sont absents sans `Prices.View` et de la synchronisation.
    OrderResponse? order,

    /// Demande validee qui a deja une livraison rattachee non annulee (badge « Livraison recue sans commande enregistree »).
    bool? hasDeliveryWithoutOrder,
    DateTime? clientCreatedAt,
    String? requestedByName,
    DateTime? archivedAt,
    String? archivedByName,

    /// Identifiant genere par le telephone qui a cree la demande (creation hors ligne), sinon `null`.
    String? clientId,

    /// Code du chantier (liste transversale et REST) ; absent de la synchronisation.
    String? siteCode,
    String? createdByName,
    DateTime? updatedAt,
    String? zoneId,
  }) = _MaterialRequestResponse;

  factory MaterialRequestResponse.fromJson(Map<String, Object?> json) =>
      _$MaterialRequestResponseFromJson(json);
}

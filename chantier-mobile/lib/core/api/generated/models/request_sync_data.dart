// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'deliveries.dart';
import 'group_statuses.dart';
import 'history2.dart';
import 'lines.dart';
import 'order.dart';
import 'possible_duplicate_of2.dart';
import 'product3.dart';
import 'quantity.dart';
import 'request_sync_data_priority.dart';
import 'request_sync_data_status.dart';
import 'status_reason.dart';
import 'sub_status.dart';
import 'variance.dart';

part 'request_sync_data.freezed.dart';
part 'request_sync_data.g.dart';

/// Ligne de la synchronisation `request` : le detail sans le code du chantier ni aucun champ commercial (ADR 0012).
@Freezed()
abstract class RequestSyncData with _$RequestSyncData {
  const factory RequestSyncData({
    /// Nombre de lignes de la demande par statut, a partir de deux lignes ; absent de la synchronisation.
    List<GroupStatuses>? groupStatuses,

    /// Livraisons de la demande, annulees comprises ; absentes de la synchronisation (l'entite `delivery` les porte).
    List<Deliveries>? deliveries,

    /// Toutes les lignes de la demande, celle-ci comprise, dans leur ordre ; absentes de la synchronisation.
    List<Lines>? lines,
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
    List<History2>? history,

    /// Produit d'une demande : du catalogue (`productId`, `name`) et/ou le nom libre saisi (`freeName`, conserve apres un rattachement).
    Product3? product,
    Quantity? quantity,
    String? zoneId,

    /// Date de besoin (« pour le »), date complete sans fuseau.
    DateTime? neededBy,

    /// Urgence : `Normal` par defaut ; `Blocking` = le chantier s'arrete (H-MAT-06).
    RequestSyncDataPriority? priority,
    String? note,

    /// Statut d'une demande de materiaux : calcule et change par le serveur seulement (le client ne fixe jamais un statut).
    RequestSyncDataStatus? status,

    /// Sous-statut recopie dans la ligne d'une demande : de quoi l'afficher hors ligne.
    SubStatus? subStatus,

    /// Motif d'un refus ou d'une annulation.
    StatusReason? statusReason,
    Quantity? receivedQuantity,
    Quantity? remainingQuantity,
    String? updatedByName,

    /// Manque definitif accepte (« solde »).
    bool? isSettled,

    /// Jours de retard par rapport a la date de besoin (date d'Algerie), pour une demande ouverte ; 0 sinon.
    int? overdueDays,

    /// Demande semblable deja ouverte (avertissement, jamais un blocage).
    PossibleDuplicateOf2? possibleDuplicateOf,

    /// Commande active d'une demande (une seule), ligne d'un bon de commande : fournisseur, date de commande, livraison prevue. Une commande annulee n'apparait plus ici.
    /// (elle reste dans l'historique de la demande). Quantite et unite sont celles de la demande.
    Order? order,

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

    /// Ecart entre le recu et le demande dans l'unite de la demande : negatif = manque, positif = surplus.
    Variance? variance,
  }) = _RequestSyncData;

  factory RequestSyncData.fromJson(Map<String, Object?> json) =>
      _$RequestSyncDataFromJson(json);
}

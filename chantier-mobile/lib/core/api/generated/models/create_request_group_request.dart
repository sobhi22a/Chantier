// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'request_line_body.dart';

part 'create_request_group_request.freezed.dart';
part 'create_request_group_request.g.dart';

/// Une demande de plusieurs produits sous un seul numéro `DEM-nnn`.
@Freezed()
abstract class CreateRequestGroupRequest with _$CreateRequestGroupRequest {
  const factory CreateRequestGroupRequest({
    /// 1 à 30 lignes.
    required List<RequestLineBody> lines,

    /// Identifiant généré par le client : un renvoi avec le même `clientId` donne 200 et la même demande.
    String? clientId,

    /// Heure de l'appareil à la saisie : information seulement.
    DateTime? clientCreatedAt,

    /// Remarque générale de la demande (200 caractères au plus).
    String? note,
  }) = _CreateRequestGroupRequest;

  factory CreateRequestGroupRequest.fromJson(Map<String, Object?> json) =>
      _$CreateRequestGroupRequestFromJson(json);
}

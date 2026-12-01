// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'create_tier_request.freezed.dart';
part 'create_tier_request.g.dart';

@Freezed()
abstract class CreateTierRequest with _$CreateTierRequest {
  const factory CreateTierRequest({
    /// Nom complet.
    required String fullName,

    /// Métiers de la personne : au moins un.
    required List<String> tradeIds,

    /// Identifiant généré par le client : le même envoi répété ne crée qu'une personne.
    String? clientId,

    /// Téléphone au format algérien (facultatif).
    String? phone,

    /// Wilaya (facultative ; obligatoire si une commune est donnée).
    String? wilaya,

    /// Commune (facultative).
    String? commune,

    /// Rue, cité ou lieu-dit (facultatif).
    String? address,

    /// Remarque (facultative).
    String? note,
  }) = _CreateTierRequest;

  factory CreateTierRequest.fromJson(Map<String, Object?> json) =>
      _$CreateTierRequestFromJson(json);
}

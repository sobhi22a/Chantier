// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_tier_request.freezed.dart';
part 'update_tier_request.g.dart';

@Freezed()
abstract class UpdateTierRequest with _$UpdateTierRequest {
  const factory UpdateTierRequest({
    /// Version lue avec la personne ; une version périmée donne 409 `CONFLIT_VERSION`.
    required String version,

    /// Nom complet.
    required String fullName,

    /// Métiers de la personne : au moins un.
    required List<String> tradeIds,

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
  }) = _UpdateTierRequest;

  factory UpdateTierRequest.fromJson(Map<String, Object?> json) =>
      _$UpdateTierRequestFromJson(json);
}

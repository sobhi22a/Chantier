// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'zone_level_request.dart';

part 'create_zone_structure_request.freezed.dart';
part 'create_zone_structure_request.g.dart';

/// Structure de zones à créer d'un coup : par exemple un bloc de 6 étages, de 4 appartements par étage et de 4 chambres par appartement.
/// Chaque niveau de `levels` est répété dans chaque zone du niveau précédent, sauf s'il porte `sameLevelAsPrevious`.
@Freezed()
abstract class CreateZoneStructureRequest with _$CreateZoneStructureRequest {
  const factory CreateZoneStructureRequest({
    /// Niveaux à créer, du plus haut au plus bas (1 à 4 profondeurs ; des niveaux voisins peuvent partager une profondeur).
    required List<ZoneLevelRequest> levels,

    /// Identifiant généré par le téléphone : un renvoi avec le même `clientId` ne recrée rien.
    String? clientId,

    /// Zone qui reçoit la structure ; sans elle, le bloc `block` la reçoit (il est créé s'il n'existe pas).
    String? parentId,

    /// Bloc, obligatoire sans `parentId`.
    String? block,
  }) = _CreateZoneStructureRequest;

  factory CreateZoneStructureRequest.fromJson(Map<String, Object?> json) =>
      _$CreateZoneStructureRequestFromJson(json);
}

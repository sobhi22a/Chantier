// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'duplicate_zone_request.freezed.dart';
part 'duplicate_zone_request.g.dart';

/// Copie d'une zone avec tout son contenu : un bloc exige le nom de la copie, une sous-zone est copiée à la suite.
@Freezed()
abstract class DuplicateZoneRequest with _$DuplicateZoneRequest {
  const factory DuplicateZoneRequest({
    /// Identifiant généré par le téléphone : un renvoi avec le même `clientId` ne recopie rien.
    String? clientId,

    /// Nom de la copie d'un bloc (zone de premier niveau) ; ignoré pour une sous-zone, qui reste dans son bloc.
    String? block,

    /// Nombre de copies d'une sous-zone, numérotées à la suite (1 par défaut, 50 au plus).
    int? count,

    /// Cote en mètres de la copie (et de ses sous-zones qui avaient la même cote que l'original).
    double? elevation,
  }) = _DuplicateZoneRequest;

  factory DuplicateZoneRequest.fromJson(Map<String, Object?> json) =>
      _$DuplicateZoneRequestFromJson(json);
}

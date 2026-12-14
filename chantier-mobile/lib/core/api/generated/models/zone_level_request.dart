// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'zone_level_request.freezed.dart';
part 'zone_level_request.g.dart';

/// Un niveau d'une structure : plusieurs zones du même type, numérotées à la suite.
@Freezed()
abstract class ZoneLevelRequest with _$ZoneLevelRequest {
  const factory ZoneLevelRequest({
    /// Type de local de ce niveau (Floor, Apartment, Bedroom, ou un type du catalogue).
    required String roomType,

    /// Nombre de zones créées dans chaque zone du niveau précédent (1 à 200).
    int? count,

    /// Numéro de la première zone (1 par défaut).
    int? startNumber,

    /// Superficie en m² de chaque zone du niveau (facultative), 2 décimales au maximum.
    double? area,

    /// Cote en mètres de la première zone ; sans elle, les zones reprennent la cote de leur parent.
    double? elevationStart,

    /// Écart de cote entre deux zones successives (hauteur d'étage), en mètres. Le serveur fait le calcul.
    double? elevationStep,

    /// Vrai : ce niveau est créé au même niveau que le précédent, dans les mêmes zones parentes (par exemple un couloir à côté des.
    /// chambres d'un appartement). Faux (défaut) : il est créé à l'intérieur de chaque zone du niveau précédent. Interdit sur le premier niveau.
    bool? sameLevelAsPrevious,
  }) = _ZoneLevelRequest;

  factory ZoneLevelRequest.fromJson(Map<String, Object?> json) =>
      _$ZoneLevelRequestFromJson(json);
}

// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'unit_response.freezed.dart';
part 'unit_response.g.dart';

/// Unite de mesure : code stable, noms et symboles affiches.
@Freezed()
abstract class UnitResponse with _$UnitResponse {
  const factory UnitResponse({
    required String id,

    /// Code du contrat (`m2`, `t`...) ; ne change jamais.
    required String code,
    required String nameFr,
    required String? nameAr,

    /// Symbole à côté d'une quantité (`m²`, `T`).
    required String symbolFr,
    required String? symbolAr,
    required bool isActive,
    required String version,
  }) = _UnitResponse;

  factory UnitResponse.fromJson(Map<String, Object?> json) =>
      _$UnitResponseFromJson(json);
}

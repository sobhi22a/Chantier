// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_unit_request.freezed.dart';
part 'update_unit_request.g.dart';

/// Noms et symboles d'une unité.
@Freezed()
abstract class UpdateUnitRequest with _$UpdateUnitRequest {
  const factory UpdateUnitRequest({
    /// Version lue avec l'unité ; une version périmée donne 409 `CONFLIT_VERSION`.
    required String version,

    /// Nom en français.
    required String nameFr,

    /// Symbole affiché à côté d'une quantité.
    required String symbolFr,

    /// Nom en arabe (facultatif).
    String? nameAr,

    /// Symbole en arabe (facultatif).
    String? symbolAr,
  }) = _UpdateUnitRequest;

  factory UpdateUnitRequest.fromJson(Map<String, Object?> json) =>
      _$UpdateUnitRequestFromJson(json);
}

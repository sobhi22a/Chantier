// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'request_sub_status_ref.freezed.dart';
part 'request_sub_status_ref.g.dart';

/// Sous-statut recopie dans la ligne d'une demande : de quoi l'afficher hors ligne.
@Freezed()
abstract class RequestSubStatusRef with _$RequestSubStatusRef {
  const factory RequestSubStatusRef({
    required String id,
    required String nameFr,
    required String? nameAr,
    required String color,
  }) = _RequestSubStatusRef;

  factory RequestSubStatusRef.fromJson(Map<String, Object?> json) =>
      _$RequestSubStatusRefFromJson(json);
}

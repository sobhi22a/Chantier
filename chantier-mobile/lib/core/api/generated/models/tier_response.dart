// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'tier_trade_response.dart';

part 'tier_response.freezed.dart';
part 'tier_response.g.dart';

/// Personne travaillant sur les chantiers. `phone` est <b>absent</b> (clé non écrite) sans la permission `TierPhone.View`.
@Freezed()
abstract class TierResponse with _$TierResponse {
  const factory TierResponse({
    required String id,
    required String fullName,
    required String? address,
    required String? wilaya,
    required String? commune,
    required String? note,

    /// Métiers de la personne (au moins un).
    required List<TierTradeResponse> trades,
    required bool isActive,
    required DateTime? deactivatedAt,
    required String version,
    required DateTime createdAt,
    required String? createdByName,
    required DateTime? updatedAt,
    required String? updatedByName,

    /// Téléphone au format algérien ; donnée personnelle.
    String? phone,
  }) = _TierResponse;

  factory TierResponse.fromJson(Map<String, Object?> json) =>
      _$TierResponseFromJson(json);
}

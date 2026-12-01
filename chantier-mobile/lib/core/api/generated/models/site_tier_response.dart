// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'tier_trade_response.dart';

part 'site_tier_response.freezed.dart';
part 'site_tier_response.g.dart';

/// Personne affectée à un chantier. Le téléphone suit la même règle que la fiche (`TierPhone.View`).
@Freezed()
abstract class SiteTierResponse with _$SiteTierResponse {
  const factory SiteTierResponse({
    required String tierId,
    required String fullName,
    required List<TierTradeResponse> trades,
    required bool isActive,
    required DateTime assignedAt,
    String? phone,
  }) = _SiteTierResponse;

  factory SiteTierResponse.fromJson(Map<String, Object?> json) =>
      _$SiteTierResponseFromJson(json);
}

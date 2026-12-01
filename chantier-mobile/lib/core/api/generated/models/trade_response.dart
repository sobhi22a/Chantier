// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'trade_response.freezed.dart';
part 'trade_response.g.dart';

/// Métier (tâche) proposé aux personnes.
@Freezed()
abstract class TradeResponse with _$TradeResponse {
  const factory TradeResponse({
    required String id,
    required String nameFr,
    required String? nameAr,
    required bool isActive,
    required String version,
  }) = _TradeResponse;

  factory TradeResponse.fromJson(Map<String, Object?> json) =>
      _$TradeResponseFromJson(json);
}

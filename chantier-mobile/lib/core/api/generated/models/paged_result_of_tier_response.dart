// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'tier_response.dart';

part 'paged_result_of_tier_response.freezed.dart';
part 'paged_result_of_tier_response.g.dart';

/// Liste paginee par numero de page avec total (back-office seulement).
@Freezed()
abstract class PagedResultOfTierResponse with _$PagedResultOfTierResponse {
  const factory PagedResultOfTierResponse({
    required List<TierResponse> items,
    required int page,
    required int pageSize,
    required int totalCount,
  }) = _PagedResultOfTierResponse;

  factory PagedResultOfTierResponse.fromJson(Map<String, Object?> json) =>
      _$PagedResultOfTierResponseFromJson(json);
}

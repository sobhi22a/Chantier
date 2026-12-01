// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'user_response.dart';

part 'paged_result_of_user_response.freezed.dart';
part 'paged_result_of_user_response.g.dart';

/// Liste paginee par numero de page avec total (back-office seulement).
@Freezed()
abstract class PagedResultOfUserResponse with _$PagedResultOfUserResponse {
  const factory PagedResultOfUserResponse({
    required List<UserResponse> items,
    required int page,
    required int pageSize,
    required int totalCount,
  }) = _PagedResultOfUserResponse;

  factory PagedResultOfUserResponse.fromJson(Map<String, Object?> json) =>
      _$PagedResultOfUserResponseFromJson(json);
}

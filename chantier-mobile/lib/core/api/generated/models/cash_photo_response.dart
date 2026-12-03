// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'photo_content_status.dart';

part 'cash_photo_response.freezed.dart';
part 'cash_photo_response.g.dart';

@Freezed()
abstract class CashPhotoResponse with _$CashPhotoResponse {
  const factory CashPhotoResponse({
    required String id,
    required String? clientId,
    required String expenseId,
    required String cashBoxId,
    required String siteId,
    required DateTime takenAt,
    required String contentType,
    required int sizeBytes,
    required PhotoContentStatus contentStatus,
    required String version,
    required DateTime createdAt,
  }) = _CashPhotoResponse;

  factory CashPhotoResponse.fromJson(Map<String, Object?> json) =>
      _$CashPhotoResponseFromJson(json);
}

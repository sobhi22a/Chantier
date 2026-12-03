// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cash_person_ref.dart';
import 'cash_site_ref.dart';

part 'cash_filters_response.freezed.dart';
part 'cash_filters_response.g.dart';

@Freezed()
abstract class CashFiltersResponse with _$CashFiltersResponse {
  const factory CashFiltersResponse({
    required List<CashPersonRef> holders,
    required List<CashSiteRef> sites,
  }) = _CashFiltersResponse;

  factory CashFiltersResponse.fromJson(Map<String, Object?> json) =>
      _$CashFiltersResponseFromJson(json);
}

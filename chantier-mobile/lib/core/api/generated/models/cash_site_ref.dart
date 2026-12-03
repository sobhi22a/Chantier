// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'cash_site_ref.freezed.dart';
part 'cash_site_ref.g.dart';

@Freezed()
abstract class CashSiteRef with _$CashSiteRef {
  const factory CashSiteRef({
    required String siteId,
    required String code,
    required String name,
    required String? nameAr,
  }) = _CashSiteRef;

  factory CashSiteRef.fromJson(Map<String, Object?> json) =>
      _$CashSiteRefFromJson(json);
}

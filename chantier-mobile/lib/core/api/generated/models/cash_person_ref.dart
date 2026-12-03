// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'cash_person_ref.freezed.dart';
part 'cash_person_ref.g.dart';

@Freezed()
abstract class CashPersonRef with _$CashPersonRef {
  const factory CashPersonRef({
    required String userId,
    required String fullName,
  }) = _CashPersonRef;

  factory CashPersonRef.fromJson(Map<String, Object?> json) =>
      _$CashPersonRefFromJson(json);
}

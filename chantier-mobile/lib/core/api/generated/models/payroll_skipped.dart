// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'payroll_skip_reason.dart';

part 'payroll_skipped.freezed.dart';
part 'payroll_skipped.g.dart';

@Freezed()
abstract class PayrollSkipped with _$PayrollSkipped {
  const factory PayrollSkipped({
    required String tierId,
    required String fullName,
    required PayrollSkipReason reason,
  }) = _PayrollSkipped;

  factory PayrollSkipped.fromJson(Map<String, Object?> json) =>
      _$PayrollSkippedFromJson(json);
}

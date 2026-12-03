// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'cash_return_reason_body.freezed.dart';
part 'cash_return_reason_body.g.dart';

/// Contestation ou annulation d'une restitution : une remarque obligatoire.
@Freezed()
abstract class CashReturnReasonBody with _$CashReturnReasonBody {
  const factory CashReturnReasonBody({required String reasonNote}) =
      _CashReturnReasonBody;

  factory CashReturnReasonBody.fromJson(Map<String, Object?> json) =>
      _$CashReturnReasonBodyFromJson(json);
}

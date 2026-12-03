// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'cash_advance_site.freezed.dart';
part 'cash_advance_site.g.dart';

/// Avance donnee a une personne sur un chantier : total compte (saisie, a completer, approuvee) et total rejete.
@Freezed()
abstract class CashAdvanceSite with _$CashAdvanceSite {
  const factory CashAdvanceSite({
    required String siteId,
    required String siteCode,
    required double total,
    required double rejectedTotal,
  }) = _CashAdvanceSite;

  factory CashAdvanceSite.fromJson(Map<String, Object?> json) =>
      _$CashAdvanceSiteFromJson(json);
}

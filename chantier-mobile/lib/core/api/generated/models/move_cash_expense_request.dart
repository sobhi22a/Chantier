// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'move_cash_expense_request.freezed.dart';
part 'move_cash_expense_request.g.dart';

/// « Mettre sur une autre caisse » : la dépense est annulée ici (motif « mauvaise caisse ») et recréée sur l'autre caisse ouverte du même chef.
@Freezed()
abstract class MoveCashExpenseRequest with _$MoveCashExpenseRequest {
  const factory MoveCashExpenseRequest({
    /// Autre caisse ouverte du titulaire (404 si ce n'est pas la sienne, 422 `CAISSE_CLOTUREE` si elle est clôturée).
    required String targetCashBoxId,

    /// Identifiant de la nouvelle dépense : un renvoi donne 200 et la même dépense, sans nouveau numéro.
    required String newClientId,

    /// Autre personne payée, si celle de la dépense n'est pas affectée au chantier de la nouvelle caisse (422 `OUVRIER_NON_AFFECTE`).
    String? tierId,
  }) = _MoveCashExpenseRequest;

  factory MoveCashExpenseRequest.fromJson(Map<String, Object?> json) =>
      _$MoveCashExpenseRequestFromJson(json);
}

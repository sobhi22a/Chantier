// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/cash_duplicate_check_response.dart';

part 'cash_expense_checks_client.g.dart';

@RestApi()
abstract class CashExpenseChecksClient {
  factory CashExpenseChecksClient(Dio dio, {String? baseUrl}) =
      _CashExpenseChecksClient;

  /// « Déjà saisie ? » et « Déjà donné ce mois » : dépenses non annulées de même montant, date et catégorie (et même bénéficiaire quand les deux en.
  /// ont un), et total déjà donné à la personne sur le mois de `date`. Jamais bloquant ; rien n'est écrit.
  ///
  /// [date] - Date de la dépense (obligatoire).
  ///
  /// [amount] - Montant ; sans lui ou sans `categoryId`, `duplicates` est vide.
  ///
  /// [categoryId] - Catégorie.
  ///
  /// [tierId] - Personne payée : ajoute `advancesThisMonth`.
  ///
  /// [beneficiaryName] - Bénéficiaire saisi librement.
  ///
  /// [excludeExpenseId] - Dépense en cours de correction, à ignorer.
  @GET('/api/v1/cash-expenses/check')
  Future<CashDuplicateCheckResponse> cashExpenseChecksCheck({
    @Query('date') DateTime? date,
    @Query('amount') double? amount,
    @Query('categoryId') String? categoryId,
    @Query('tierId') String? tierId,
    @Query('beneficiaryName') String? beneficiaryName,
    @Query('excludeExpenseId') String? excludeExpenseId,
  });
}

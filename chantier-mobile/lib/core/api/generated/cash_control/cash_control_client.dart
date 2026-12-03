// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/approve_cash_expense_body.dart';
import '../models/approve_cash_expenses_request.dart';
import '../models/cash_batch_response.dart';
import '../models/cash_expense_result.dart';
import '../models/paged_result_of_cash_expense_response.dart';
import '../models/review_cash_expense_body.dart';

part 'cash_control_client.g.dart';

@RestApi()
abstract class CashControlClient {
  factory CashControlClient(Dio dio, {String? baseUrl}) = _CashControlClient;

  /// Approuver une dépense Saisie ou À compléter. Déjà approuvée : 200 sans effet. 409 `CONFLIT_VERSION` si elle a été corrigée.
  @POST('/api/v1/cash-boxes/{boxId}/expenses/{expenseId}/approve')
  Future<CashExpenseResult> cashControlApprove({
    @Path('boxId') required String boxId,
    @Path('expenseId') required String expenseId,
    @Body() required ApproveCashExpenseBody body,
  });

  /// Rejeter une dépense Saisie ou À compléter, avec un motif de la liste `expenseRejection` : le montant revient au solde du chef.
  @POST('/api/v1/cash-boxes/{boxId}/expenses/{expenseId}/reject')
  Future<CashExpenseResult> cashControlReject({
    @Path('boxId') required String boxId,
    @Path('expenseId') required String expenseId,
    @Body() required ReviewCashExpenseBody body,
  });

  /// « Demander un complément » : Saisie → À compléter, avec une remarque obligatoire pour le chef (`reasonNote`).
  @POST('/api/v1/cash-boxes/{boxId}/expenses/{expenseId}/request-info')
  Future<CashExpenseResult> cashControlRequestInfo({
    @Path('boxId') required String boxId,
    @Path('expenseId') required String expenseId,
    @Body() required ReviewCashExpenseBody body,
  });

  /// Annuler un contrôle (erreur de la direction) : Approuvée ou Rejetée → Saisie, avec une remarque obligatoire. Le contrôle reste dans l'historique.
  @POST('/api/v1/cash-boxes/{boxId}/expenses/{expenseId}/undo-review')
  Future<CashExpenseResult> cashControlUndoReview({
    @Path('boxId') required String boxId,
    @Path('expenseId') required String expenseId,
    @Body() required ReviewCashExpenseBody body,
  });

  /// Dépenses de toutes les caisses visibles, hors les miennes : par défaut celles à contrôler (`Submitted`), les plus anciennes d'abord.
  ///
  /// [status] - `Submitted` (défaut), `NeedsInfo`, `Approved`, `Rejected` ou `Cancelled`.
  ///
  /// [holderUserId] - Dépenses d'un chef.
  ///
  /// [siteId] - Dépenses d'un chantier.
  ///
  /// [categoryId] - Dépenses d'une catégorie.
  ///
  /// [from] - Date de dépense à partir de.
  ///
  /// [to] - Date de dépense jusqu'à.
  ///
  /// [sort] - `date` (défaut), `-date` ou `-amount`.
  ///
  /// [page] - Numéro de page, à partir de 1.
  ///
  /// [pageSize] - Taille de page (1 à 200).
  @GET('/api/v1/cash-expenses')
  Future<PagedResultOfCashExpenseResponse> cashControlList({
    @Query('page') int? page = 1,
    @Query('pageSize') int? pageSize = 50,
    @Query('status') String? status,
    @Query('holderUserId') String? holderUserId,
    @Query('siteId') String? siteId,
    @Query('categoryId') String? categoryId,
    @Query('from') DateTime? from,
    @Query('to') DateTime? to,
    @Query('sort') String? sort,
  });

  /// Approuver 1 à 50 dépenses. Une transaction par dépense : `applied`, `duplicate` (déjà approuvée) ou `rejected` avec son code.
  /// (version périmée, caisse propre, dépense corrigée...), sans empêcher les autres.
  @POST('/api/v1/cash-expenses/approve')
  Future<CashBatchResponse> cashControlApproveBatch({
    @Body() required ApproveCashExpensesRequest body,
  });
}

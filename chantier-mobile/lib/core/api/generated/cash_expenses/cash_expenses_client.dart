// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/cancel_cash_expense_body.dart';
import '../models/cash_expense_detail_response.dart';
import '../models/cash_expense_result.dart';
import '../models/create_cash_expense_request.dart';
import '../models/move_cash_expense_request.dart';
import '../models/resubmit_cash_expense_body.dart';
import '../models/update_cash_expense_request.dart';

part 'cash_expenses_client.g.dart';

@RestApi()
abstract class CashExpensesClient {
  factory CashExpensesClient(Dio dio, {String? baseUrl}) = _CashExpensesClient;

  /// Saisir une dépense. Un solde insuffisant n'est jamais un refus (marque `Overdraft`). Un même `clientId` renvoyé donne 200 et la même.
  /// dépense. 422 `JUSTIFICATIF_OU_MOTIF_OBLIGATOIRE`, `OUVRIER_NON_AFFECTE`, `CAISSE_CLOTUREE` ; 400 `DATE_INVALIDE`.
  @POST('/api/v1/cash-boxes/{boxId}/expenses')
  Future<CashExpenseResult> cashExpensesCreate({
    @Path('boxId') required String boxId,
    @Body() required CreateCashExpenseRequest body,
  });

  /// Une dépense avec ses photos et son historique.
  @GET('/api/v1/cash-boxes/{boxId}/expenses/{expenseId}')
  Future<CashExpenseDetailResponse> cashExpensesGet({
    @Path('boxId') required String boxId,
    @Path('expenseId') required String expenseId,
  });

  /// Corriger une dépense Saisie ou À compléter (remplacement complet, numéro et caisse inchangés, anciennes valeurs gardées dans l'historique). 409.
  /// `CONFLIT_VERSION` avec la dépense actuelle dans `current` ; 422 `TRANSITION_INTERDITE`.
  @PUT('/api/v1/cash-boxes/{boxId}/expenses/{expenseId}')
  Future<CashExpenseResult> cashExpensesUpdate({
    @Path('boxId') required String boxId,
    @Path('expenseId') required String expenseId,
    @Body() required UpdateCashExpenseRequest body,
  });

  /// Annuler une dépense Saisie ou À compléter, avec un motif : hors de tous les totaux, numéro non réutilisé. Déjà annulée : 200 sans effet.
  @POST('/api/v1/cash-boxes/{boxId}/expenses/{expenseId}/cancel')
  Future<CashExpenseResult> cashExpensesCancel({
    @Path('boxId') required String boxId,
    @Path('expenseId') required String expenseId,
    @Body() required CancelCashExpenseBody body,
  });

  /// « Mettre sur une autre caisse » : la dépense (encore Saisie ou À compléter) est annulée avec le motif « mauvaise caisse » et recréée sur l'autre.
  /// caisse ouverte du même chef, avec un nouveau numéro et ses photos, en une seule transaction. La réponse donne la nouvelle dépense et les deux caisses.
  /// Un même `newClientId` renvoyé donne 200. 422 `OUVRIER_NON_AFFECTE`, `CAISSE_CLOTUREE`, `TRANSITION_INTERDITE`.
  @POST('/api/v1/cash-boxes/{boxId}/expenses/{expenseId}/move')
  Future<CashExpenseResult> cashExpensesMove({
    @Path('boxId') required String boxId,
    @Path('expenseId') required String expenseId,
    @Body() required MoveCashExpenseRequest body,
  });

  /// « Renvoyer » : le chef répond à une demande de complément (À compléter → Saisie). Déjà renvoyée : 200 sans effet.
  @POST('/api/v1/cash-boxes/{boxId}/expenses/{expenseId}/resubmit')
  Future<CashExpenseResult> cashExpensesResubmit({
    @Path('boxId') required String boxId,
    @Path('expenseId') required String expenseId,
    @Body() required ResubmitCashExpenseBody body,
  });
}

// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/cash_return_reason_body.dart';
import '../models/cash_transfer_result.dart';
import '../models/create_cash_return_request.dart';
import '../models/observed_cash_return_request.dart';

part 'cash_returns_client.g.dart';

@RestApi()
abstract class CashReturnsClient {
  factory CashReturnsClient(Dio dio, {String? baseUrl}) = _CashReturnsClient;

  /// Rendre de l'argent (titulaire) : statut À confirmer. Un même `clientId` renvoyé donne 200 et la même restitution. 422.
  /// `MONTANT_SUPERIEUR_AU_DISPONIBLE` (disponible de cette caisse), `CAISSE_CLOTUREE` ; 400 `DATE_INVALIDE`.
  @POST('/api/v1/cash-boxes/{boxId}/returns')
  Future<CashTransferResult> cashReturnsCreate({
    @Path('boxId') required String boxId,
    @Body() required CreateCashReturnRequest body,
  });

  /// Constater une restitution (direction, chef absent) : créée confirmée avec `observedByDirection`, remarque obligatoire, même limite que le.
  /// disponible. Jamais sur sa propre caisse.
  @POST('/api/v1/cash-boxes/{boxId}/returns/observed')
  Future<CashTransferResult> cashReturnsCreateObserved({
    @Path('boxId') required String boxId,
    @Body() required ObservedCashReturnRequest body,
  });

  /// Annuler, avec une remarque : le titulaire annule une restitution À confirmer ou Contestée ; la direction une restitution Contestée seulement (403.
  /// sinon). Confirmée : 422 `TRANSITION_INTERDITE`. Déjà annulée : 200 sans effet.
  @POST('/api/v1/cash-boxes/{boxId}/returns/{returnId}/cancel')
  Future<CashTransferResult> cashReturnsCancel({
    @Path('boxId') required String boxId,
    @Path('returnId') required String returnId,
    @Body() required CashReturnReasonBody body,
  });

  /// Confirmer la réception (direction) : le montant sort du solde. Jamais par l'auteur (422 `AUTO_CONTROLE_INTERDIT`). Déjà confirmée : 200 sans effet.
  @POST('/api/v1/cash-boxes/{boxId}/returns/{returnId}/confirm')
  Future<CashTransferResult> cashReturnsConfirm({
    @Path('boxId') required String boxId,
    @Path('returnId') required String returnId,
  });

  /// Contester (direction) une restitution À confirmer, avec une remarque obligatoire ; le disponible est rétabli. Déjà contestée : 200 sans effet.
  @POST('/api/v1/cash-boxes/{boxId}/returns/{returnId}/dispute')
  Future<CashTransferResult> cashReturnsDispute({
    @Path('boxId') required String boxId,
    @Path('returnId') required String returnId,
    @Body() required CashReturnReasonBody body,
  });
}

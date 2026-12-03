// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/cancel_cash_funding_body.dart';
import '../models/cash_transfer_result.dart';
import '../models/create_cash_funding_request.dart';
import '../models/dispute_cash_funding_body.dart';

part 'cash_fundings_client.g.dart';

@RestApi()
abstract class CashFundingsClient {
  factory CashFundingsClient(Dio dio, {String? baseUrl}) = _CashFundingsClient;

  /// Alimenter la caisse : statut À confirmer, solde inchangé. Un même `clientId` renvoyé donne 200 et la même alimentation. 422.
  /// `CAISSE_CLOTUREE`, `TITULAIRE_DESACTIVE` ; 400 `DATE_INVALIDE` (date future).
  @POST('/api/v1/cash-boxes/{boxId}/fundings')
  Future<CashTransferResult> cashFundingsCreate({
    @Path('boxId') required String boxId,
    @Body() required CreateCashFundingRequest body,
  });

  /// Annuler (direction), avec un motif, une alimentation À confirmer ou Contestée. Confirmée : 422 `TRANSITION_INTERDITE`. Déjà annulée : 200.
  /// sans effet.
  @POST('/api/v1/cash-boxes/{boxId}/fundings/{fundingId}/cancel')
  Future<CashTransferResult> cashFundingsCancel({
    @Path('boxId') required String boxId,
    @Path('fundingId') required String fundingId,
    @Body() required CancelCashFundingBody body,
  });

  /// « J'ai reçu » (titulaire) : le montant entre dans le solde. Déjà confirmée : 200 sans effet.
  @POST('/api/v1/cash-boxes/{boxId}/fundings/{fundingId}/confirm')
  Future<CashTransferResult> cashFundingsConfirm({
    @Path('boxId') required String boxId,
    @Path('fundingId') required String fundingId,
  });

  /// Contester (titulaire), avec un motif ; depuis À confirmer seulement. Solde inchangé. Déjà contestée : 200 sans effet.
  @POST('/api/v1/cash-boxes/{boxId}/fundings/{fundingId}/dispute')
  Future<CashTransferResult> cashFundingsDispute({
    @Path('boxId') required String boxId,
    @Path('fundingId') required String fundingId,
    @Body() required DisputeCashFundingBody body,
  });
}

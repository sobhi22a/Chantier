// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/create_trade_request.dart';
import '../models/items_response_of_trade_response.dart';
import '../models/trade_response.dart';
import '../models/update_trade_request.dart';

part 'trades_client.g.dart';

@RestApi()
abstract class TradesClient {
  factory TradesClient(Dio dio, {String? baseUrl}) = _TradesClient;

  /// Métiers triés par nom.
  ///
  /// [includeInactive] - Inclure les métiers désactivés.
  @GET('/api/v1/trades')
  Future<ItemsResponseOfTradeResponse> tradesList({
    @Query('includeInactive') bool? includeInactive = false,
  });

  /// Créer un métier. 422 `METIER_EXISTANT`.
  @POST('/api/v1/trades')
  Future<TradeResponse> tradesCreate({
    @Body() required CreateTradeRequest body,
  });

  /// Renommer un métier.
  @PUT('/api/v1/trades/{tradeId}')
  Future<TradeResponse> tradesUpdate({
    @Path('tradeId') required String tradeId,
    @Body() required UpdateTradeRequest body,
  });

  /// Réactiver un métier. Idempotent.
  @POST('/api/v1/trades/{tradeId}/activate')
  Future<TradeResponse> tradesActivate({
    @Path('tradeId') required String tradeId,
  });

  /// Désactiver un métier : il reste sur les personnes qui l'ont mais n'est plus proposé. Idempotent.
  @POST('/api/v1/trades/{tradeId}/deactivate')
  Future<TradeResponse> tradesDeactivate({
    @Path('tradeId') required String tradeId,
  });
}

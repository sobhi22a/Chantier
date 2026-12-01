// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/create_unit_rate_request.dart';
import '../models/items_response_of_unit_rate_response.dart';
import '../models/unit_rate_response.dart';
import '../models/update_unit_rate_request.dart';

part 'unit_rates_client.g.dart';

@RestApi()
abstract class UnitRatesClient {
  factory UnitRatesClient(Dio dio, {String? baseUrl}) = _UnitRatesClient;

  /// Prix par défaut, dans l'ordre des unités.
  @GET('/api/v1/payroll/unit-rates')
  Future<ItemsResponseOfUnitRateResponse> unitRatesList();

  /// Donner un prix à une unité. 422 `PRIX_UNITE_EXISTANT`.
  @POST('/api/v1/payroll/unit-rates')
  Future<UnitRateResponse> unitRatesCreate({
    @Body() required CreateUnitRateRequest body,
  });

  /// Retirer le prix par défaut d'une unité. Idempotent.
  @DELETE('/api/v1/payroll/unit-rates/{unitRateId}')
  Future<void> unitRatesDelete({
    @Path('unitRateId') required String unitRateId,
  });

  /// Changer le prix d'une unité.
  @PUT('/api/v1/payroll/unit-rates/{unitRateId}')
  Future<UnitRateResponse> unitRatesUpdate({
    @Path('unitRateId') required String unitRateId,
    @Body() required UpdateUnitRateRequest body,
  });
}

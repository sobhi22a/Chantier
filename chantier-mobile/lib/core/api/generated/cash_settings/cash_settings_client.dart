// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/cash_settings_response.dart';

part 'cash_settings_client.g.dart';

@RestApi()
abstract class CashSettingsClient {
  factory CashSettingsClient(Dio dio, {String? baseUrl}) = _CashSettingsClient;

  /// Ouverture permise, limites de saisie et listes de motifs ; aucun montant de caisse.
  @GET('/api/v1/settings/cash')
  Future<CashSettingsResponse> cashSettingsGet();
}

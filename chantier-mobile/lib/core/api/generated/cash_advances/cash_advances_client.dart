// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/cash_advances_response.dart';

part 'cash_advances_client.g.dart';

@RestApi()
abstract class CashAdvancesClient {
  factory CashAdvancesClient(Dio dio, {String? baseUrl}) = _CashAdvancesClient;

  /// Avances du mois (par date de dépense) : saisies, à compléter et approuvées dans `total`, rejetées dans `rejectedTotal`, annulées exclues.
  /// `CashBoxes.ViewAll` : toutes les caisses visibles ; un titulaire : les siennes ; sinon 403.
  ///
  /// [month] - Mois `AAAA-MM`, obligatoire.
  ///
  /// [siteId] - Un chantier.
  ///
  /// [holderUserId] - Les caisses d'un chef.
  ///
  /// [tierId] - Une personne.
  ///
  /// [q] - Recherche dans le nom.
  @GET('/api/v1/cash-advances')
  Future<CashAdvancesResponse> cashAdvancesForCash({
    @Query('month') String? month,
    @Query('siteId') String? siteId,
    @Query('holderUserId') String? holderUserId,
    @Query('tierId') String? tierId,
    @Query('q') String? q,
  });

  /// Mêmes avances, toutes caisses confondues, pour la paie (`Payroll.View`). Aucune autre information de la caisse n'est donnée.
  ///
  /// [month] - Mois `AAAA-MM`, obligatoire.
  ///
  /// [siteId] - Un chantier.
  ///
  /// [holderUserId] - Les caisses d'un chef.
  ///
  /// [tierId] - Une personne.
  ///
  /// [q] - Recherche dans le nom.
  @GET('/api/v1/payroll/cash-advances')
  Future<CashAdvancesResponse> cashAdvancesForPayroll({
    @Query('month') String? month,
    @Query('siteId') String? siteId,
    @Query('holderUserId') String? holderUserId,
    @Query('tierId') String? tierId,
    @Query('q') String? q,
  });
}

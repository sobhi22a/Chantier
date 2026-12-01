// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/create_payslip_request.dart';
import '../models/generate_payroll_request.dart';
import '../models/items_response_of_payslip_response.dart';
import '../models/pay_payslip_request.dart';
import '../models/payroll_bonus_request.dart';
import '../models/payroll_bonus_response.dart';
import '../models/payroll_generation_response.dart';
import '../models/payroll_month_response.dart';
import '../models/payroll_person_kind.dart';
import '../models/payroll_tasks_response.dart';
import '../models/payslip_response.dart';
import '../models/set_tier_pay_request.dart';
import '../models/tier_pay_response.dart';
import '../models/update_payslip_request.dart';

part 'payroll_client.g.dart';

@RestApi()
abstract class PayrollClient {
  factory PayrollClient(Dio dio, {String? baseUrl}) = _PayrollClient;

  /// Paie d'un mois : une ligne par personne, avec sa fiche et le travail restant à payer.
  ///
  /// [month] - Mois (`AAAA-MM`).
  ///
  /// [kind] - Ouvriers ou utilisateurs seulement ; absent : tout le monde.
  @GET('/api/v1/payroll')
  Future<PayrollMonthResponse> payrollMonth({
    @Query('month') String? month,
    @Query('kind') PayrollPersonKind? kind,
  });

  /// Prime pour toutes les fiches non payées d'un mois.
  @POST('/api/v1/payroll/bonus')
  Future<PayrollBonusResponse> payrollBonus({
    @Body() required PayrollBonusRequest body,
  });

  /// La paie d'un mois dans un classeur Excel : personnes, totaux et détail des tâches.
  ///
  /// [month] - Mois (`AAAA-MM`).
  ///
  /// [kind] - Ouvriers ou utilisateurs seulement ; absent : tout le monde.
  @GET('/api/v1/payroll/export')
  @DioResponseType(ResponseType.stream)
  Stream<String> payrollExport({
    @Query('month') String? month,
    @Query('kind') PayrollPersonKind? kind,
  });

  /// Fiches pour toutes les personnes réglées qui n'en ont pas pour ce mois.
  @POST('/api/v1/payroll/generate')
  Future<PayrollGenerationResponse> payrollGenerate({
    @Body() required GeneratePayrollRequest body,
  });

  /// Établir une fiche. Une par personne et par mois : si elle existe, elle est renvoyée telle quelle.
  @POST('/api/v1/payroll/payslips')
  Future<PayslipResponse> payrollCreate({
    @Body() required CreatePayslipRequest body,
  });

  /// Supprimer une fiche non payée : ses tâches redeviennent à payer. Idempotent. 422 `FICHE_PAYEE`.
  @DELETE('/api/v1/payroll/payslips/{payslipId}')
  Future<void> payrollDelete({@Path('payslipId') required String payslipId});

  /// Détail d'une fiche.
  @GET('/api/v1/payroll/payslips/{payslipId}')
  Future<PayslipResponse> payrollGet({
    @Path('payslipId') required String payslipId,
  });

  /// Modifier une fiche non payée (absences, prime, retenue) ; ses tâches ne changent pas. 422 `FICHE_PAYEE`.
  @PUT('/api/v1/payroll/payslips/{payslipId}')
  Future<PayslipResponse> payrollUpdate({
    @Path('payslipId') required String payslipId,
    @Body() required UpdatePayslipRequest body,
  });

  /// Marquer payée (définitif). Renvoyer l'appel sur une fiche payée ne change rien.
  @POST('/api/v1/payroll/payslips/{payslipId}/pay')
  Future<PayslipResponse> payrollPay({
    @Path('payslipId') required String payslipId,
    @Body() required PayPayslipRequest body,
  });

  /// Façon de payer une personne.
  @GET('/api/v1/payroll/workers/{tierId}')
  Future<TierPayResponse> payrollGetSettings({
    @Path('tierId') required String tierId,
  });

  /// Régler la paie d'une personne et, au besoin, mettre des tâches sur la fiche d'un mois. 422 `POURCENTAGE_INVALIDE`,.
  /// `FICHE_PAYEE`.
  @PUT('/api/v1/payroll/workers/{tierId}')
  Future<TierPayResponse> payrollSetSettings({
    @Path('tierId') required String tierId,
    @Body() required SetTierPayRequest body,
  });

  /// Fiches d'une personne, les plus récentes d'abord (cinq ans).
  @GET('/api/v1/payroll/workers/{tierId}/payslips')
  Future<ItemsResponseOfPayslipResponse> payrollHistory({
    @Path('tierId') required String tierId,
  });

  /// Tâches d'une personne : ce qui reste à payer, la fiche du mois et l'historique des paiements.
  ///
  /// [tierId] - Personne.
  ///
  /// [month] - Mois (`AAAA-MM`).
  @GET('/api/v1/payroll/workers/{tierId}/tasks')
  Future<PayrollTasksResponse> payrollTasks({
    @Path('tierId') required String tierId,
    @Query('month') String? month,
  });
}

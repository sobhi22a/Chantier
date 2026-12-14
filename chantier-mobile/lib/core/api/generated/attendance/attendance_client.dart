// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/attendance_mark_response.dart';
import '../models/attendance_month_response.dart';
import '../models/payroll_person_kind.dart';
import '../models/set_attendance_request.dart';

part 'attendance_client.g.dart';

@RestApi()
abstract class AttendanceClient {
  factory AttendanceClient(Dio dio, {String? baseUrl}) = _AttendanceClient;

  /// Pointage d'un mois : les personnes de mes chantiers et leurs écarts.
  ///
  /// [month] - Mois (`AAAA-MM`).
  ///
  /// [kind] - Ouvriers ou utilisateurs seulement ; absent : tout le monde.
  @GET('/api/v1/attendance')
  Future<AttendanceMonthResponse> attendanceMonth({
    @Query('month') String? month,
    @Query('kind') PayrollPersonKind? kind,
  });

  /// Remettre la personne présente ce jour-là. Idempotent.
  @DELETE('/api/v1/attendance/{tierId}/{date}')
  Future<void> attendanceDelete({
    @Path('tierId') required String tierId,
    @Path('date') required DateTime date,
  });

  /// Signaler une absence, une demi-journée ou un retard. Renvoyer l'appel ne crée pas de doublon.
  @PUT('/api/v1/attendance/{tierId}/{date}')
  Future<AttendanceMarkResponse> attendanceSet({
    @Path('tierId') required String tierId,
    @Path('date') required DateTime date,
    @Body() required SetAttendanceRequest body,
  });
}

import 'dart:convert';

import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/database/converters/date_only_text.dart';
import 'package:equatable/equatable.dart';

/// Entite de la file d'envoi et du protocole de synchronisation.
const String attendanceEntity = 'attendance';

/// Signalement (valeurs de l'API). Aucune valeur = la personne est presente.
enum AttendanceKind {
  absent('Absent'),
  halfDay('HalfDay'),
  late('Late');

  const AttendanceKind(this.code);

  final String code;

  static AttendanceKind? fromCode(Object? code) {
    for (final value in values) {
      if (value.code == code) return value;
    }
    return null;
  }
}

/// Etat d'une personne a une date : `type` nul = presente, sans motif.
class AttendanceValue extends Equatable {
  AttendanceValue(this.type, [String? note])
    : note = type == null || note == null || note.trim().isEmpty
          ? null
          : note.trim();

  factory AttendanceValue.fromJson(Object? json) => json is Map
      ? AttendanceValue(
          AttendanceKind.fromCode(json['type']),
          json['note'] as String?,
        )
      : AttendanceValue(null);

  final AttendanceKind? type;
  final String? note;

  Map<String, Object?> toJson() => {'type': type?.code, 'note': note};

  @override
  List<Object?> get props => [type, note];
}

/// Une saisie de pointage de la file d'envoi.
class AttendanceOperation {
  const AttendanceOperation({
    required this.row,
    required this.tierId,
    required this.date,
    required this.value,
    required this.base,
  });

  final OutboxRow row;
  final String tierId;
  final DateTime date;

  /// Ce que l'utilisateur a choisi, et ce qu'il voyait au moment de choisir.
  final AttendanceValue value;
  final AttendanceValue base;

  static AttendanceOperation? tryParse(OutboxRow row) {
    if (row.entity != attendanceEntity) return null;
    try {
      final json = jsonDecode(row.payloadJson);
      if (json is! Map) return null;
      final tierId = json['tierId'];
      final date = json['date'];
      if (tierId is! String || date is! String) return null;
      return AttendanceOperation(
        row: row,
        tierId: tierId,
        date: DateOnlyTextConverter.parse(date),
        value: AttendanceValue.fromJson(json),
        base: AttendanceValue.fromJson(json['base']),
      );
    } on FormatException {
      return null;
    }
  }
}

/// Personne a pointer : ouvrier du chantier ou compte affecte.
class AttendancePerson extends Equatable {
  const AttendancePerson({
    required this.tierId,
    required this.fullName,
    this.tradesFr,
    this.tradesAr,
    this.role,
  });

  final String tierId;
  final String fullName;

  /// Metiers (ouvrier).
  final String? tradesFr;
  final String? tradesAr;

  /// Role (compte de l'application).
  final String? role;

  @override
  List<Object?> get props => [tierId, fullName, tradesFr, tradesAr, role];
}

/// Ce que l'ecran affiche pour une personne a une date.
class AttendanceMark extends Equatable {
  const AttendanceMark(
    this.value, {
    this.waiting = false,
    this.toCheck = false,
    this.recordedByName,
  });

  final AttendanceValue value;

  /// Saisie de ce telephone pas encore confirmee par le serveur.
  final bool waiting;

  /// Saisie refusee ou en conflit : l'etat affiche est celui du serveur.
  final bool toCheck;

  final String? recordedByName;

  @override
  List<Object?> get props => [value, waiting, toCheck, recordedByName];
}

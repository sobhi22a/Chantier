import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/database/converters/date_only_text.dart';
import 'package:chantier_mobile/features/sites/data/sync_decoder.dart';

/// Pointage recu par le pull (`data` d'une ligne `attendance`, forme `SyncAttendanceData`).
AttendanceEntryRow attendanceRowFromJson(
  Map<String, Object?> json,
  int version,
) {
  final (tierId, date) = _key(json);
  final id = json['id'];
  final type = json['type'];
  if (id is! String || type is! String) {
    throw const SyncDecodeException('attendance');
  }
  return AttendanceEntryRow(
    id: id,
    tierId: tierId,
    date: date,
    type: type,
    note: json['note'] as String?,
    recordedByName: json['recordedByName'] as String?,
    version: version,
  );
}

/// Etat du serveur renvoye par un envoi (`resource` ou `current`) : il remplace la ligne locale.
/// `type` absent = la personne est presente, la ligne est retiree.
Future<void> applyAttendanceState(AppDatabase db, Object? resource) async {
  if (resource == null) return;
  if (resource is! Map) throw const SyncDecodeException('attendance');
  final json = Map<String, Object?>.from(resource);
  if (json['type'] == null) {
    final (tierId, date) = _key(json);
    await db.attendancesDao.deleteByKey(tierId, date);
    return;
  }
  final version = int.tryParse(json['version'] as String? ?? '');
  if (version == null) throw const SyncDecodeException('attendance');
  await db.attendancesDao.upsertIfNewer(
    attendanceRowFromJson(json, version),
    overwrite: true,
  );
}

(String, DateTime) _key(Map<String, Object?> json) {
  final tierId = json['tierId'];
  final date = json['date'];
  if (tierId is! String || date is! String) {
    throw const SyncDecodeException('attendance');
  }
  try {
    return (tierId, DateOnlyTextConverter.parse(date));
  } on FormatException {
    throw const SyncDecodeException('attendance');
  }
}

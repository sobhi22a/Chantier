import 'dart:convert';

import 'package:chantier_mobile/core/sync/outbox_repository.dart';
import 'package:chantier_mobile/core/utils/client_id.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/database/converters/date_only_text.dart';
import 'package:chantier_mobile/database/tables/outbox_operations.dart';
import 'package:chantier_mobile/features/attendance/domain/attendance_models.dart';
import 'package:chantier_mobile/features/materials/domain/algeria_date.dart';
import 'package:drift/drift.dart';

/// Pointage sur le telephone (ADR 0027) : lecture dans la base locale, saisie par la file d'envoi.
/// La table `attendances` ne contient que l'etat du serveur ; les saisies en attente s'y
/// superposent a l'affichage.
class AttendanceRepository {
  AttendanceRepository({
    required AppDatabase database,
    required OutboxRepository outbox,
    this.onLocalWrite,
    DateTime Function()? now,
    String Function()? newClientId,
  }) : _db = database,
       _outbox = outbox,
       _now = now ?? DateTime.now,
       _newClientId = newClientId ?? generateClientId;

  final AppDatabase _db;
  final OutboxRepository _outbox;
  final void Function()? onLocalWrite;
  final DateTime Function() _now;
  final String Function() _newClientId;

  DateTime get today => AlgeriaDate.today(_now());

  /// Plus ancienne date pointable : le 1er du mois precedent (fenetre envoyee par le serveur).
  DateTime get firstDay => DateTime.utc(today.year, today.month - 1);

  Future<void> purgeOld() => _db.attendancesDao.deleteBefore(firstDay);

  // Drift partage un flux entre requetes de meme texte : chaque flux a le sien.
  /// Ouvriers actifs et comptes affectes au chantier, sans doublon, par nom.
  Stream<List<AttendancePerson>> watchPeople(String siteId) => _db
      .customSelect(
        "SELECT 'attendance.people'",
        readsFrom: {_db.sitePeople, _db.siteMembers},
      )
      .watch()
      .asyncMap((_) async {
        // Lectures ponctuelles : le flux ci-dessus signale deja chaque changement.
        final workers =
            await (_db.select(_db.sitePeople)..where(
                  (t) => t.siteId.equals(siteId) & t.isActive.equals(true),
                ))
                .get();
        final members = await (_db.select(
          _db.siteMembers,
        )..where((t) => t.siteId.equals(siteId))).get();
        final people = <String, AttendancePerson>{
          for (final member in members)
            member.userId: AttendancePerson(
              tierId: member.userId,
              fullName: member.fullName,
              role: member.role,
            ),
        };
        for (final worker in workers) {
          people.putIfAbsent(
            worker.tierId,
            () => AttendancePerson(
              tierId: worker.tierId,
              fullName: worker.fullName,
              tradesFr: worker.tradeNamesFr,
              tradesAr: worker.tradeNamesAr,
            ),
          );
        }
        return people.values.toList()..sort(
          (a, b) =>
              a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()),
        );
      });

  /// Etat affiche de chaque (personne, date) de la periode, saisies en attente comprises.
  Stream<Map<(String, DateTime), AttendanceMark>> watchMarks(
    String userId,
    DateTime from,
    DateTime to,
  ) => _db
      .customSelect(
        "SELECT 'attendance.marks'",
        readsFrom: {_db.attendances, _db.outboxOperations},
      )
      .watch()
      .asyncMap((_) async {
        final rows = await _db.attendancesDao.between(from, to);
        final marks = <(String, DateTime), AttendanceMark>{
          for (final row in rows)
            (row.tierId, row.date): AttendanceMark(
              AttendanceValue(AttendanceKind.fromCode(row.type), row.note),
              recordedByName: row.recordedByName,
            ),
        };
        for (final operation in await _operations(userId)) {
          if (operation.date.isBefore(from) || operation.date.isAfter(to)) {
            continue;
          }
          final key = (operation.tierId, operation.date);
          final current = marks[key] ?? AttendanceMark(AttendanceValue(null));
          final failed = _isFailed(operation.row);
          marks[key] = AttendanceMark(
            failed ? current.value : operation.value,
            waiting: !failed || current.waiting,
            toCheck: failed || current.toCheck,
            recordedByName: failed ? current.recordedByName : null,
          );
        }
        return marks;
      });

  /// Un appui sur un choix : enregistre sur le telephone et mis dans la file d'envoi.
  ///
  /// * une saisie **jamais envoyee** pour la meme personne et date est remplacee ; si on revient a
  ///   l'etat de depart, elle disparait ;
  /// * une saisie **peut-etre deja recue** par le serveur n'est pas modifiee : la nouvelle la suit ;
  /// * une saisie refusee ou en conflit est remplacee par cette nouvelle decision.
  Future<void> record({
    required String userId,
    required String siteId,
    required String tierId,
    required DateTime date,
    required AttendanceValue value,
    required String label,
  }) async {
    if (date.isAfter(today) || date.isBefore(firstDay)) return;
    final written = await _db.transaction(() async {
      final operations = [
        for (final operation in await _operations(userId))
          if (operation.tierId == tierId && operation.date == date) operation,
      ];
      for (final failed in operations.where((o) => _isFailed(o.row))) {
        await _db.outboxDao.deleteOperation(failed.row.id);
      }
      final open = [
        for (final operation in operations)
          if (!_isFailed(operation.row)) operation,
      ];
      final last = open.isEmpty ? null : open.last;
      final replaceable =
          last != null &&
          last.row.status == OutboxStatus.pending &&
          last.row.attempts == 0;

      final AttendanceValue base;
      if (replaceable) {
        base = last.base;
        await _db.outboxDao.deleteOperation(last.row.id);
      } else if (last != null) {
        base = last.value;
      } else {
        final server = await _db.attendancesDao.find(tierId, date);
        base = AttendanceValue(
          AttendanceKind.fromCode(server?.type),
          server?.note,
        );
      }
      if (value == base) return replaceable;

      return _outbox.saveWithOperation(
        operation: OutboxOperationsCompanion.insert(
          clientId: _newClientId(),
          ownerUserId: userId,
          entity: attendanceEntity,
          operation: 'update',
          siteId: Value(siteId),
          label: label,
          payloadJson: jsonEncode({
            'tierId': tierId,
            'date': DateOnlyTextConverter.format(date),
            ...value.toJson(),
            'base': base.toJson(),
          }),
          createdAt: _now().toUtc(),
        ),
        // La table locale garde l'etat du serveur : rien d'autre a ecrire.
        localWrite: () async {},
      );
    });
    if (written) onLocalWrite?.call();
  }

  static bool _isFailed(OutboxRow row) =>
      row.status == OutboxStatus.conflict ||
      row.status == OutboxStatus.rejected;

  Future<List<AttendanceOperation>> _operations(String userId) async => [
    for (final row in await _db.outboxDao.allFor(userId))
      ?AttendanceOperation.tryParse(row),
  ];
}

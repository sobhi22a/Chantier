import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/network/connectivity_monitor.dart';
import 'package:chantier_mobile/core/sync/outbox_repository.dart';
import 'package:chantier_mobile/core/sync/sync_engine.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/database/tables/outbox_operations.dart';
import 'package:chantier_mobile/features/attendance/data/attendance_repository.dart';
import 'package:chantier_mobile/features/attendance/domain/attendance_models.dart';
import 'package:chantier_mobile/features/attendance/presentation/attendance_screen.dart';
import 'package:chantier_mobile/features/cash/data/cash_repository.dart';
import 'package:chantier_mobile/features/materials/data/materials_repository.dart';
import 'package:chantier_mobile/features/sites/data/sites_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/api_json.dart';
import '../../support/fake_sync_remote.dart';
import '../../support/fixtures.dart';
import '../../support/pump_app.dart';
import '../../support/test_database.dart';

class _MockMonitor extends Mock implements ConnectivityMonitor {}

const _user = 'user-a';
const _site = 'site-uv18';
const _tier = 'tier-1';
final _day = DateTime.utc(2026, 11, 24);

Map<String, Object?> _data({
  String? type = 'Absent',
  String? id = 'att-1',
  String version = '900',
}) => {
  'id': id,
  'tierId': _tier,
  'date': '2026-11-24',
  'type': type,
  'note': null,
  'recordedByName': 'Mourad B.',
  'version': type == null ? null : version,
};

SyncPullResponse _page(
  List<Map<String, Object?>> changes, {
  List<Map<String, Object?>> deleted = const [],
}) => SyncPullResponse.fromJson(
  syncPullJson(cursor: '950', changes: changes)..['deleted'] = deleted,
);

void main() {
  late AppDatabase db;
  late AttendanceRepository repository;
  var ids = 0;
  var writes = 0;

  setUp(() async {
    db = createTestDatabase();
    ids = 0;
    writes = 0;
    repository = AttendanceRepository(
      database: db,
      outbox: OutboxRepository(db),
      onLocalWrite: () => writes++,
      now: () => DateTime.utc(2026, 11, 24, 8),
      newClientId: () => 'client-${++ids}',
    );
    await db.sitesDao.upsertIfNewer(siteRow());
    await db.sitePeopleDao.upsertIfNewer(sitePersonRow(tierId: _tier));
  });

  tearDown(() => db.close());

  Future<void> record(AttendanceKind? type, {DateTime? date}) =>
      repository.record(
        userId: _user,
        siteId: _site,
        tierId: _tier,
        date: date ?? _day,
        value: AttendanceValue(type),
        label: 'Yacine T.',
      );

  Future<List<AttendanceOperation>> operations() async => [
    for (final row in await db.outboxDao.allFor(_user))
      ?AttendanceOperation.tryParse(row),
  ];

  Future<AttendanceMark?> mark() async =>
      (await repository.watchMarks(_user, _day, _day).first)[(_tier, _day)];

  group('saisie hors ligne', () {
    test(
      'une saisie non envoyee est remplacee ; revenir a present la retire',
      () async {
        await record(AttendanceKind.absent);
        await record(AttendanceKind.late);

        final open = await operations();
        expect(open, hasLength(1));
        expect(open.single.value.type, AttendanceKind.late);
        expect(open.single.base.type, isNull);
        expect((await mark())!.waiting, isTrue);

        await record(null);
        expect(await operations(), isEmpty);
        expect(writes, 3);
      },
    );

    test(
      'une saisie peut-etre deja recue n\'est pas modifiee : la suivante la suit',
      () async {
        await record(AttendanceKind.absent);
        final first = (await operations()).single;
        await db.outboxDao.markRetry(first.row.id);

        await record(AttendanceKind.halfDay);

        final open = await operations();
        expect(open, hasLength(2));
        expect(open.last.base.type, AttendanceKind.absent);
        expect(open.last.value.type, AttendanceKind.halfDay);
      },
    );

    test(
      'date future ou avant le mois precedent : rien n\'est enregistre',
      () async {
        await record(AttendanceKind.absent, date: DateTime.utc(2026, 11, 25));
        await record(AttendanceKind.absent, date: DateTime.utc(2026, 9, 30));

        expect(await operations(), isEmpty);
      },
    );

    test('une nouvelle decision remplace la saisie en conflit', () async {
      await record(AttendanceKind.late);
      await db.outboxDao.markFailed(
        (await operations()).single.row.id,
        status: OutboxStatus.conflict,
        errorCode: 'CONFLIT_VERSION',
      );
      expect((await mark())!.toCheck, isTrue);

      await record(null);

      expect(await operations(), isEmpty);
    });
  });

  group('synchronisation', () {
    test(
      'le pull ecrit le signalement puis la pierre tombale le retire',
      () async {
        final sites = SitesRepository(db);
        await sites.applyPullPage(
          _page([syncChangeJson('attendance', _data(), version: '900')]),
          ownerUserId: _user,
        );
        expect((await mark())!.value.type, AttendanceKind.absent);
        expect((await mark())!.recordedByName, 'Mourad B.');

        await sites.applyPullPage(
          _page(
            [],
            deleted: [
              {
                'entity': 'attendance',
                'id': 'att-1',
                'siteId': null,
                'version': '960',
              },
            ],
          ),
          ownerUserId: _user,
        );
        expect(await mark(), isNull);
      },
    );

    Future<void> push(SyncPushResult Function(SyncPushOperation) answer) async {
      final monitor = _MockMonitor();
      when(monitor.hasNetworkInterface).thenAnswer((_) async => true);
      final remote = FakeSyncRemote()
        ..pushHandler = (ops) =>
            SyncPushResponse(results: [for (final op in ops) answer(op)]);
      await SyncEngine(
        database: db,
        remote: remote,
        sites: SitesRepository(db),
        materials: MaterialsRepository(
          database: db,
          outbox: OutboxRepository(db),
        ),
        cash: CashRepository(database: db, outbox: OutboxRepository(db)),
        currentUserId: () => _user,
        connectivity: monitor,
      ).run();
    }

    test(
      'applique : l\'operation part et la ligne du serveur est gardee',
      () async {
        await record(AttendanceKind.absent);

        await push(
          (op) => SyncPushResult.fromJson({
            'clientId': op.clientId,
            'status': 'applied',
            'resource': _data(),
          }),
        );

        expect(await operations(), isEmpty);
        expect((await mark())!.value.type, AttendanceKind.absent);
        expect((await mark())!.waiting, isFalse);
      },
    );

    test(
      'conflit : la valeur du serveur est affichee, la saisie reste a verifier',
      () async {
        await record(AttendanceKind.late);

        await push(
          (op) => SyncPushResult.fromJson({
            'clientId': op.clientId,
            'status': 'conflict',
            'code': 'CONFLIT_VERSION',
            'current': _data(),
          }),
        );

        expect((await operations()).single.row.status, OutboxStatus.conflict);
        expect((await mark())!.value.type, AttendanceKind.absent);
        expect((await mark())!.toCheck, isTrue);
      },
    );
  });

  group('ecran', () {
    Future<void> pump(
      WidgetTester tester, {
      Locale locale = const Locale('fr'),
    }) async {
      await tester.pumpWidget(
        testApp(
          locale: locale,
          home: AttendanceScreen(
            repository: repository,
            userId: _user,
            siteId: _site,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    // Les flux Drift laissent un minuteur a la destruction : demontage explicite.
    Future<void> unmount(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 10));
    }

    testWidgets('un appui signale l\'absence et affiche « en attente »', (
      tester,
    ) async {
      await pump(tester);
      expect(findTextContaining('Yacine T.'), findsOneWidget);

      await tester.tap(find.byKey(const Key('mark-tier-1-Absent')));
      await tester.pumpAndSettle();

      expect((await operations()).single.value.type, AttendanceKind.absent);
      // Le flux Drift se rafraichit apres un tour de minuteur.
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(findTextContaining('En attente'), findsOneWidget);
      expect(findTextContaining('Absents : 1'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('arabe, 320 dp et police x2 : aucun debordement', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await record(AttendanceKind.halfDay);
      await pump(tester, locale: const Locale('ar'));

      expect(tester.takeException(), isNull);
      await unmount(tester);
    });
  });
}

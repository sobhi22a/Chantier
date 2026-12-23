import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/team/data/team_remote.dart';
import 'package:chantier_mobile/features/team/presentation/zone_duplicate_sheet.dart';
import 'package:chantier_mobile/features/zones/data/zones_repository.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/fixtures.dart';
import '../../support/pump_app.dart';

class _Remote extends Mock implements TeamRemote {}

class _Zones extends Mock implements ZonesRepository {}

void main() {
  late _Remote remote;
  late _Zones zones;

  setUp(() {
    remote = _Remote();
    zones = _Zones();
    when(() => zones.applyServerZones(any())).thenAnswer((_) async {});
  });

  Future<void> open(
    WidgetTester tester,
    ZoneRow zone, {
    int contained = 102,
    Locale locale = const Locale('fr'),
    ValueChanged<int?>? onResult,
  }) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      testApp(
        locale: locale,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  final result = await showZoneDuplicateSheet(
                    context,
                    remote: remote,
                    zones: zones,
                    siteId: 'site-uv18',
                    zone: zone,
                    containedCount: contained,
                  );
                  onResult?.call(result);
                },
                child: const Text('ouvrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ouvrir'));
    await tester.pumpAndSettle();
  }

  Future<List<ZoneRow>> answerCopy(Invocation _) async => [
    zoneRow(id: 'copie'),
  ];

  void stubDuplicate() => when(
    () => remote.duplicateZone(
      siteId: any(named: 'siteId'),
      zoneId: any(named: 'zoneId'),
      clientId: any(named: 'clientId'),
      block: any(named: 'block'),
      count: any(named: 'count'),
      elevation: any(named: 'elevation'),
    ),
  ).thenAnswer(answerCopy);

  testWidgets('un bloc se copie sous un nouveau nom obligatoire', (
    tester,
  ) async {
    stubDuplicate();
    int? result;
    await open(
      tester,
      zoneRow(roomType: null, roomNumber: null, elevation: null),
      onResult: (value) => result = value,
    );

    expect(find.text('Dupliquer le bloc'), findsOneWidget);
    expect(
      find.text('102 sous-zones seront copiées avec elle.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Dupliquer').last);
    await tester.pumpAndSettle();
    expect(
      find.text('Le nom du nouveau bloc est obligatoire.'),
      findsOneWidget,
    );
    verifyNever(
      () => remote.duplicateZone(
        siteId: any(named: 'siteId'),
        zoneId: any(named: 'zoneId'),
        clientId: any(named: 'clientId'),
        block: any(named: 'block'),
        count: any(named: 'count'),
        elevation: any(named: 'elevation'),
      ),
    );

    await tester.enterText(find.byType(TextField).first, 'Bloc B');
    await tester.tap(find.text('Dupliquer').last);
    await tester.pumpAndSettle();

    verify(
      () => remote.duplicateZone(
        siteId: 'site-uv18',
        zoneId: 'zone-1',
        clientId: any(named: 'clientId'),
        block: 'Bloc B',
        count: null,
        elevation: null,
      ),
    ).called(1);
    verify(() => zones.applyServerZones(any())).called(1);
    expect(result, 1);
  });

  testWidgets(
    'une sous-zone : nombre de copies de 1 a 50 et cote facultative',
    (tester) async {
      stubDuplicate();
      await open(tester, zoneRow(parentId: 'bloc'), contained: 0);

      expect(find.text('Dupliquer la zone'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, '51');
      await tester.tap(find.text('Dupliquer').last);
      await tester.pumpAndSettle();
      expect(
        find.text('Vérifiez le nombre de copies et la cote.'),
        findsWidgets,
      );

      await tester.enterText(find.byType(TextField).first, '3');
      await tester.enterText(find.byType(TextField).last, '6,4');
      await tester.tap(find.text('Dupliquer').last);
      await tester.pumpAndSettle();

      verify(
        () => remote.duplicateZone(
          siteId: 'site-uv18',
          zoneId: 'zone-1',
          clientId: any(named: 'clientId'),
          block: null,
          count: 3,
          elevation: 6.4,
        ),
      ).called(1);
    },
  );

  testWidgets('hors ligne : message clair, rien n\'est range', (tester) async {
    when(
      () => remote.duplicateZone(
        siteId: any(named: 'siteId'),
        zoneId: any(named: 'zoneId'),
        clientId: any(named: 'clientId'),
        block: any(named: 'block'),
        count: any(named: 'count'),
        elevation: any(named: 'elevation'),
      ),
    ).thenThrow(const NetworkApiException());
    await open(tester, zoneRow(parentId: 'bloc'), contained: 0);

    await tester.tap(find.text('Dupliquer').last);
    await tester.pumpAndSettle();

    expect(
      find.text('Connexion requise pour dupliquer ou supprimer une zone.'),
      findsOneWidget,
    );
    verifyNever(() => zones.applyServerZones(any()));
  });
}

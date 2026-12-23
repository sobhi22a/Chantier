import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/team/data/team_remote.dart';
import 'package:chantier_mobile/features/team/domain/zone_structure.dart';
import 'package:chantier_mobile/features/team/presentation/zone_structure_sheet.dart';
import 'package:chantier_mobile/features/zones/data/zones_repository.dart';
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
    WidgetTester tester, {
    ZoneRow? parent,
    Locale locale = const Locale('fr'),
    ValueChanged<int?>? onResult,
    bool canCreateRoomType = false,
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
                  final result = await showZoneStructureSheet(
                    context,
                    remote: remote,
                    zones: zones,
                    siteId: 'site-uv18',
                    parent: parent,
                    parentTitle: parent == null ? null : 'Bloc 01 › Étage 01',
                    canCreateRoomType: canCreateRoomType,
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

  testWidgets('un nouveau bloc propose 6 etages, 4 appartements, 3 chambres', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('Nouveau bloc'), findsOneWidget);
    expect(find.text('Niveau 1'), findsOneWidget);
    expect(find.text('Niveau 3'), findsOneWidget);
    // 1 bloc + 6 + 24 + 72.
    expect(find.text('103 zones seront créées'), findsOneWidget);
  });

  testWidgets('les trois ajouts du back-office sont proposes', (tester) async {
    await open(tester, parent: zoneRow(id: 'z-1'), canCreateRoomType: true);

    expect(
      find.text('Ajouter une zone au même niveau (couloir, douche…)'),
      findsOneWidget,
    );
    expect(find.text("Ajouter un niveau à l'intérieur"), findsOneWidget);
    expect(
      find.text('Nouveau type de zone (couloir, douche, toilettes…)'),
      findsOneWidget,
    );
  });

  testWidgets('sans le droit, pas de nouveau type de zone', (tester) async {
    await open(tester, parent: zoneRow(id: 'z-1'));

    expect(
      find.text('Nouveau type de zone (couloir, douche, toilettes…)'),
      findsNothing,
    );
  });

  testWidgets('une zone au meme niveau est envoyee avec sameLevel', (
    tester,
  ) async {
    when(
      () => remote.createStructure(
        siteId: any(named: 'siteId'),
        clientId: any(named: 'clientId'),
        levels: any(named: 'levels'),
        parentId: any(named: 'parentId'),
        block: any(named: 'block'),
      ),
    ).thenAnswer((_) async => [zoneRow(id: 'z-9')]);
    await open(tester, parent: zoneRow(id: 'z-1'));

    await tester.tap(
      find.text('Ajouter une zone au même niveau (couloir, douche…)'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Niveau 1'), findsOneWidget);
    expect(find.text('Au même niveau que le précédent'), findsOneWidget);
    // 1 chambre + 1 couloir dans la zone : 2 zones, pas 1 + 1 x 1.
    expect(find.text('2 zones seront créées'), findsOneWidget);

    await tester.tap(find.text('Créer les zones'));
    await tester.pumpAndSettle();

    final captured =
        verify(
              () => remote.createStructure(
                siteId: 'site-uv18',
                clientId: any(named: 'clientId'),
                levels: captureAny(named: 'levels'),
                parentId: 'z-1',
                block: null,
              ),
            ).captured.single
            as List<ZoneLevelSpec>;
    expect(captured.map((l) => (l.roomType, l.sameLevel)), [
      ('Bedroom', false),
      ('Corridor', true),
    ]);
  });

  testWidgets('le nom du bloc est obligatoire', (tester) async {
    await open(tester);

    await tester.tap(find.text('Créer les zones'));
    await tester.pumpAndSettle();

    expect(find.text('Le nom du bloc est obligatoire.'), findsOneWidget);
    verifyNever(
      () => remote.createStructure(
        siteId: any(named: 'siteId'),
        clientId: any(named: 'clientId'),
        levels: any(named: 'levels'),
        parentId: any(named: 'parentId'),
        block: any(named: 'block'),
      ),
    );
  });

  testWidgets('envoie les niveaux saisis et range les zones creees', (
    tester,
  ) async {
    final created = [zoneRow(id: 'z-1'), zoneRow(id: 'z-2')];
    when(
      () => remote.createStructure(
        siteId: any(named: 'siteId'),
        clientId: any(named: 'clientId'),
        levels: any(named: 'levels'),
        parentId: any(named: 'parentId'),
        block: any(named: 'block'),
      ),
    ).thenAnswer((_) async => created);
    int? result;
    await open(tester, onResult: (value) => result = value);

    await tester.enterText(find.byType(TextField).first, 'Bloc A');
    await tester.tap(find.text('Créer les zones'));
    await tester.pumpAndSettle();

    final captured =
        verify(
              () => remote.createStructure(
                siteId: 'site-uv18',
                clientId: any(named: 'clientId'),
                levels: captureAny(named: 'levels'),
                parentId: null,
                block: 'Bloc A',
              ),
            ).captured.single
            as List<ZoneLevelSpec>;
    expect(captured.map((l) => (l.roomType, l.count)), [
      ('Floor', 6),
      ('Apartment', 4),
      ('Bedroom', 3),
    ]);
    verify(() => zones.applyServerZones(created)).called(1);
    expect(result, 2);
  });

  testWidgets('sous une zone : pas de nom de bloc, le parent est envoye', (
    tester,
  ) async {
    when(
      () => remote.createStructure(
        siteId: any(named: 'siteId'),
        clientId: any(named: 'clientId'),
        levels: any(named: 'levels'),
        parentId: any(named: 'parentId'),
        block: any(named: 'block'),
      ),
    ).thenAnswer((_) async => const []);
    int? result;
    await open(
      tester,
      parent: zoneRow(id: 'etage-1', roomType: 'Floor', roomNumber: 1),
      onResult: (value) => result = value,
    );

    expect(find.text('Nom du bloc'), findsNothing);
    expect(find.text('Dans : Bloc 01 › Étage 01'), findsOneWidget);

    await tester.tap(find.text('Créer les zones'));
    await tester.pumpAndSettle();

    verify(
      () => remote.createStructure(
        siteId: 'site-uv18',
        clientId: any(named: 'clientId'),
        levels: any(named: 'levels'),
        parentId: 'etage-1',
        block: null,
      ),
    ).called(1);
    expect(result, 0, reason: 'Rien de nouveau : deja cree.');
  });

  testWidgets('trop de zones : bouton bloque et message', (tester) async {
    await open(tester);

    final counts = find.widgetWithText(TextField, '6');
    await tester.enterText(counts, '200');
    await tester.pumpAndSettle();

    expect(
      find.text('Trop de zones : 1 000 au maximum à la fois.'),
      findsWidgets,
    );
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Créer les zones'),
    );
    expect(button.onPressed, isNull);
  });
}

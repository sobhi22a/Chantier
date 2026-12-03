import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/features/team/presentation/team_format.dart';
import 'package:chantier_mobile/features/team/presentation/zones_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';
import '../../support/pump_app.dart';

ZoneWorkerResponse _worker({
  WorkTaskStatus status = WorkTaskStatus.inProgress,
  int progress = 40,
}) => ZoneWorkerResponse(
  zoneId: 'zone-1',
  taskId: 'task-1',
  taskNumber: 'T-001',
  tierId: 'tier-1',
  workerName: 'Karim B.',
  tradeId: 'trade-1',
  tradeNameFr: 'Carreleur',
  tradeNameAr: 'مبلّط',
  quantity: const Quantity(value: 48.5, unit: MeasureUnit.m2),
  status: status,
  progress: progress,
);

void main() {
  Future<void> pumpCard(
    WidgetTester tester, {
    List<ZoneWorkerResponse> workers = const [],
    double? area = 48,
    VoidCallback? onAssign,
    VoidCallback? onDuplicate,
    VoidCallback? onDelete,
    Locale locale = const Locale('fr'),
  }) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      testApp(
        locale: locale,
        home: Scaffold(
          body: SingleChildScrollView(
            child: ZoneCard(
              zone: zoneRow(),
              area: area,
              workers: workers,
              onAssign: onAssign,
              onDuplicate: onDuplicate,
              onDelete: onDelete,
              onProgress: (_) {},
              onComplete: (_) {},
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('cote, local et surface comme sur le web', (tester) async {
    await pumpCard(tester);

    expect(find.text('+3,40 m'), findsOneWidget);
    expect(find.text('Classe 02'), findsOneWidget);
    expect(findTextContaining('48'), findsWidgets);
  });

  testWidgets('ouvrier de la zone : metier, quantite, statut, avancement', (
    tester,
  ) async {
    await pumpCard(tester, workers: [_worker()]);

    expect(findTextContaining('Karim B.'), findsOneWidget);
    expect(findTextContaining('Carreleur'), findsOneWidget);
    expect(findTextContaining('En cours'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('Avancement'), findsOneWidget);
    expect(find.text('Terminer'), findsOneWidget);
  });

  testWidgets('travail termine : plus d\'actions d\'avancement', (
    tester,
  ) async {
    await pumpCard(
      tester,
      workers: [_worker(status: WorkTaskStatus.done, progress: 100)],
    );

    expect(find.text('Avancement'), findsNothing);
    expect(find.text('Terminer'), findsNothing);
  });

  testWidgets('« Ajouter un ouvrier » seulement si l\'action est permise', (
    tester,
  ) async {
    await pumpCard(tester);
    expect(find.text('Ajouter un ouvrier'), findsNothing);

    var called = false;
    await pumpCard(tester, onAssign: () => called = true);
    await tester.tap(find.text('Ajouter un ouvrier'));
    expect(called, isTrue);
  });

  testWidgets('« Dupliquer » et « Supprimer » seulement si permis', (
    tester,
  ) async {
    await pumpCard(tester);
    expect(find.text('Dupliquer'), findsNothing);
    expect(find.text('Supprimer'), findsNothing);

    var duplicated = false;
    var deleted = false;
    await pumpCard(
      tester,
      onDuplicate: () => duplicated = true,
      onDelete: () => deleted = true,
    );
    await tester.tap(find.text('Dupliquer'));
    await tester.tap(find.text('Supprimer'));
    expect(duplicated, isTrue);
    expect(deleted, isTrue);
  });

  testWidgets('arabe : metier en arabe', (tester) async {
    await pumpCard(tester, workers: [_worker()], locale: const Locale('ar'));

    expect(findTextContaining('مبلّط'), findsOneWidget);
  });

  test('quantite saisie : virgule ou point, jamais nulle ni illisible', () {
    expect(parseQuantityInput('48,5'), 48.5);
    expect(parseQuantityInput('48.5'), 48.5);
    expect(parseQuantityInput('0'), isNull);
    expect(parseQuantityInput(''), isNull);
    expect(parseQuantityInput('abc'), isNull);
  });
}

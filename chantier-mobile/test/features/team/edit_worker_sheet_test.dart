import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/features/team/data/team_remote.dart';
import 'package:chantier_mobile/features/team/presentation/new_worker_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_app.dart';

class _Remote extends Mock implements TeamRemote {}

TierResponse _tier({
  String name = 'Ali Benali',
  String? phone = '0550123456',
}) => TierResponse(
  id: 't1',
  fullName: name,
  address: 'Cité 1',
  wilaya: 'Alger',
  commune: 'Bab El Oued',
  note: 'Fiable',
  trades: const [
    TierTradeResponse(tradeId: 'maçon', nameFr: 'Maçon', nameAr: null),
  ],
  isActive: true,
  deactivatedAt: null,
  version: 'v1',
  createdAt: DateTime(2026, 12),
  createdByName: null,
  updatedAt: null,
  updatedByName: null,
  phone: phone,
);

void main() {
  late _Remote remote;
  TierResponse? result;

  setUpAll(() => registerFallbackValue(_tier()));

  setUp(() {
    remote = _Remote();
    result = null;
    when(() => remote.worker('t1')).thenAnswer((_) async => _tier());
    when(() => remote.trades()).thenAnswer(
      (_) async => [
        const TradeResponse(
          id: 'maçon',
          nameFr: 'Maçon',
          nameAr: null,
          isActive: true,
          version: 'v1',
        ),
      ],
    );
  });

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      testApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async => result = await showEditWorkerSheet(
                  context,
                  remote: remote,
                  tierId: 't1',
                ),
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

  testWidgets('prerempli puis enregistre le nouveau nom et telephone', (
    tester,
  ) async {
    when(
      () => remote.updateWorker(
        current: any(named: 'current'),
        fullName: any(named: 'fullName'),
        tradeIds: any(named: 'tradeIds'),
        phone: any(named: 'phone'),
      ),
    ).thenAnswer((_) async => _tier(name: 'Ali Benali Jr'));

    await open(tester);

    expect(find.text('Modifier l\'ouvrier'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Ali Benali'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Ali Benali'),
      'Ali Benali Jr',
    );
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    verify(
      () => remote.updateWorker(
        current: any(named: 'current'),
        fullName: 'Ali Benali Jr',
        tradeIds: ['maçon'],
        phone: '0550123456',
      ),
    ).called(1);
    verifyNever(() => remote.assignToSite(any(), any()));
    expect(result?.fullName, 'Ali Benali Jr');
  });

  testWidgets('refuse un nom vide', (tester) async {
    await open(tester);

    await tester.enterText(find.widgetWithText(TextField, 'Ali Benali'), '');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('Saisissez le nom.'), findsOneWidget);
    verifyNever(
      () => remote.updateWorker(
        current: any(named: 'current'),
        fullName: any(named: 'fullName'),
        tradeIds: any(named: 'tradeIds'),
        phone: any(named: 'phone'),
      ),
    );
  });
}

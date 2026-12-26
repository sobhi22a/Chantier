import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/features/cash/data/cash_follow_remote.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_advances_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_app.dart';

class _MockRemote extends Mock implements CashFollowRemote {}

CashAdvancesResponse _response() => CashAdvancesResponse.fromJson({
  'month': '2026-12',
  'total': 30000,
  'rejectedTotal': 2000,
  'items': [
    {
      'tierId': 't-1',
      'fullName': 'Ali M.',
      'total': 30000,
      'rejectedTotal': 2000,
      'sites': [
        {
          'siteId': 's-1',
          'siteCode': 'ECO-1',
          'total': 30000,
          'rejectedTotal': 2000,
        },
      ],
    },
  ],
});

void main() {
  late _MockRemote remote;

  setUp(() {
    remote = _MockRemote();
    when(
      () => remote.advances(
        month: any(named: 'month'),
        query: any(named: 'query'),
      ),
    ).thenAnswer((_) async => _response());
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(home: CashAdvancesScreen(remote: remote)));
    await tester.pumpAndSettle();
  }

  testWidgets('liste les personnes, leurs chantiers et les totaux du mois', (
    tester,
  ) async {
    await pumpScreen(tester);
    expect(find.textContaining('Ali M.'), findsOneWidget);
    expect(find.textContaining('ECO-1'), findsOneWidget);
    expect(find.text('Total du mois'), findsOneWidget);
    expect(find.textContaining('Rejetées'), findsNWidgets(2));
  });

  testWidgets('change de mois et recherche par nom', (tester) async {
    await pumpScreen(tester);
    final first = verify(
      () => remote.advances(
        month: captureAny(named: 'month'),
        query: any(named: 'query'),
      ),
    )..called(1);
    final month = first.captured.single as String;

    await tester.tap(find.byTooltip('Mois précédent'));
    await tester.pumpAndSettle();
    final second = verify(
      () => remote.advances(
        month: captureAny(named: 'month'),
        query: any(named: 'query'),
      ),
    )..called(1);
    expect(second.captured.single, isNot(month));

    await tester.enterText(find.byType(TextField), 'Ali');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    verify(
      () => remote.advances(
        month: any(named: 'month'),
        query: 'Ali',
      ),
    ).called(1);
  });

  testWidgets('aucune avance : message', (tester) async {
    when(
      () => remote.advances(
        month: any(named: 'month'),
        query: any(named: 'query'),
      ),
    ).thenAnswer(
      (_) async => CashAdvancesResponse.fromJson({
        'month': '2026-12',
        'total': 0,
        'rejectedTotal': 0,
        'items': <Object?>[],
      }),
    );
    await pumpScreen(tester);
    expect(find.text('Aucune avance ce mois-ci.'), findsOneWidget);
  });
}

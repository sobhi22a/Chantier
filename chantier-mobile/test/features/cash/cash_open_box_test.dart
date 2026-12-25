import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/features/cash/data/cash_follow_remote.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_follow_screen.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_open_box_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_app.dart';

class _MockRemote extends Mock implements CashFollowRemote {}

CashEligibleHoldersResponse _eligible({int sites = 1}) =>
    CashEligibleHoldersResponse.fromJson({
      'items': [
        {
          'userId': 'user-chef',
          'fullName': 'Karim B.',
          'sites': [
            for (var i = 1; i <= sites; i++)
              {
                'siteId': 'site-$i',
                'code': 'ECO-$i',
                'name': 'Ecole $i',
                'nameAr': null,
              },
          ],
        },
      ],
    });

CashHoldersResponse _noHolders() => CashHoldersResponse.fromJson({
  'items': <Object?>[],
  'page': 1,
  'pageSize': 50,
  'totalCount': 0,
  'totals': {
    'openBoxCount': 0,
    'receivedAmount': 0,
    'returnedAmount': 0,
    'spentAmount': 0,
    'balance': 0,
    'available': 0,
    'toControlCount': 0,
    'toControlAmount': 0,
    'rejectedAmount': 0,
  },
});

CashBoxDetailResponse _opened() => CashBoxDetailResponse.fromJson({
  'cashBox': {
    'id': 'box-9',
    'clientId': null,
    'number': 'CAI-001',
    'siteId': 'site-1',
    'siteCode': 'ECO-1',
    'siteName': 'Ecole 1',
    'siteNameAr': null,
    'holderUserId': 'user-chef',
    'holderName': 'Karim B.',
    'status': 'Open',
    'openedOn': '2026-12-25',
    'closedAt': null,
    'closedByName': null,
    'lowBalanceThreshold': null,
    'balance': 0,
    'available': 0,
    'pendingFundingAmount': 200000,
    'pendingReturnAmount': 0,
    'receivedAmount': 0,
    'returnedAmount': 0,
    'spentAmount': 0,
    'toControlCount': 0,
    'toControlAmount': 0,
    'rejectedAmount': 0,
    'lastHolderOperationAt': null,
    'marks': <String>['PendingConfirmation'],
    'version': 'v1',
    'createdAt': '2026-12-25T08:00:00Z',
    'createdByName': null,
  },
  'pendingTransfers': <Object?>[],
  'expensesToComplete': <Object?>[],
  'recentlyRejected': <Object?>[],
  'closureBlockers': null,
});

void main() {
  late _MockRemote remote;

  setUp(() {
    remote = _MockRemote();
    when(
      () => remote.holders(
        includeClosed: any(named: 'includeClosed'),
        page: any(named: 'page'),
      ),
    ).thenAnswer((_) async => _noHolders());
    when(() => remote.openingEnabled()).thenAnswer((_) async => true);
    when(remote.eligibleHolders).thenAnswer((_) async => _eligible());
  });

  Future<void> pumpFollow(WidgetTester tester, {bool canOpen = true}) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      testApp(
        home: CashFollowScreen(
          remote: remote,
          canControl: false,
          canOpen: canOpen,
          onOpenBox: (_) async {},
          onOpenExpense: (_, _) async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openSheet(WidgetTester tester) async {
    await tester.tap(find.text('Nouvelle caisse'));
    await tester.pumpAndSettle();
  }

  Future<CashBoxDetailResponse> Function(Invocation) answerOpened() =>
      (_) async => _opened();

  void stubOpen() => when(
    () => remote.openBox(
      clientId: any(named: 'clientId'),
      holderUserId: any(named: 'holderUserId'),
      siteId: any(named: 'siteId'),
      amount: any(named: 'amount'),
      paymentMode: any(named: 'paymentMode'),
      lowBalanceThreshold: any(named: 'lowBalanceThreshold'),
      reference: any(named: 'reference'),
      note: any(named: 'note'),
    ),
  ).thenAnswer(answerOpened());

  testWidgets('sans CashBoxes.Manage : pas de bouton « Nouvelle caisse »', (
    tester,
  ) async {
    await pumpFollow(tester, canOpen: false);

    expect(find.text('Nouvelle caisse'), findsNothing);
  });

  testWidgets('un chef et un chantier possibles : choisis d office', (
    tester,
  ) async {
    await pumpFollow(tester);
    await openSheet(tester);

    expect(find.text('Ouvrir une caisse'), findsOneWidget);
    expect(find.text(Formatters.isolateName('Karim B.')), findsOneWidget);
    expect(find.text('ECO-1 · Ecole 1'), findsOneWidget);
  });

  testWidgets('ouvre la caisse : montant, mode, seuil envoyes, message', (
    tester,
  ) async {
    stubOpen();
    await pumpFollow(tester);
    await openSheet(tester);

    await tester.enterText(find.widgetWithText(TextField, '').first, '200000');
    await tester.tap(find.text('Chèque'));
    await tester.pump();
    await tester.ensureVisible(find.text('Ouvrir la caisse'));
    await tester.tap(find.text('Ouvrir la caisse'));
    await tester.pumpAndSettle();

    final captured = verify(
      () => remote.openBox(
        clientId: captureAny(named: 'clientId'),
        holderUserId: 'user-chef',
        siteId: 'site-1',
        amount: 200000,
        paymentMode: 'Cheque',
        lowBalanceThreshold: null,
        reference: any(named: 'reference'),
        note: any(named: 'note'),
      ),
    ).captured;
    expect(captured.single, isNotEmpty, reason: 'clientId cree a l ouverture');
    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .where((t) => t.startsWith('Caisse ECO-1'))
        .toList();
    expect(texts, hasLength(1));
    expect(texts.single, contains('CAI-001'));
    expect(texts.single, contains('Karim B.'));
    expect(texts.single, contains('Le chef doit confirmer la remise.'));
  });

  testWidgets('sans montant : erreur, rien envoye', (tester) async {
    await pumpFollow(tester);
    await openSheet(tester);

    await tester.ensureVisible(find.text('Ouvrir la caisse'));
    await tester.tap(find.text('Ouvrir la caisse'));
    await tester.pumpAndSettle();

    expect(find.text('Entrez un montant valide, en DZD.'), findsOneWidget);
    verifyNever(
      () => remote.openBox(
        clientId: any(named: 'clientId'),
        holderUserId: any(named: 'holderUserId'),
        siteId: any(named: 'siteId'),
        amount: any(named: 'amount'),
        paymentMode: any(named: 'paymentMode'),
      ),
    );
  });

  testWidgets('deja une caisse ouverte : message du serveur', (tester) async {
    when(
      () => remote.openBox(
        clientId: any(named: 'clientId'),
        holderUserId: any(named: 'holderUserId'),
        siteId: any(named: 'siteId'),
        amount: any(named: 'amount'),
        paymentMode: any(named: 'paymentMode'),
        lowBalanceThreshold: any(named: 'lowBalanceThreshold'),
        reference: any(named: 'reference'),
        note: any(named: 'note'),
      ),
    ).thenThrow(
      const BusinessRuleApiException(status: 422, code: 'CAISSE_DEJA_OUVERTE'),
    );
    await pumpFollow(tester);
    await openSheet(tester);
    await tester.enterText(find.widgetWithText(TextField, '').first, '1000');
    await tester.ensureVisible(find.text('Ouvrir la caisse'));
    await tester.tap(find.text('Ouvrir la caisse'));
    await tester.pumpAndSettle();

    expect(
      find.text('Ce chef a déjà une caisse ouverte sur ce chantier.'),
      findsOneWidget,
    );
  });

  testWidgets('ouverture fermee sur le serveur : message', (tester) async {
    when(() => remote.openingEnabled()).thenAnswer((_) async => false);
    await pumpFollow(tester);
    await openSheet(tester);

    expect(
      find.text("L'ouverture de caisse est fermée sur ce serveur."),
      findsOneWidget,
    );
    expect(find.text('Ouvrir la caisse'), findsNothing);
  });

  test('seuil : vide, 0 et 2 decimales acceptes', () {
    expect(parseCashThresholdInput(''), isNull);
    expect(parseCashThresholdInput('0'), 0);
    expect(parseCashThresholdInput('20 000'), isNull);
    expect(parseCashThresholdInput('20000,5'), 20000.5);
    expect(parseCashThresholdInput('1.234'), isNull);
    expect(parseCashThresholdInput('-1'), isNull);
  });
}

import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/features/cash/data/cash_follow_remote.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_follow_box_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_app.dart';

class _MockRemote extends Mock implements CashFollowRemote {}

Map<String, Object?> _box({
  String status = 'Open',
  String holder = 'user-chef',
  List<String> marks = const [],
  double? threshold,
}) => {
  'id': 'box-1',
  'clientId': null,
  'number': 'CAI-001',
  'siteId': 'site-1',
  'siteCode': 'ECO-1',
  'siteName': 'Ecole 1',
  'siteNameAr': null,
  'holderUserId': holder,
  'holderName': 'Karim B.',
  'status': status,
  'openedOn': '2026-12-20',
  'closedAt': null,
  'closedByName': null,
  'lowBalanceThreshold': threshold,
  'balance': 1000,
  'available': 1000,
  'pendingFundingAmount': 0,
  'pendingReturnAmount': 0,
  'receivedAmount': 1000,
  'returnedAmount': 0,
  'spentAmount': 0,
  'toControlCount': 0,
  'toControlAmount': 0,
  'rejectedAmount': 0,
  'lastHolderOperationAt': null,
  'marks': marks,
  'version': 'v1',
  'createdAt': '2026-12-20T08:00:00Z',
  'createdByName': null,
};

Map<String, Object?> _transfer(String kind, String status) => {
  'id': 'tr-1',
  'cashBoxId': 'box-1',
  'siteId': 'site-1',
  'siteCode': 'ECO-1',
  'clientId': null,
  'clientCreatedAt': null,
  'dispute': null,
  'confirmedAt': null,
  'confirmedByName': null,
  'cancellation': null,
  'number': kind == 'Funding' ? 'ALM-001' : 'RET-001',
  'kind': kind,
  'amount': 5000,
  'date': '2026-12-24',
  'paymentMode': 'Cash',
  'reference': null,
  'note': null,
  'status': status,
  'marks': <String>[],
  'observedByDirection': false,
  'version': 'v1',
  'createdAt': '2026-12-24T08:00:00Z',
  'createdByName': null,
};

CashBoxDetailResponse _detail({
  Map<String, Object?>? box,
  List<Map<String, Object?>> transfers = const [],
  Map<String, Object?>? blockers,
}) => CashBoxDetailResponse.fromJson({
  'cashBox': box ?? _box(),
  'pendingTransfers': transfers,
  'expensesToComplete': <Object?>[],
  'recentlyRejected': <Object?>[],
  'closureBlockers': blockers,
});

PagedResultOfCashLedgerLine _emptyLedger() =>
    PagedResultOfCashLedgerLine.fromJson({
      'items': <Object?>[],
      'page': 1,
      'pageSize': 50,
      'totalCount': 0,
    });

CashTransferResult _result(String kind) => CashTransferResult.fromJson({
  'transfer': _transfer(kind, 'AwaitingConfirmation'),
  'cashBox': _box(),
});

void main() {
  late _MockRemote remote;

  setUpAll(() {
    registerFallbackValue(CashBoxResponse.fromJson(_box()));
    registerFallbackValue(DateTime(2026));
  });

  setUp(() {
    remote = _MockRemote();
    when(
      () => remote.ledger(any(), page: any(named: 'page')),
    ).thenAnswer((_) async => _emptyLedger());
  });

  Future<void> pumpBox(
    WidgetTester tester,
    CashBoxDetailResponse detail, {
    bool canManage = true,
    String userId = 'user-direction',
  }) async {
    when(() => remote.box('box-1')).thenAnswer((_) async => detail);
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      testApp(
        home: CashFollowBoxScreen(
          remote: remote,
          boxId: 'box-1',
          canManage: canManage,
          userId: userId,
          onOpenExpense: (_) async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder inSheet(Finder finder) =>
      find.descendant(of: find.byType(BottomSheet), matching: finder);

  group('droits', () {
    testWidgets(
      'sans CashBoxes.Manage : aucune action, aucune remise à traiter',
      (tester) async {
        await pumpBox(
          tester,
          _detail(transfers: [_transfer('Funding', 'AwaitingConfirmation')]),
          canManage: false,
        );
        expect(find.text('Alimenter'), findsNothing);
        expect(find.text('Constater une restitution'), findsNothing);
        expect(find.text('Clôturer la caisse'), findsNothing);
        expect(find.text("Annuler l'alimentation"), findsNothing);
      },
    );

    testWidgets('avec le droit : alimenter, restitution, seuil, clôturer', (
      tester,
    ) async {
      await pumpBox(tester, _detail());
      expect(find.text('Alimenter'), findsOneWidget);
      expect(find.text('Constater une restitution'), findsOneWidget);
      expect(find.text('Seuil « solde bas »'), findsOneWidget);
      expect(find.text('Clôturer la caisse'), findsOneWidget);
    });

    testWidgets('caisse clôturée : lecture seule', (tester) async {
      await pumpBox(tester, _detail(box: _box(status: 'Closed')));
      expect(find.text('Alimenter'), findsNothing);
      expect(find.text('Clôturer la caisse'), findsNothing);
    });

    testWidgets('chef désactivé : on ne peut plus alimenter', (tester) async {
      await pumpBox(tester, _detail(box: _box(marks: ['HolderDisabled'])));
      expect(find.text('Alimenter'), findsNothing);
      expect(
        find.text(
          'Le chef est désactivé : on ne peut plus alimenter sa caisse.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('sa propre caisse : seulement le seuil', (tester) async {
      await pumpBox(tester, _detail(), userId: 'user-chef');
      expect(find.text('Alimenter'), findsNothing);
      expect(find.text('Constater une restitution'), findsNothing);
      expect(find.text('Clôturer la caisse'), findsNothing);
      expect(find.text('Seuil « solde bas »'), findsOneWidget);
    });
  });

  group('alimenter', () {
    void stubFund() => when(
      () => remote.fund(
        any(),
        clientId: any(named: 'clientId'),
        amount: any(named: 'amount'),
        date: any(named: 'date'),
        paymentMode: any(named: 'paymentMode'),
        reference: any(named: 'reference'),
        note: any(named: 'note'),
      ),
    ).thenAnswer((_) async => _result('Funding'));

    testWidgets(
      'refuse un montant vide, puis envoie montant, mode et clientId',
      (tester) async {
        stubFund();
        await pumpBox(tester, _detail());
        await tester.tap(find.text('Alimenter'));
        await tester.pumpAndSettle();

        await tester.tap(
          inSheet(find.widgetWithText(FilledButton, 'Alimenter')),
        );
        await tester.pumpAndSettle();
        verifyNever(
          () => remote.fund(
            any(),
            clientId: any(named: 'clientId'),
            amount: any(named: 'amount'),
            date: any(named: 'date'),
            paymentMode: any(named: 'paymentMode'),
            reference: any(named: 'reference'),
            note: any(named: 'note'),
          ),
        );

        await tester.enterText(inSheet(find.byType(TextField)).first, '5000');
        await tester.tap(find.text('Chèque'));
        await tester.pumpAndSettle();
        await tester.tap(
          inSheet(find.widgetWithText(FilledButton, 'Alimenter')),
        );
        await tester.pumpAndSettle();

        final call = verify(
          () => remote.fund(
            'box-1',
            clientId: captureAny(named: 'clientId'),
            amount: 5000,
            date: any(named: 'date'),
            paymentMode: 'Cheque',
            reference: any(named: 'reference'),
            note: any(named: 'note'),
          ),
        )..called(1);
        expect(call.captured.single, isA<String>());
        expect(find.textContaining('ALM-001'), findsOneWidget);
      },
    );
  });

  group('restitution constatée', () {
    void stubObserved() => when(
      () => remote.observedReturn(
        any(),
        clientId: any(named: 'clientId'),
        amount: any(named: 'amount'),
        date: any(named: 'date'),
        paymentMode: any(named: 'paymentMode'),
        reasonNote: any(named: 'reasonNote'),
        reference: any(named: 'reference'),
      ),
    ).thenAnswer((_) async => _result('Return'));

    testWidgets('la remarque est obligatoire', (tester) async {
      stubObserved();
      await pumpBox(tester, _detail());
      await tester.tap(find.text('Constater une restitution'));
      await tester.pumpAndSettle();

      await tester.enterText(inSheet(find.byType(TextField)).first, '2000');
      await tester.tap(
        inSheet(find.widgetWithText(FilledButton, 'Constater une restitution')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Une remarque est obligatoire.'), findsOneWidget);
      verifyNever(
        () => remote.observedReturn(
          any(),
          clientId: any(named: 'clientId'),
          amount: any(named: 'amount'),
          date: any(named: 'date'),
          paymentMode: any(named: 'paymentMode'),
          reasonNote: any(named: 'reasonNote'),
          reference: any(named: 'reference'),
        ),
      );

      await tester.enterText(
        inSheet(find.byType(TextField)).last,
        'Chef absent, argent remis au bureau',
      );
      await tester.tap(
        inSheet(find.widgetWithText(FilledButton, 'Constater une restitution')),
      );
      await tester.pumpAndSettle();
      verify(
        () => remote.observedReturn(
          'box-1',
          clientId: any(named: 'clientId'),
          amount: 2000,
          date: any(named: 'date'),
          paymentMode: 'Cash',
          reasonNote: 'Chef absent, argent remis au bureau',
          reference: any(named: 'reference'),
        ),
      ).called(1);
    });
  });

  group('seuil', () {
    testWidgets('règle puis retire le seuil', (tester) async {
      when(() => remote.setThreshold(any(), any())).thenAnswer(
        (_) async => CashBoxResponse.fromJson(_box(threshold: 50000)),
      );
      await pumpBox(tester, _detail());
      await tester.tap(find.text('Seuil « solde bas »'));
      await tester.pumpAndSettle();
      await tester.enterText(inSheet(find.byType(TextField)).first, '50000');
      await tester.tap(inSheet(find.widgetWithText(FilledButton, 'Confirmer')));
      await tester.pumpAndSettle();
      verify(() => remote.setThreshold(any(), 50000)).called(1);
      expect(find.text('Seuil enregistré.'), findsOneWidget);
    });

    testWidgets('un champ vide retire le seuil', (tester) async {
      when(
        () => remote.setThreshold(any(), any()),
      ).thenAnswer((_) async => CashBoxResponse.fromJson(_box()));
      await pumpBox(tester, _detail(box: _box(threshold: 50000)));
      await tester.tap(find.text('Seuil « solde bas »'));
      await tester.pumpAndSettle();
      await tester.enterText(inSheet(find.byType(TextField)).first, '');
      await tester.tap(inSheet(find.widgetWithText(FilledButton, 'Confirmer')));
      await tester.pumpAndSettle();
      verify(() => remote.setThreshold(any(), null)).called(1);
    });
  });

  group('clôture', () {
    testWidgets('dit ce qui bloque et empêche de clôturer', (tester) async {
      await pumpBox(
        tester,
        _detail(
          blockers: {
            'balance': 1000,
            'pendingTransfers': ['ALM-002'],
            'expensesToControl': ['DEC-004'],
          },
        ),
      );
      await tester.tap(find.text('Clôturer la caisse'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Solde à régler'), findsOneWidget);
      expect(find.textContaining('ALM-002'), findsOneWidget);
      expect(find.textContaining('DEC-004'), findsOneWidget);
      final confirm = tester.widget<FilledButton>(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(FilledButton),
        ),
      );
      expect(confirm.onPressed, isNull);
    });

    testWidgets('clôture quand plus rien ne bloque', (tester) async {
      when(() => remote.closeBox('box-1')).thenAnswer((_) async {});
      await pumpBox(
        tester,
        _detail(
          box: _box()..['balance'] = 0,
          blockers: {
            'balance': 0,
            'pendingTransfers': <String>[],
            'expensesToControl': <String>[],
          },
        ),
      );
      await tester.tap(find.text('Clôturer la caisse'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(FilledButton),
        ),
      );
      await tester.pumpAndSettle();
      verify(() => remote.closeBox('box-1')).called(1);
      expect(find.text('Caisse clôturée.'), findsOneWidget);
    });
  });

  group('remises en cours', () {
    testWidgets('annule une alimentation avec une remarque', (tester) async {
      when(
        () => remote.cancelFunding('box-1', 'tr-1', note: any(named: 'note')),
      ).thenAnswer((_) async {});
      await pumpBox(
        tester,
        _detail(transfers: [_transfer('Funding', 'AwaitingConfirmation')]),
      );
      await tester.tap(find.text("Annuler l'alimentation"));
      await tester.pumpAndSettle();
      await tester.tap(
        inSheet(find.widgetWithText(FilledButton, "Annuler l'alimentation")),
      );
      await tester.pumpAndSettle();
      expect(find.text('Une remarque est obligatoire.'), findsOneWidget);
      await tester.enterText(inSheet(find.byType(TextField)).first, 'Erreur');
      await tester.tap(
        inSheet(find.widgetWithText(FilledButton, "Annuler l'alimentation")),
      );
      await tester.pumpAndSettle();
      verify(
        () => remote.cancelFunding('box-1', 'tr-1', note: 'Erreur'),
      ).called(1);
    });

    testWidgets('confirme une restitution du chef', (tester) async {
      when(
        () => remote.confirmReturn('box-1', 'tr-1'),
      ).thenAnswer((_) async {});
      await pumpBox(
        tester,
        _detail(transfers: [_transfer('Return', 'AwaitingConfirmation')]),
      );
      await tester.tap(find.text('Confirmer la réception'));
      await tester.pumpAndSettle();
      verify(() => remote.confirmReturn('box-1', 'tr-1')).called(1);
      expect(find.text('Restitution confirmée.'), findsOneWidget);
    });

    testWidgets('conteste une restitution avec une remarque', (tester) async {
      when(
        () => remote.disputeReturn('box-1', 'tr-1', note: any(named: 'note')),
      ).thenAnswer((_) async {});
      await pumpBox(
        tester,
        _detail(transfers: [_transfer('Return', 'AwaitingConfirmation')]),
      );
      await tester.tap(find.text('Contester'));
      await tester.pumpAndSettle();
      await tester.enterText(
        inSheet(find.byType(TextField)).first,
        'Montant faux',
      );
      await tester.tap(inSheet(find.widgetWithText(FilledButton, 'Contester')));
      await tester.pumpAndSettle();
      verify(
        () => remote.disputeReturn('box-1', 'tr-1', note: 'Montant faux'),
      ).called(1);
    });

    testWidgets("n'annule pas une restitution à confirmer", (tester) async {
      await pumpBox(
        tester,
        _detail(transfers: [_transfer('Return', 'AwaitingConfirmation')]),
      );
      expect(find.text('Annuler la restitution'), findsNothing);
    });

    testWidgets('annule une restitution contestée', (tester) async {
      await pumpBox(
        tester,
        _detail(transfers: [_transfer('Return', 'Disputed')]),
      );
      expect(find.text('Annuler la restitution'), findsOneWidget);
    });
  });
}

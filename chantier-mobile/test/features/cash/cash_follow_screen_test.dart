import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/features/cash/data/cash_follow_remote.dart';
import 'package:chantier_mobile/features/cash/data/cash_photo_viewer.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_follow_expense_screen.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_follow_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_app.dart';

class _MockRemote extends Mock implements CashFollowRemote {}

class _MockViewer extends Mock implements CashPhotoViewer {}

Map<String, Object?> _boxJson() => {
  'id': 'box-1',
  'clientId': null,
  'number': 'CAI-001',
  'siteId': 'site-1',
  'siteCode': 'ECO',
  'siteName': 'Ecole',
  'siteNameAr': null,
  'holderUserId': 'user-chef',
  'holderName': 'Karim',
  'status': 'Open',
  'openedOn': '2026-12-01',
  'closedAt': null,
  'closedByName': null,
  'lowBalanceThreshold': null,
  'balance': 12500.5,
  'available': 12000,
  'pendingFundingAmount': 0,
  'pendingReturnAmount': 0,
  'receivedAmount': 20000,
  'returnedAmount': 0,
  'spentAmount': 7499.5,
  'toControlCount': 1,
  'toControlAmount': 3500,
  'rejectedAmount': 0,
  'lastHolderOperationAt': null,
  'marks': <String>[],
  'version': 'v1',
  'createdAt': '2026-12-01T08:00:00Z',
  'createdByName': null,
};

CashHoldersResponse _holders() => CashHoldersResponse.fromJson({
  'items': [
    {
      'holderUserId': 'user-chef',
      'holderName': 'Karim',
      'openBoxCount': 1,
      'receivedAmount': 20000,
      'returnedAmount': 0,
      'spentAmount': 7499.5,
      'balance': 12500.5,
      'available': 12000,
      'toControlCount': 1,
      'toControlAmount': 3500,
      'rejectedAmount': 0,
      'marks': <String>[],
      'boxes': [_boxJson()],
    },
  ],
  'page': 1,
  'pageSize': 50,
  'totalCount': 1,
  'totals': {
    'openBoxCount': 1,
    'receivedAmount': 20000,
    'returnedAmount': 0,
    'spentAmount': 7499.5,
    'balance': 12500.5,
    'available': 12000,
    'toControlCount': 1,
    'toControlAmount': 3500,
    'rejectedAmount': 0,
  },
});

CashExpenseDetailResponse _expense({String holder = 'user-chef'}) =>
    CashExpenseDetailResponse.fromJson({
      'id': 'exp-1',
      'clientId': null,
      'clientCreatedAt': null,
      'cashBoxId': 'box-1',
      'siteId': 'site-1',
      'siteCode': 'ECO',
      'holderUserId': holder,
      'holderName': 'Karim',
      'number': 'DEC-001',
      'amount': 3500,
      'date': '2026-12-02',
      'categoryId': 'cat-1',
      'categoryNameFr': 'Transport',
      'categoryNameAr': null,
      'tierId': null,
      'beneficiaryName': null,
      'note': null,
      'noProofReasonCode': 'ReceiptLost',
      'status': 'Submitted',
      'review': null,
      'holderReply': null,
      'cancellation': null,
      'movedTo': null,
      'movedFrom': null,
      'photoCount': 0,
      'pendingPhotoCount': 0,
      'photos': <Object>[],
      'history': <Object>[],
      'marks': ['NoProof'],
      'version': 'v1',
      'createdAt': '2026-12-02T08:00:00Z',
      'createdByName': null,
      'updatedAt': null,
      'updatedByName': null,
    });

CashBoxDetailResponse _boxDetail() => CashBoxDetailResponse.fromJson({
  'cashBox': _boxJson(),
  'pendingTransfers': <Object>[],
  'expensesToComplete': <Object>[],
  'recentlyRejected': <Object>[],
  'closureBlockers': null,
});

void main() {
  late _MockRemote remote;

  setUpAll(() => registerFallbackValue(_expense()));

  setUp(() {
    remote = _MockRemote();
    when(
      () => remote.holders(includeClosed: false, page: 1),
    ).thenAnswer((_) async => _holders());
    when(
      () => remote.expense('box-1', 'exp-1'),
    ).thenAnswer((_) async => _expense());
    when(() => remote.box('box-1')).thenAnswer((_) async => _boxDetail());
    when(() => remote.approve(any())).thenAnswer((_) async {});
  });

  Future<void> pumpList(WidgetTester tester, {required bool canControl}) async {
    await tester.pumpWidget(
      testApp(
        home: CashFollowScreen(
          remote: remote,
          canControl: canControl,
          onOpenBox: (_) async {},
          onOpenExpense: (_, _) async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pumpExpense(
    WidgetTester tester, {
    String userId = 'user-direction',
    bool canControl = true,
  }) async {
    await tester.pumpWidget(
      testApp(
        home: CashFollowExpenseScreen(
          remote: remote,
          viewer: _MockViewer(),
          boxId: 'box-1',
          expenseId: 'exp-1',
          userId: userId,
          canControl: canControl,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('soldes par chef ; pas d onglet de controle sans le droit', (
    tester,
  ) async {
    await pumpList(tester, canControl: false);

    expect(
      findTextContaining('${Formatters.decimal('12500.50')} DZD'),
      findsWidgets,
    );
    expect(findTextContaining('Karim'), findsOneWidget);
    expect(find.text('À contrôler'), findsNothing);
  });

  testWidgets('la direction approuve une depense', (tester) async {
    await pumpExpense(tester);

    await tester.tap(find.text('Approuver'));
    await tester.pumpAndSettle();

    verify(() => remote.approve(any())).called(1);
  });

  testWidgets('aucune action sur sa propre depense ni sans le droit', (
    tester,
  ) async {
    await pumpExpense(tester, userId: 'user-chef');
    expect(find.text('Approuver'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await pumpExpense(tester, canControl: false);
    expect(find.text('Approuver'), findsNothing);
    expect(find.text('Rejeter'), findsNothing);
  });
}

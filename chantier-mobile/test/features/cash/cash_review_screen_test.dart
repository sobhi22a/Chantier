import 'package:chantier_mobile/core/sync/outbox_repository.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/database/tables/outbox_operations.dart';
import 'package:chantier_mobile/features/cash/data/cash_repository.dart';
import 'package:chantier_mobile/features/cash/domain/cash_operations.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_review_screen.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';
import '../../support/pump_app.dart';
import '../../support/test_database.dart';

/// Test de widget qui, a la fin, demonte l'ecran et laisse partir les minuteurs de Drift.
void screenTest(String name, Future<void> Function(WidgetTester tester) body) =>
    testWidgets(name, (tester) async {
      await body(tester);
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    });

const _user = 'user-chef';

void main() {
  late AppDatabase db;
  late OutboxRepository outbox;
  late CashRepository repository;
  final calls = <String>[];

  setUp(() async {
    db = createTestDatabase();
    outbox = OutboxRepository(db);
    repository = CashRepository(database: db, outbox: outbox);
    calls.clear();
    await db.cashCategoriesDao.upsertIfNewer(cashCategoryRow());
    await db.cashCategoriesDao.upsertIfNewer(
      cashCategoryRow(id: 'cat-autre', nameFr: 'Autre'),
    );
  });
  tearDown(() => db.close());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump();
    }
  }

  Future<void> open(WidgetTester tester, int operationId) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      testApp(
        home: CashReviewScreen(
          userId: _user,
          operationId: operationId,
          outbox: outbox,
          repository: repository,
          onRedoExpense: (expense, draft, op) =>
              calls.add('redo ${draft.amount}'),
          onCorrectExpenseCreate: (draft, op) =>
              calls.add('correct-expense ${draft.amount}'),
          onCorrectReturnCreate: (draft, op) =>
              calls.add('correct-return ${draft.amount}'),
        ),
      ),
    );
    await tester.pump();
    await settle(tester);
  }

  screenTest(
    'depense refusee a la creation : « Corriger ma saisie », pas de version serveur',
    (tester) async {
      await repository.createExpense(
        clientId: 'c-1',
        cashBoxId: 'box-1',
        siteId: 'site-uv18',
        userId: _user,
        holderName: 'Mourad B.',
        draft: CashExpenseDraft(
          amount: Decimal.parse('3500.00'),
          date: DateTime.utc(2026, 11, 10),
          categoryId: 'cat-materiaux',
          note: 'Ciment',
        ),
        label: 'x',
        photoLabel: 'Justificatif',
        maxPhotos: 5,
      );
      final op = (await db.outboxDao.getByClientId('c-1'))!;
      await db.outboxDao.markFailed(
        op.id,
        status: OutboxStatus.rejected,
        errorCode: 'VALIDATION',
      );

      await open(tester, op.id);

      expect(find.text('À vérifier'), findsOneWidget);
      expect(find.text('Corriger ma saisie'), findsOneWidget);
      expect(find.text('Version du serveur'), findsNothing);
      expect(find.textContaining('Matériaux'), findsOneWidget);

      await tester.tap(find.text('Corriger ma saisie'));
      await tester.pump();
      expect(calls, ['correct-expense 3500']);
    },
  );

  screenTest(
    'depense connue du serveur, conflit de version : champ signale, « Refaire ma modification »',
    (tester) async {
      final stored = cashExpenseRow(
        id: 'srv-1',
        status: 'Submitted',
        amount: '3500.00',
        categoryId: 'cat-materiaux',
        isPending: false,
        version: 5,
      );
      await db.cashExpensesDao.upsertIfNewer(stored);
      final view = (await tester.runAsync(
        () => repository.watchExpense('srv-1', _user).first,
      ))!;
      await repository.editExpense(
        view: view,
        draft: CashExpenseDraft(
          amount: Decimal.parse('4200.00'),
          date: stored.date,
          categoryId: 'cat-materiaux',
        ),
        userId: _user,
        clientId: 'c-edit-1',
        label: 'x',
      );
      final op = (await db.outboxDao.getByClientId('c-edit-1'))!;
      await db.outboxDao.markFailed(
        op.id,
        status: OutboxStatus.conflict,
        errorCode: 'CONFLIT_VERSION',
        conflictJson: '{"status":"Approved","amount":3500}',
        conflictFields: '["amount"]',
      );

      await open(tester, op.id);

      expect(
        find.text('Champs en désaccord : Montant'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.warning_amber), findsNWidgets(2));
      expect(find.text('Refaire ma modification'), findsOneWidget);

      await tester.tap(find.text('Refaire ma modification'));
      await tester.pump();
      expect(calls, ['redo 4200']);
    },
  );

  screenTest(
    'depense approuvee entre-temps : conflit de version mais non editable, pas de « Refaire »',
    (tester) async {
      final stored = cashExpenseRow(
        id: 'srv-2',
        status: 'Submitted',
        amount: '3500.00',
        categoryId: 'cat-materiaux',
        isPending: false,
        version: 5,
      );
      await db.cashExpensesDao.upsertIfNewer(stored);
      final view = (await tester.runAsync(
        () => repository.watchExpense('srv-2', _user).first,
      ))!;
      await repository.editExpense(
        view: view,
        draft: CashExpenseDraft(
          amount: Decimal.parse('4200.00'),
          date: stored.date,
          categoryId: 'cat-materiaux',
        ),
        userId: _user,
        clientId: 'c-edit-2',
        label: 'x',
      );
      final op = (await db.outboxDao.getByClientId('c-edit-2'))!;
      await db.outboxDao.markFailed(
        op.id,
        status: OutboxStatus.conflict,
        errorCode: 'CONFLIT_VERSION',
      );
      // Entre-temps, le controleur a approuve la depense : plus editable.
      await db.cashExpensesDao.upsertIfNewer(
        stored.copyWith(status: 'Approved', version: 6),
        overwrite: true,
      );

      await open(tester, op.id);

      expect(find.text('Refaire ma modification'), findsNothing);
      expect(find.text('Garder la version du serveur'), findsOneWidget);
    },
  );

  screenTest(
    'restitution refusee a la creation : « Corriger ma saisie »',
    (tester) async {
      await repository.createReturn(
        clientId: 'r-1',
        cashBoxId: 'box-1',
        siteId: 'site-uv18',
        userId: _user,
        amount: Decimal.parse('5000.00'),
        date: DateTime.utc(2026, 11, 12),
        paymentMode: 'Cash',
        label: 'x',
      );
      final op = (await db.outboxDao.getByClientId('r-1'))!;
      await db.outboxDao.markFailed(
        op.id,
        status: OutboxStatus.rejected,
        errorCode: 'VALIDATION',
      );

      await open(tester, op.id);

      expect(find.text('Corriger ma saisie'), findsOneWidget);
      await tester.tap(find.text('Corriger ma saisie'));
      await tester.pump();
      expect(calls, ['correct-return 5000']);
    },
  );

  screenTest(
    'confirmation de remise refusee : votre action affichee, seul « Garder la version du serveur »',
    (tester) async {
      final stored = cashTransferRow(
        id: 'srv-t-1',
        kind: 'Funding',
        status: 'AwaitingConfirmation',
        isPending: false,
      );
      await db.cashTransfersDao.upsertIfNewer(stored);
      final view = (await tester.runAsync(
        () => repository.watchTransfer('srv-t-1', _user).first,
      ))!;
      await repository.confirmFunding(
        view: view,
        userId: _user,
        clientId: 't-confirm-1',
        label: 'x',
      );
      final op = (await db.outboxDao.getByClientId('t-confirm-1'))!;
      await db.outboxDao.markFailed(
        op.id,
        status: OutboxStatus.rejected,
        errorCode: 'TRANSITION_INTERDITE',
      );

      await open(tester, op.id);

      expect(find.textContaining('Votre action : confirmer'), findsOneWidget);
      expect(find.text('Corriger ma saisie'), findsNothing);
      expect(find.text('Refaire ma modification'), findsNothing);
      expect(find.text('Garder la version du serveur'), findsOneWidget);
    },
  );

  screenTest(
    '« Garder la version du serveur » : confirmation, puis la saisie refusee est abandonnee',
    (tester) async {
      await repository.createExpense(
        clientId: 'c-2',
        cashBoxId: 'box-1',
        siteId: 'site-uv18',
        userId: _user,
        holderName: 'Mourad B.',
        draft: CashExpenseDraft(
          amount: Decimal.parse('1000.00'),
          date: DateTime.utc(2026, 11, 10),
          categoryId: 'cat-materiaux',
        ),
        label: 'x',
        photoLabel: 'Justificatif',
        maxPhotos: 5,
      );
      final op = (await db.outboxDao.getByClientId('c-2'))!;
      await db.outboxDao.markFailed(
        op.id,
        status: OutboxStatus.rejected,
        errorCode: 'VALIDATION',
      );

      await open(tester, op.id);
      await tester.tap(find.text('Abandonner'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(FilledButton, 'Garder la version du serveur'),
      );
      await tester.pumpAndSettle();
      await settle(tester);

      expect(
        await tester.runAsync(() => db.outboxDao.allFor(_user)),
        isEmpty,
      );
      expect(
        await tester.runAsync(() => db.cashExpensesDao.getById('c-2')),
        isNull,
      );
    },
  );

  screenTest('saisie deja traitee : message clair', (tester) async {
    await open(tester, 999);
    expect(find.text("Cette saisie n'est plus à vérifier."), findsOneWidget);
  });
}

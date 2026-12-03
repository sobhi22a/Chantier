import 'package:chantier_mobile/core/sync/outbox_repository.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/cash/data/cash_repository.dart';
import 'package:chantier_mobile/features/cash/domain/cash_expense_overlay.dart';
import 'package:chantier_mobile/features/cash/domain/cash_transfer_overlay.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_box_detail_cubit.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_box_detail_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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

void main() {
  late AppDatabase db;
  late CashRepository repository;

  setUp(() {
    db = createTestDatabase();
    repository = CashRepository(database: db, outbox: OutboxRepository(db));
  });
  tearDown(() => db.close());

  Future<void> pumpScreen(
    WidgetTester tester, {
    VoidCallback? onNewExpense,
    void Function(CashExpenseView view)? onOpenExpense,
    VoidCallback? onNewReturn,
    void Function(CashTransferView view)? onOpenTransfer,
  }) async {
    await tester.pumpWidget(
      testApp(
        home: BlocProvider(
          create: (_) => CashBoxDetailCubit(
            repository: repository,
            cashBoxId: 'box-1',
            userId: 'user-chef',
          ),
          child: CashBoxDetailScreen(
            onNewExpense: onNewExpense,
            onOpenExpense: onOpenExpense ?? (_) {},
            onNewReturn: onNewReturn,
            onOpenTransfer: onOpenTransfer ?? (_) {},
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  screenTest('solde, depenses et remises de la caisse', (tester) async {
    await db.into(db.cashBoxes).insert(cashBoxRow().toCompanion(true));
    await db.into(db.cashExpenses).insert(cashExpenseRow().toCompanion(true));
    await db.into(db.cashTransfers).insert(cashTransferRow().toCompanion(true));

    await pumpScreen(tester);

    // Le numero apparait a la fois dans le titre et dans le resume.
    expect(find.text('CAI-001'), findsNWidgets(2));
    expect(find.text('DEC-001'), findsOneWidget);
    expect(find.text('Remise reçue'), findsOneWidget);
  });

  screenTest('bouton « Nouvelle depense » absent sur une caisse fermee', (
    tester,
  ) async {
    await db.into(db.cashBoxes).insert(
      cashBoxRow(status: 'Closed').toCompanion(true),
    );

    // Meme fourni par l'appelant : la caisse fermee ne propose jamais de nouvelle depense.
    await pumpScreen(tester, onNewExpense: () {});

    expect(find.text('Nouvelle dépense'), findsNothing);
  });

  screenTest('un appui sur une depense ouvre son detail', (tester) async {
    await db.into(db.cashBoxes).insert(cashBoxRow().toCompanion(true));
    await db.into(db.cashExpenses).insert(cashExpenseRow().toCompanion(true));
    CashExpenseView? opened;

    await pumpScreen(tester, onOpenExpense: (view) => opened = view);
    await tester.tap(find.text('DEC-001'));
    await tester.pump();

    expect(opened?.id, 'expense-1');
  });

  screenTest('bouton « Nouvelle restitution » absent sur une caisse fermee', (
    tester,
  ) async {
    await db.into(db.cashBoxes).insert(
      cashBoxRow(status: 'Closed').toCompanion(true),
    );

    await pumpScreen(tester, onNewReturn: () {});

    expect(find.text('Nouvelle restitution'), findsNothing);
  });

  screenTest('un appui sur une remise ouvre son detail', (tester) async {
    await db.into(db.cashBoxes).insert(cashBoxRow().toCompanion(true));
    await db.into(
      db.cashTransfers,
    ).insert(cashTransferRow().toCompanion(true));
    CashTransferView? opened;

    await pumpScreen(tester, onOpenTransfer: (view) => opened = view);
    await tester.tap(find.text('Remise reçue'));
    await tester.pump();

    expect(opened?.id, 'transfer-1');
  });
}

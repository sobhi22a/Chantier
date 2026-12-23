import 'package:chantier_mobile/core/sync/outbox_repository.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/cash/data/cash_repository.dart';
import 'package:chantier_mobile/features/cash/domain/cash_operations.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_transfer_detail_cubit.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_transfer_detail_screen.dart';
import 'package:flutter/material.dart';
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

/// Bouton plein (y compris `FilledButton.icon`, dont le type exact est un sous-type) portant [text].
Finder filledButton(String text) => find.ancestor(
  of: find.text(text),
  matching: find.byWidgetPredicate((widget) => widget is FilledButton),
);

void main() {
  late AppDatabase db;
  late CashRepository repository;

  setUp(() {
    db = createTestDatabase();
    repository = CashRepository(database: db, outbox: OutboxRepository(db));
  });
  tearDown(() => db.close());

  Future<List<OutboxRow>> queue() => db.outboxDao.allFor('user-chef');

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20 && tester.binding.hasScheduledFrame; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump();
    }
  }

  Future<void> pumpDetail(WidgetTester tester) async {
    await tester.pumpWidget(
      testApp(
        home: BlocProvider(
          create: (_) => CashTransferDetailCubit(
            repository: repository,
            transferId: 'transfer-1',
            userId: 'user-chef',
          ),
          child: CashTransferDetailScreen(
            userId: 'user-chef',
            repository: repository,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  screenTest('alimentation a confirmer : confirmer et contester proposes', (
    tester,
  ) async {
    await db
        .into(db.cashTransfers)
        .insert(
          cashTransferRow(
            kind: 'Funding',
            status: 'AwaitingConfirmation',
          ).toCompanion(true),
        );

    await pumpDetail(tester);

    expect(find.text('Confirmer'), findsOneWidget);
    expect(find.text('Contester'), findsOneWidget);
    expect(find.text('Annuler'), findsNothing);
  });

  screenTest('confirmer : operation en file', (tester) async {
    await db
        .into(db.cashTransfers)
        .insert(
          cashTransferRow(
            kind: 'Funding',
            status: 'AwaitingConfirmation',
          ).toCompanion(true),
        );

    await pumpDetail(tester);
    await tester.tap(find.text('Confirmer'));
    await tester.pump();
    await settle(tester);

    final ops = await queue();
    expect(ops, hasLength(1));
    expect(ops.single.entity, 'cashTransfer');
    expect(ops.single.cashPayload['action'], 'confirm');
  });

  screenTest('contester : motif puis operation en file', (tester) async {
    await db
        .into(db.cashTransfers)
        .insert(
          cashTransferRow(
            kind: 'Funding',
            status: 'AwaitingConfirmation',
          ).toCompanion(true),
        );

    await pumpDetail(tester);
    await tester.tap(find.text('Contester'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Montant erroné'));
    await tester.pump();
    await tester.tap(filledButton('Contester'));
    await tester.pumpAndSettle();
    await settle(tester);

    final ops = await queue();
    expect(ops, hasLength(1));
    expect(ops.single.cashPayload['action'], 'dispute');
    expect(ops.single.cashPayload['reasonCode'], 'WrongAmount');
  });

  screenTest('restitution a confirmer : annuler propose, pas confirmer', (
    tester,
  ) async {
    await db
        .into(db.cashTransfers)
        .insert(
          cashTransferRow(
            kind: 'Return',
            status: 'AwaitingConfirmation',
          ).toCompanion(true),
        );

    await pumpDetail(tester);

    expect(find.text('Annuler'), findsOneWidget);
    expect(find.text('Confirmer'), findsNothing);
    expect(find.text('Contester'), findsNothing);
  });

  screenTest('annuler une restitution : motif obligatoire puis en file', (
    tester,
  ) async {
    await db
        .into(db.cashTransfers)
        .insert(
          cashTransferRow(
            kind: 'Return',
            status: 'AwaitingConfirmation',
          ).toCompanion(true),
        );

    await pumpDetail(tester);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    await tester.tap(filledButton('Annuler'));
    await tester.pump();
    expect(await queue(), isEmpty);

    await tester.enterText(find.byType(TextField), 'Erreur de saisie');
    await tester.tap(filledButton('Annuler'));
    await tester.pumpAndSettle();
    await settle(tester);

    final ops = await queue();
    expect(ops, hasLength(1));
    expect(ops.single.cashPayload['action'], 'cancel');
    expect(ops.single.cashPayload['reasonNote'], 'Erreur de saisie');
  });

  screenTest('ni confirmer ni annuler sur une alimentation deja confirmee', (
    tester,
  ) async {
    await db
        .into(db.cashTransfers)
        .insert(
          cashTransferRow(
            kind: 'Funding',
            status: 'Confirmed',
          ).toCompanion(true),
        );

    await pumpDetail(tester);

    expect(find.text('Confirmer'), findsNothing);
    expect(find.text('Contester'), findsNothing);
    expect(find.text('Annuler'), findsNothing);
  });
}

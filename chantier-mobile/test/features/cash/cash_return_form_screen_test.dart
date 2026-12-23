import 'package:chantier_mobile/core/sync/outbox_repository.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/cash/data/cash_repository.dart';
import 'package:chantier_mobile/features/cash/domain/cash_operations.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_return_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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

  Future<List<OutboxRow>> queue() => db.outboxDao.allFor('user-chef');

  Future<void> pumpForm(WidgetTester tester) async {
    await tester.pumpWidget(
      testApp(
        home: CashReturnFormScreen(
          cashBoxId: 'box-1',
          siteId: 'site-uv18',
          userId: 'user-chef',
          repository: repository,
        ),
      ),
    );
    await tester.pump();
  }

  screenTest('sans montant ni mode de paiement : erreurs, rien enregistre', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.tap(find.text('Enregistrer'));
    await tester.pump();

    expect(find.text('Entrez un montant valide, en DZD.'), findsOneWidget);
    expect(find.text('Choisissez un mode de paiement.'), findsOneWidget);
    expect(await queue(), isEmpty);
  });

  screenTest(
    'montant et mode de paiement : enregistree et en attente d envoi',
    (tester) async {
      await pumpForm(tester);

      await tester.enterText(find.byType(TextField).first, '5000');
      await tester.tap(find.text('Espèces'));
      await tester.tap(find.text('Enregistrer'));
      await tester.pump();
      await tester.pump();

      final ops = await queue();
      expect(ops, hasLength(1));
      expect(ops.single.entity, 'cashTransfer');
      expect(ops.single.operation, 'create');
      expect(ops.single.cashPayload['kind'], 'Return');
      expect(ops.single.cashPayload['paymentMode'], 'Cash');
      expect(ops.single.cashPayload['amount'], 5000);
    },
  );
}

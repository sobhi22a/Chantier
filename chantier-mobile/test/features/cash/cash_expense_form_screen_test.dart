import 'package:chantier_mobile/core/sync/outbox_repository.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/cash/data/cash_repository.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_expense_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';
import '../../support/photo_support.dart';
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
  late PhotoTestBed bed;
  late FakePhotoCapture capture;

  setUp(() {
    db = createTestDatabase();
    repository = CashRepository(database: db, outbox: OutboxRepository(db));
    bed = PhotoTestBed();
    capture = FakePhotoCapture(bed);
  });
  tearDown(() {
    bed.dispose();
    return db.close();
  });

  Future<void> seedCategories() async {
    await db
        .into(db.cashCategories)
        .insert(
          cashCategoryRow(
            id: 'cat-materiaux',
            nameFr: 'Matériaux',
          ).toCompanion(true),
        );
    await db
        .into(db.cashCategories)
        .insert(
          cashCategoryRow(
            id: 'cat-avance',
            nameFr: 'Avance ouvrier',
            requiresPerson: true,
          ).toCompanion(true),
        );
    await db
        .into(db.sitePeople)
        .insert(
          sitePersonRow(id: 'sp-1', fullName: 'Yacine T.').toCompanion(true),
        );
  }

  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 60 && finder.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
  }

  Future<void> pumpForm(WidgetTester tester) async {
    await tester.pumpWidget(
      testApp(
        home: CashExpenseFormScreen(
          cashBoxId: 'box-1',
          siteId: 'site-uv18',
          userId: 'user-chef',
          holderName: 'Mourad B.',
          repository: repository,
          capture: capture,
          files: bed.files,
        ),
      ),
    );
    await tester.pump();
    // `_load()` enchaine 3 await (settings, categories, personnes) : le nombre de trames
    // necessaires varie selon la charge machine, d'ou l'attente du premier champ plutot
    // qu'un compte fixe de `pump()`.
    await waitFor(tester, find.byType(TextField));
  }

  Future<List<OutboxRow>> queue() => db.outboxDao.allFor('user-chef');

  screenTest('sans montant ni categorie : erreurs, rien enregistre', (
    tester,
  ) async {
    await seedCategories();
    await pumpForm(tester);

    await tester.tap(find.text('Enregistrer'));
    await tester.pump();

    expect(find.text('Entrez un montant valide, en DZD.'), findsOneWidget);
    expect(find.text('Choisissez une catégorie.'), findsOneWidget);
    expect(await queue(), isEmpty);
  });

  screenTest('categorie sans personne, sans photo : motif obligatoire', (
    tester,
  ) async {
    await seedCategories();
    await pumpForm(tester);

    await tester.enterText(find.byType(TextField).first, '3500');
    await tester.tap(find.text('Matériaux'));
    await tester.pump();
    await tester.tap(find.text('Enregistrer'));
    await tester.pump();

    expect(
      find.text('Ajoutez une photo ou choisissez un motif.'),
      findsOneWidget,
    );
    expect(await queue(), isEmpty);
  });

  screenTest('motif choisi, sans photo : enregistree et en attente d envoi', (
    tester,
  ) async {
    await seedCategories();
    await pumpForm(tester);

    await tester.enterText(find.byType(TextField).first, '3500');
    await tester.tap(find.text('Matériaux'));
    await tester.pump();
    await tester.ensureVisible(find.text('Justificatif perdu'));
    await tester.tap(find.text('Justificatif perdu'));
    await tester.tap(find.text('Enregistrer'));
    await tester.pump();
    await tester.pump();

    final ops = await queue();
    expect(ops, hasLength(1));
    expect(ops.single.entity, 'cashExpense');
    expect(ops.single.operation, 'create');
  });

  screenTest('categorie avec personne : beneficiaire obligatoire', (
    tester,
  ) async {
    await seedCategories();
    await pumpForm(tester);

    await tester.enterText(find.byType(TextField).first, '2000');
    await tester.tap(find.text('Avance ouvrier'));
    await tester.pump();
    await tester.ensureVisible(find.text('Payé en main'));
    await tester.tap(find.text('Payé en main'));
    await tester.tap(find.text('Enregistrer'));
    await tester.pump();

    expect(find.text('Indiquez la personne payée.'), findsOneWidget);

    await tester.ensureVisible(find.text('Yacine T.'));
    await tester.tap(find.text('Yacine T.'));
    await tester.tap(find.text('Enregistrer'));
    await tester.pump();
    await tester.pump();

    final ops = await queue();
    expect(ops, hasLength(1));
  });

  screenTest('avec une photo : aucun motif requis', (tester) async {
    await seedCategories();
    capture.queue(1);
    await pumpForm(tester);

    await tester.enterText(find.byType(TextField).first, '1000');
    await tester.tap(find.text('Matériaux'));
    await tester.pump();
    await tester.ensureVisible(find.text('Photographier le justificatif'));
    await tester.tap(find.text('Photographier le justificatif'));
    await tester.pump();
    await waitFor(tester, find.text('Garder'));
    await tester.tap(find.text('Garder'));
    await tester.pump();

    await tester.tap(find.text('Enregistrer'));
    await tester.pump();
    await tester.pump();

    final ops = await queue();
    expect(
      [for (final op in ops) '${op.entity}/${op.operation}'],
      ['cashExpense/create', 'cashPhoto/create'],
    );
  });
}

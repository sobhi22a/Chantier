import 'dart:io';
import 'dart:typed_data';

import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/sync/outbox_repository.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/cash/data/cash_photo_remote.dart';
import 'package:chantier_mobile/features/cash/data/cash_photo_viewer.dart';
import 'package:chantier_mobile/features/cash/data/cash_repository.dart';
import 'package:chantier_mobile/features/cash/domain/cash_format.dart';
import 'package:decimal/decimal.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_expense_detail_cubit.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_expense_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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

/// Bouton plein (y compris `FilledButton.icon`, dont le type exact est un sous-type) portant [text].
Finder filledButton(String text) => find.ancestor(
  of: find.text(text),
  matching: find.byWidgetPredicate((widget) => widget is FilledButton),
);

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
          create: (_) => CashExpenseDetailCubit(
            repository: repository,
            expenseId: 'expense-1',
            userId: 'user-chef',
          ),
          child: CashExpenseDetailScreen(
            userId: 'user-chef',
            repository: repository,
            capture: capture,
            files: bed.files,
            viewer: CashPhotoViewer(_UnusedPhotoRemote()),
            onEdit: (_) {},
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  screenTest('affiche montant, categorie, statut et aucun justificatif', (
    tester,
  ) async {
    await db
        .into(db.cashExpenses)
        .insert(
          cashExpenseRow(status: 'Submitted', photoCount: 0).toCompanion(true),
        );

    await pumpDetail(tester);

    expect(find.text(cashAmountText(Decimal.parse('3500.00'))), findsOneWidget);
    expect(find.text('Matériaux'), findsOneWidget);
    expect(find.text('Envoyée'), findsOneWidget);
    expect(find.text('Aucun justificatif.'), findsOneWidget);
  });

  screenTest('annuler : motif puis en attente d envoi', (tester) async {
    await db
        .into(db.cashExpenses)
        .insert(cashExpenseRow(status: 'Submitted').toCompanion(true));

    await pumpDetail(tester);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Erreur de saisie'));
    await tester.pump();
    await tester.tap(filledButton('Annuler la dépense'));
    await tester.pumpAndSettle();
    await settle(tester);

    final ops = await queue();
    expect(ops, hasLength(1));
    expect(ops.single.entity, 'cashExpense');
    expect(ops.single.operation, 'transition');
  });

  screenTest('ni corriger ni annuler sur une depense validee', (tester) async {
    await db
        .into(db.cashExpenses)
        .insert(cashExpenseRow(status: 'Approved').toCompanion(true));

    await pumpDetail(tester);

    expect(find.text('Corriger'), findsNothing);
    expect(find.text('Annuler'), findsNothing);
  });

  screenTest('renvoyer visible seulement si a corriger', (tester) async {
    await db
        .into(db.cashExpenses)
        .insert(cashExpenseRow(status: 'NeedsInfo').toCompanion(true));

    await pumpDetail(tester);

    expect(find.text('Renvoyer'), findsOneWidget);
  });
}

class _UnusedPhotoRemote implements CashPhotoRemote {
  @override
  Future<CashPhotoResponse> upload({
    required String photoId,
    required File file,
  }) => throw UnimplementedError();

  @override
  Future<Uint8List> download(String photoId) => throw UnimplementedError();
}

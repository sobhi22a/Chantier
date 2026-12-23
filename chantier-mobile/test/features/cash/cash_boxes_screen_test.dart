import 'package:chantier_mobile/core/sync/outbox_repository.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/cash/data/cash_repository.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_boxes_cubit.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_boxes_screen.dart';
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
    required String userId,
    void Function(CashBoxRow box)? onOpen,
  }) async {
    await tester.pumpWidget(
      testApp(
        home: BlocProvider(
          create: (_) => CashBoxesCubit(repository: repository, userId: userId),
          child: CashBoxesScreen(onOpen: onOpen ?? (_) {}),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  screenTest('liste les caisses ouvertes du titulaire, fermee masquee', (
    tester,
  ) async {
    await db
        .into(db.cashBoxes)
        .insert(
          cashBoxRow(id: 'box-open', number: 'CAI-001').toCompanion(true),
        );
    await db
        .into(db.cashBoxes)
        .insert(
          cashBoxRow(
            id: 'box-closed',
            number: 'CAI-002',
            status: 'Closed',
          ).toCompanion(true),
        );
    await db
        .into(db.cashBoxes)
        .insert(
          cashBoxRow(
            id: 'box-other',
            number: 'CAI-003',
            holderUserId: 'user-other',
          ).toCompanion(true),
        );

    await pumpScreen(tester, userId: 'user-chef');

    expect(find.text('CAI-001'), findsOneWidget);
    expect(find.text('CAI-002'), findsNothing);
    expect(find.text('CAI-003'), findsNothing);
  });

  screenTest('un appui ouvre la caisse', (tester) async {
    await db
        .into(db.cashBoxes)
        .insert(
          cashBoxRow(id: 'box-open', number: 'CAI-001').toCompanion(true),
        );
    CashBoxRow? opened;
    await pumpScreen(
      tester,
      userId: 'user-chef',
      onOpen: (box) => opened = box,
    );

    await tester.tap(find.text('CAI-001'));
    await tester.pump();

    expect(opened?.id, 'box-open');
  });

  screenTest('aucune caisse : message vide', (tester) async {
    await pumpScreen(tester, userId: 'user-chef');

    expect(find.text('Aucune caisse pour le moment.'), findsOneWidget);
  });
}

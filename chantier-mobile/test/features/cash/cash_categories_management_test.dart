import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/sync/outbox_repository.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/cash/data/cash_categories_remote.dart';
import 'package:chantier_mobile/features/cash/data/cash_repository.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_expense_form_screen.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';
import '../../support/photo_support.dart';
import '../../support/pump_app.dart';
import '../../support/test_database.dart';

/// Serveur factice : garde les categories en memoire et rend ce que le vrai serveur rendrait.
class _FakeRemote implements CashCategoriesRemote {
  _FakeRemote(this.rows);

  final List<CashCategoryRow> rows;
  ApiException? failWith;
  var _version = 900;

  CashCategoryRow _save(CashCategoryRow row) {
    final failure = failWith;
    if (failure != null) throw failure;
    final saved = row.copyWith(version: ++_version);
    rows
      ..removeWhere((r) => r.id == saved.id)
      ..add(saved);
    return saved;
  }

  @override
  Future<CashCategoryRow> create({
    required String nameFr,
    required bool requiresPerson,
    required bool requiresNote,
    String? nameAr,
  }) async => _save(
    cashCategoryRow(
      id: 'cat-${rows.length + 1}',
      nameFr: nameFr.trim(),
      nameAr: nameAr,
      requiresPerson: requiresPerson,
      requiresNote: requiresNote,
      sortOrder: 100 + rows.length,
    ),
  );

  @override
  Future<CashCategoryRow> update(
    CashCategoryRow current, {
    required String nameFr,
    required bool requiresPerson,
    required bool requiresNote,
    String? nameAr,
  }) async => _save(
    current.copyWith(
      nameFr: nameFr.trim(),
      nameAr: Value(nameAr),
      requiresPerson: requiresPerson,
      requiresNote: requiresNote,
    ),
  );

  @override
  Future<CashCategoryRow> setActive(
    String categoryId, {
    required bool active,
  }) async => _save(
    rows.firstWhere((r) => r.id == categoryId).copyWith(isActive: active),
  );
}

/// Champ et bouton de la feuille du dessus (le formulaire de depense reste dessous).
final Finder sheetField = find
    .descendant(
      of: find.byType(BottomSheet).last,
      matching: find.byType(TextField),
    )
    .first;
final Finder sheetSave = find.descendant(
  of: find.byType(BottomSheet).last,
  matching: find.text('Enregistrer'),
);

void main() {
  late AppDatabase db;
  late CashRepository repository;
  late PhotoTestBed bed;
  late _FakeRemote remote;

  setUp(() async {
    db = createTestDatabase();
    repository = CashRepository(database: db, outbox: OutboxRepository(db));
    bed = PhotoTestBed();
    final seed = [
      cashCategoryRow(id: 'cat-materiaux', nameFr: 'Matériaux'),
      cashCategoryRow(
        id: 'cat-avance',
        nameFr: 'Avance ouvrier',
        requiresPerson: true,
        systemCode: 'WorkerAdvance',
        sortOrder: 2,
      ),
    ];
    remote = _FakeRemote([...seed]);
    for (final row in seed) {
      await db.into(db.cashCategories).insert(row.toCompanion(true));
    }
  });
  tearDown(() {
    bed.dispose();
    return db.close();
  });

  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 60 && finder.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  void screenTest(
    String name,
    Future<void> Function(WidgetTester tester) body,
  ) => testWidgets(name, (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await body(tester);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  });

  Future<void> pumpForm(WidgetTester tester, {bool withRemote = true}) async {
    await tester.pumpWidget(
      testApp(
        home: CashExpenseFormScreen(
          cashBoxId: 'box-1',
          siteId: 'site-uv18',
          userId: 'user-chef',
          holderName: 'Mourad B.',
          repository: repository,
          capture: FakePhotoCapture(bed),
          files: bed.files,
          categoriesRemote: withRemote ? remote : null,
        ),
      ),
    );
    await tester.pump();
    await waitFor(tester, find.byType(TextField));
  }

  screenTest('sans le droit : ni « Nouvelle catégorie » ni « Gérer »', (
    tester,
  ) async {
    await pumpForm(tester, withRemote: false);

    expect(find.text('Matériaux'), findsOneWidget);
    expect(find.text('Nouvelle catégorie'), findsNothing);
    expect(find.text('Gérer les catégories'), findsNothing);
  });

  screenTest('avec le droit : les deux pastilles sont proposees', (
    tester,
  ) async {
    await pumpForm(tester);

    expect(find.text('Nouvelle catégorie'), findsOneWidget);
    expect(find.text('Gérer les catégories'), findsOneWidget);
  });

  screenTest('nouvelle categorie : creee en ligne, proposee et choisie', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.tap(find.text('Nouvelle catégorie'));
    await tester.pumpAndSettle();
    await tester.enterText(sheetField, 'Carburant engins');
    await tester.tap(sheetSave);
    await settle(tester);

    expect(remote.rows.map((r) => r.nameFr), contains('Carburant engins'));
    expect(find.text('Carburant engins'), findsOneWidget);
    // Choisie d'office : le champ de remarque/justificatif de la categorie apparait.
    expect(find.text('Nouvelle catégorie'), findsOneWidget);
  });

  screenTest('nom deja pris : message sous le champ, rien ajoute', (
    tester,
  ) async {
    remote.failWith = const BusinessRuleApiException(
      status: 422,
      code: 'CATEGORIE_EXISTANTE',
    );
    await pumpForm(tester);

    await tester.tap(find.text('Nouvelle catégorie'));
    await tester.pumpAndSettle();
    await tester.enterText(sheetField, 'matériaux');
    await tester.tap(sheetSave);
    await settle(tester);

    expect(find.text('Une catégorie de même nom existe déjà.'), findsOneWidget);
    expect(remote.rows, hasLength(2));
  });

  screenTest('hors ligne : message de connexion', (tester) async {
    remote.failWith = const NetworkApiException();
    await pumpForm(tester);

    await tester.tap(find.text('Nouvelle catégorie'));
    await tester.pumpAndSettle();
    await tester.enterText(sheetField, 'Gasoil');
    await tester.tap(sheetSave);
    await settle(tester);

    expect(
      find.text('Connexion nécessaire pour gérer les catégories.'),
      findsOneWidget,
    );
  });

  screenTest('gerer : desactiver une categorie la retire de la saisie', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.tap(find.text('Gérer les catégories'));
    await tester.pumpAndSettle();
    expect(find.text('Catégories de dépense'), findsOneWidget);
    // La categorie du systeme n'a pas de bouton « Désactiver » : un seul (« Matériaux »).
    expect(find.byTooltip('Désactiver'), findsOneWidget);

    await tester.tap(find.byTooltip('Désactiver'));
    await settle(tester);
    expect(
      remote.rows.firstWhere((r) => r.id == 'cat-materiaux').isActive,
      isFalse,
    );
    expect(find.text('Désactivée'), findsOneWidget);
    expect(find.byTooltip('Réactiver'), findsOneWidget);

    await tester.tapAt(const Offset(10, 10)); // ferme la feuille
    await settle(tester);
    expect(find.text('Matériaux'), findsNothing);
    expect(find.text('Avance ouvrier'), findsOneWidget);
  });

  screenTest('gerer : modifier une categorie renomme la pastille', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.tap(find.text('Gérer les catégories'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Modifier la catégorie').first);
    await tester.pumpAndSettle();
    await tester.enterText(sheetField, 'Matériaux de gros');
    await tester.tap(sheetSave);
    await settle(tester);

    expect(remote.rows.map((r) => r.nameFr), contains('Matériaux de gros'));
  });
}

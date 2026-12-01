import 'package:chantier_mobile/database/daos/material_requests_dao.dart';
import 'package:chantier_mobile/features/materials/domain/request_operations.dart';
import 'package:chantier_mobile/features/materials/domain/request_overlay.dart';
import 'package:chantier_mobile/features/materials/presentation/deliveries/all_delivered_screen.dart';
import 'package:chantier_mobile/features/materials/presentation/deliveries/to_receive_screen.dart';
import 'package:chantier_mobile/features/materials/presentation/requests/request_form_screen.dart';
import 'package:chantier_mobile/features/materials/presentation/requests/requests_cubit.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fixtures.dart';
import '../../../support/materials_harness.dart';
import '../../../support/pump_app.dart';

/// Demonte l'ecran a la fin et laisse partir les minuteurs de Drift.
void screenTest(String name, Future<void> Function(WidgetTester tester) body) =>
    testWidgets(name, (tester) async {
      await body(tester);
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    });

const _order =
    '{"id":"o-bc","supplierId":"sup-sigma",'
    '"supplierName":"Cimenterie Sigma (fictive)","number":"BC-003",'
    '"purchaseOrderId":"bc-3"}';

/// Raccourcis de l'ADR 0021 : « Tout livre » depuis un bon (avec la question de reception), duplication.
void main() {
  late MaterialsHarness h;

  setUp(() => h = MaterialsHarness());
  tearDown(() => h.dispose());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump();
    }
  }

  void bigScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  /// Deux lignes attendues sur le bon BC-003 (la seconde partiellement livree), une deja recue.
  Future<void> seedOrder() async {
    await h.seed();
    await h.db.suppliersDao.upsertIfNewer(supplierRow());
    final dao = h.db.materialRequestsDao;
    await dao.upsertIfNewer(
      requestRow(
        id: 'b1',
        number: 'DEM-001',
        status: 'Ordered',
        orderJson: _order,
        version: 20,
      ),
    );
    await dao.upsertIfNewer(
      requestRow(
        id: 'b2',
        number: 'DEM-002',
        status: 'PartiallyDelivered',
        productId: 'prod-sable',
        productName: 'Sable 0/3',
        quantity: '24',
        unit: 'm3',
        orderJson: _order,
        version: 21,
      ).copyWith(remainingValue: Value(Decimal.parse('4'))),
    );
    await dao.upsertIfNewer(
      requestRow(
        id: 'b3',
        number: 'DEM-003',
        status: 'Received',
        orderJson: _order,
        version: 22,
      ),
    );
  }

  screenTest(
    'un bouton par bon, puis une livraison par ligne cochee avec son reste',
    (tester) async {
      bigScreen(tester);
      await tester.runAsync(seedOrder);
      final user = chefChantier();
      List<RequestView>? chosen;
      await tester.pumpWidget(
        testApp(
          home: BlocProvider(
            create: (_) => RequestsCubit(
              repository: h.materials,
              siteId: harnessSite,
              userId: user.id,
              view: RequestListView.expected,
            ),
            child: ToReceiveScreen(
              user: user,
              onOpen: (_) {},
              onAllDelivered: (lines) => chosen = lines,
              now: () => h.clock,
            ),
          ),
        ),
      );
      await tester.pump();
      await settle(tester);
      expect(find.text('BC-003'), findsNWidgets(2));
      await tester.tap(find.byIcon(Icons.done_all));
      expect(
        [for (final line in chosen!) line.row.number],
        ['DEM-001', 'DEM-002'],
      );

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        testApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => Navigator.of(context).push<bool>(
                  MaterialPageRoute(
                    builder: (_) => AllDeliveredScreen(
                      siteId: harnessSite,
                      user: user,
                      lines: chosen!,
                      deliveries: h.deliveries,
                      materials: h.materials,
                      now: () => h.clock,
                    ),
                  ),
                ),
                child: const Text('ouvrir'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('ouvrir'));
      await tester.pumpAndSettle();

      Finder quantity(String id) => find.byKey(ValueKey('quantity-$id'));
      expect(tester.widget<TextField>(quantity('b1')).controller!.text, '300');
      expect(tester.widget<TextField>(quantity('b2')).controller!.text, '4');
      expect(
        find.widgetWithText(FilledButton, 'Enregistrer 2 livraisons'),
        findsOneWidget,
      );

      // Le sable n'est pas arrive ; il manque du ciment.
      await tester.tap(findTextContaining('Sable 0/3'));
      await tester.pump();
      expect(quantity('b2'), findsNothing);
      await tester.enterText(quantity('b1'), '250');
      await tester.pump();
      await tester.tap(
        find.widgetWithText(FilledButton, 'Enregistrer la livraison'),
      );
      await tester.pump();
      await settle(tester);

      final queued = await tester.runAsync(
        () => h.db.outboxDao.allFor(user.id),
      );
      expect(queued, hasLength(1));
      expect(queued!.single.entity, 'delivery');
      expect(queued.single.payload['requestId'], 'b1');
      expect(queued.single.payload['supplierId'], 'sup-sigma');
      expect(queued.single.payload['quantity'], {'value': 250, 'unit': 'sac'});
      expect(queued.single.payload['conformity'], 'Conform');
    },
  );

  screenTest(
    'tout livre : la reception est demandee pour chaque demande livree, jamais automatique',
    (tester) async {
      bigScreen(tester);
      await tester.runAsync(seedOrder);
      final user = chefChantier();
      final lines = await tester.runAsync(
        () async => [
          for (final id in ['b1', 'b2'])
            (await h.materials.watchRequest(id, user.id).first)!,
        ],
      );
      await tester.pumpWidget(
        testApp(
          home: AllDeliveredScreen(
            siteId: harnessSite,
            user: user,
            lines: lines!,
            deliveries: h.deliveries,
            materials: h.materials,
            now: () => h.clock,
          ),
        ),
      );
      await tester.pump();
      await tester.tap(
        find.widgetWithText(FilledButton, 'Enregistrer 2 livraisons'),
      );
      await tester.pump();
      // Deux livraisons a ecrire avant la question : on laisse la base repondre.
      final prompt = findTextContaining('Réceptionner maintenant');
      for (var i = 0; i < 15 && prompt.evaluate().isEmpty; i++) {
        await settle(tester);
      }

      // DEM-001 est livree en entier ; DEM-002 reste partielle sur ce telephone : une question.
      expect(prompt, findsOneWidget);
      expect(findTextContaining('DEM-001 est livrée'), findsOneWidget);
      await tester.tap(find.text('Réceptionner'));
      await tester.pump();
      await settle(tester);
      expect(prompt, findsNothing);

      final queued = await tester.runAsync(
        () => h.db.outboxDao.allFor(user.id),
      );
      expect(
        [for (final op in queued!) '${op.entity}/${op.operation}'],
        ['delivery/create', 'delivery/create', 'request/transition'],
      );
      expect(queued.last.payload['action'], 'receive');
    },
  );

  screenTest(
    'dupliquer : materiau et quantite repris, date de besoin proposee de nouveau',
    (tester) async {
      bigScreen(tester);
      final row = requestRow(
        id: 'r-copie',
        quantity: '120',
        status: 'Received',
        neededBy: DateTime.utc(2026, 10, 1),
      );
      await tester.runAsync(() async {
        await h.seed();
        await h.db.materialRequestsDao.upsertIfNewer(row);
      });
      final user = chefChantier();
      await tester.pumpWidget(
        testApp(
          home: RequestFormScreen(
            siteId: harnessSite,
            user: user,
            repository: h.materials,
            zonesRepository: h.zones,
            copyOf: RequestView(row: row, stored: row),
            now: () => h.clock,
          ),
        ),
      );
      await tester.pump();
      await settle(tester);

      final quantity = find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.labelText == 'Quantité',
      );
      expect(tester.widget<TextField>(quantity).controller!.text, '120');
      expect(findTextContaining('Ciment CPJ 42,5'), findsWidgets);
      expect(findTextContaining('01/10/2026'), findsNothing);
    },
  );
}

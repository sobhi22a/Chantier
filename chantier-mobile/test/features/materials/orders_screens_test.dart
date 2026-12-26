import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/features/materials/data/orders_remote.dart';
import 'package:chantier_mobile/features/materials/presentation/orders/order_screen.dart';
import 'package:chantier_mobile/features/materials/presentation/orders/purchase_order_screen.dart';
import 'package:chantier_mobile/features/materials/presentation/orders/to_order_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/api_json.dart';
import '../../support/pump_app.dart';

class _MockRemote extends Mock implements OrdersRemote {}

const _s1 = 's1';
const _s2 = 's2';

Map<String, Object?> _requestMap(
  String id, {
  String siteId = 'site-1',
  String productId = 'prod-1',
  String name = 'Ciment CPJ',
}) => {
  ...requestJson(
    id: id,
    siteId: siteId,
    productId: productId,
    productName: name,
    number: 'DEM-$id',
    status: 'Validated',
  ),
  'groupId': 'g-$id',
  'lineNumber': 1,
  'siteCode': 'ECO-1',
};

MaterialRequestResponse _request(
  String id, {
  String siteId = 'site-1',
  String productId = 'prod-1',
  String name = 'Ciment CPJ',
}) => MaterialRequestResponse.fromJson(
  _requestMap(id, siteId: siteId, productId: productId, name: name),
);

SupplierResponse _supplier(String id, String name) =>
    SupplierResponse.fromJson(supplierJson(id: id, name: name));

OrderPreviewResponse _preview(
  List<String> ids, {
  String? blocker,
  double price = 780,
}) => OrderPreviewResponse.fromJson({
  'lines': [
    for (final id in ids)
      {
        'requestId': id,
        'productId': 'prod-1',
        'blocker': blocker,
        'commercial': {
          'unitPrice': price,
          'priceUnit': 'sac',
          'amount': price * 300,
          'productUnitPrice': 780,
        },
      },
  ],
  'commercial': {'total': price * 300 * ids.length, 'unpricedLineCount': 0},
});

PurchaseOrderResponse _created(String number, String supplier) =>
    PurchaseOrderResponse.fromJson({
      'id': 'po-$number',
      'number': number,
      'supplierId': _s1,
      'supplierName': supplier,
      'orderDate': '2026-12-26',
      'lines': <Object?>[],
    });

void main() {
  late _MockRemote remote;

  setUpAll(() {
    registerFallbackValue(DateTime(2026));
    registerFallbackValue(<PurchaseOrderLineInput>[]);
  });

  setUp(() {
    remote = _MockRemote();
    when(remote.suppliers).thenAnswer(
      (_) async => [
        _supplier(_s1, 'Cimenterie Sigma'),
        _supplier(_s2, 'Quincaillerie Nord'),
      ],
    );
    when(() => remote.lastSuppliers(any())).thenAnswer(
      (_) async => [
        const LastSupplierResponse(productId: 'prod-1', supplierId: _s1),
      ],
    );
    when(() => remote.preview(any())).thenAnswer(
      (invocation) async => _preview(
        (invocation.positionalArguments.first as Map<String, double?>).keys
            .toList(),
      ),
    );
  });

  Future<void> bigScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  group('À commander', () {
    PagedResultOfMaterialRequestResponse page(
      List<MaterialRequestResponse> items,
    ) => PagedResultOfMaterialRequestResponse.fromJson({
      'items': [for (final item in items) _requestMap(item.id)],
      'page': 1,
      'pageSize': 50,
      'totalCount': items.length,
    });

    testWidgets('liste, coche, puis commande ou répartit', (tester) async {
      await bigScreen(tester);
      when(
        () => remote.toOrder(page: any(named: 'page')),
      ).thenAnswer((_) async => page([_request('r1'), _request('r2')]));
      final calls = <(int, bool)>[];
      await tester.pumpWidget(
        testApp(
          home: ToOrderScreen(
            remote: remote,
            onOrder: (requests, {required bySupplier}) async {
              calls.add((requests.length, bySupplier));
              return [requests.first.id];
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Commander'), findsNothing);
      await tester.tap(find.byType(CheckboxListTile).first);
      await tester.pumpAndSettle();
      expect(find.text('1 sélectionnée(s)'), findsOneWidget);
      // Une seule demande : pas de répartition.
      expect(find.text('Répartir par fournisseur habituel'), findsNothing);

      await tester.tap(find.byType(CheckboxListTile).last);
      await tester.pumpAndSettle();
      expect(find.text('Répartir par fournisseur habituel'), findsOneWidget);

      await tester.tap(find.text('Répartir par fournisseur habituel'));
      await tester.pumpAndSettle();
      expect(calls, [(2, true)]);
    });

    testWidgets('rien à commander : message', (tester) async {
      when(
        () => remote.toOrder(page: any(named: 'page')),
      ).thenAnswer((_) async => page(const []));
      await tester.pumpWidget(
        testApp(
          home: ToOrderScreen(
            remote: remote,
            onOrder: (_, {required bySupplier}) async => null,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Aucune demande à commander.'), findsOneWidget);
    });
  });

  group('Commande', () {
    Future<void> pumpOrder(
      WidgetTester tester, {
      required List<MaterialRequestResponse> requests,
      bool bySupplier = false,
      bool withPrices = true,
      void Function(String, String)? onOpen,
    }) async {
      await bigScreen(tester);
      await tester.pumpWidget(
        testApp(
          home: OrderScreen(
            remote: remote,
            requests: requests,
            bySupplier: bySupplier,
            withPrices: withPrices,
            onOpenPurchaseOrder: onOpen ?? (_, _) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    void stubCreate() => when(
      () => remote.createPurchaseOrder(
        any(),
        clientId: any(named: 'clientId'),
        supplierId: any(named: 'supplierId'),
        orderDate: any(named: 'orderDate'),
        expectedDeliveryDate: any(named: 'expectedDeliveryDate'),
        purchaseOrderNumber: any(named: 'purchaseOrderNumber'),
        note: any(named: 'note'),
        lines: any(named: 'lines'),
      ),
    ).thenAnswer((_) async => _created('BC-001', 'Cimenterie Sigma'));

    testWidgets(
      'fournisseur habituel proposé, montants du serveur, bon créé puis ouvert',
      (tester) async {
        stubCreate();
        String? opened;
        await pumpOrder(
          tester,
          requests: [_request('r1')],
          onOpen: (siteId, id) => opened = '$siteId/$id',
        );

        expect(
          find.text('Dernier fournisseur utilisé pour ces produits.'),
          findsOneWidget,
        );
        expect(find.textContaining('Total'), findsOneWidget);

        await tester.tap(find.text('Commander 1 demande(s)'));
        await tester.pumpAndSettle();

        final captured =
            verify(
                  () => remote.createPurchaseOrder(
                    'site-1',
                    clientId: any(named: 'clientId'),
                    supplierId: _s1,
                    orderDate: any(named: 'orderDate'),
                    expectedDeliveryDate: any(named: 'expectedDeliveryDate'),
                    purchaseOrderNumber: any(named: 'purchaseOrderNumber'),
                    note: any(named: 'note'),
                    lines: captureAny(named: 'lines'),
                  ),
                ).captured.single
                as List<PurchaseOrderLineInput>;
        expect(captured.single.requestId, 'r1');
        // Le montant vu à l'aperçu est rappelé ; le prix de la fiche n'est pas renvoyé.
        expect(captured.single.expectedAmount, 234000);
        expect(captured.single.unitPrice, isNull);

        expect(find.text('Bons créés'), findsOneWidget);
        expect(find.textContaining('BC-001'), findsOneWidget);
        await tester.tap(find.text('Ouvrir le bon'));
        expect(opened, 'site-1/po-BC-001');
      },
    );

    testWidgets('un prix saisi relance l\'aperçu et part avec le bon', (
      tester,
    ) async {
      stubCreate();
      when(() => remote.preview(any())).thenAnswer((invocation) async {
        final prices =
            invocation.positionalArguments.first as Map<String, double?>;
        return _preview(prices.keys.toList(), price: prices['r1'] ?? 780);
      });
      await pumpOrder(tester, requests: [_request('r1')]);

      await tester.enterText(
        find.byWidgetPredicate(
          (w) =>
              w is TextField &&
              w.keyboardType ==
                  const TextInputType.numberWithOptions(decimal: true),
        ),
        '800',
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      verify(() => remote.preview({'r1': 800})).called(1);

      await tester.tap(find.text('Commander 1 demande(s)'));
      await tester.pumpAndSettle();
      final lines =
          verify(
                () => remote.createPurchaseOrder(
                  any(),
                  clientId: any(named: 'clientId'),
                  supplierId: any(named: 'supplierId'),
                  orderDate: any(named: 'orderDate'),
                  expectedDeliveryDate: any(named: 'expectedDeliveryDate'),
                  purchaseOrderNumber: any(named: 'purchaseOrderNumber'),
                  note: any(named: 'note'),
                  lines: captureAny(named: 'lines'),
                ),
              ).captured.single
              as List<PurchaseOrderLineInput>;
      expect(lines.single.unitPrice, 800);
      expect(lines.single.expectedAmount, 240000);
    });

    testWidgets('sans Prices.View : ni prix ni total ni référence externe', (
      tester,
    ) async {
      when(() => remote.preview(any())).thenAnswer(
        (_) async => OrderPreviewResponse.fromJson({
          'lines': [
            {
              'requestId': 'r1',
              'productId': 'prod-1',
              'blocker': null,
              'commercial': null,
            },
          ],
          'commercial': null,
        }),
      );
      await pumpOrder(tester, requests: [_request('r1')], withPrices: false);
      expect(find.textContaining('Total'), findsNothing);
      expect(find.text('N° de bon externe (facultatif)'), findsNothing);
      expect(find.textContaining('Prix unitaire'), findsNothing);
    });

    testWidgets('demande refusée : motif affiché, retirée à la demande', (
      tester,
    ) async {
      stubCreate();
      when(() => remote.preview(any())).thenAnswer(
        (invocation) async => _preview(
          (invocation.positionalArguments.first as Map<String, double?>).keys
              .toList(),
        ),
      );
      when(
        () => remote.createPurchaseOrder(
          any(),
          clientId: any(named: 'clientId'),
          supplierId: any(named: 'supplierId'),
          orderDate: any(named: 'orderDate'),
          expectedDeliveryDate: any(named: 'expectedDeliveryDate'),
          purchaseOrderNumber: any(named: 'purchaseOrderNumber'),
          note: any(named: 'note'),
          lines: any(named: 'lines'),
        ),
      ).thenThrow(
        const BusinessRuleApiException(
          status: 422,
          code: 'COMMANDE_REFUSEE',
          errors: {
            'r1': ['FOURNISSEUR_INACTIF'],
          },
        ),
      );
      await pumpOrder(tester, requests: [_request('r1'), _request('r2')]);

      await tester.tap(find.text('Commander 2 demande(s)'));
      await tester.pumpAndSettle();
      expect(find.text('Ce fournisseur est désactivé.'), findsOneWidget);
      expect(find.text('Retirer les demandes refusées'), findsOneWidget);
    });

    testWidgets('répartition : un bon par fournisseur habituel', (
      tester,
    ) async {
      stubCreate();
      when(() => remote.lastSuppliers(any())).thenAnswer(
        (_) async => [
          const LastSupplierResponse(productId: 'prod-1', supplierId: _s1),
          const LastSupplierResponse(productId: 'prod-2', supplierId: _s2),
        ],
      );
      await pumpOrder(
        tester,
        requests: [
          _request('r1'),
          _request('r2', productId: 'prod-2', name: 'Fer 8'),
        ],
        bySupplier: true,
      );

      expect(find.text('Créer 2 bon(s)'), findsOneWidget);
      // Chaque produit a son fournisseur habituel : pas de fournisseur à choisir.
      expect(find.text('Fournisseur à défaut'), findsNothing);
      await tester.tap(find.text('Créer 2 bon(s)'));
      await tester.pumpAndSettle();

      final suppliers = verify(
        () => remote.createPurchaseOrder(
          any(),
          clientId: any(named: 'clientId'),
          supplierId: captureAny(named: 'supplierId'),
          orderDate: any(named: 'orderDate'),
          expectedDeliveryDate: any(named: 'expectedDeliveryDate'),
          purchaseOrderNumber: any(named: 'purchaseOrderNumber'),
          note: any(named: 'note'),
          lines: any(named: 'lines'),
        ),
      ).captured;
      expect(suppliers, [_s1, _s2]);
    });
  });

  group('Bon de commande', () {
    PurchaseOrderDetailResponse detail({String? phone}) =>
        PurchaseOrderDetailResponse.fromJson({
          'id': 'po-1',
          'number': 'BC-001',
          'orderDate': '2026-12-20',
          'supplierId': _s1,
          'supplierName': 'Cimenterie Sigma',
          'siteId': 'site-1',
          'siteCode': 'ECO-1',
          'siteName': 'École 1',
          'supplierPhone': phone,
          'commercial': {'total': 234000, 'unpricedLineCount': 0},
          'lines': [
            {
              ..._requestMap('r1'),
              'order': {
                'id': 'o1',
                'supplierId': _s1,
                'supplierName': 'Cimenterie Sigma',
                'orderDate': '2026-12-20',
                'expectedDeliveryDate': '2026-12-28',
                'plannedAfterNeedDays': 0,
                'note': null,
                'version': 'v1',
              },
            },
          ],
        });

    testWidgets('affiche le bon, copie le texte sans prix et ouvre WhatsApp', (
      tester,
    ) async {
      when(
        () => remote.purchaseOrder('site-1', 'po-1'),
      ).thenAnswer((_) async => detail(phone: '0550 00 00 11'));
      Uri? launched;
      String? clipboard;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            clipboard = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await tester.pumpWidget(
        testApp(
          home: PurchaseOrderScreen(
            remote: remote,
            siteId: 'site-1',
            purchaseOrderId: 'po-1',
            openLink: (uri) async {
              launched = uri;
              return true;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Cimenterie Sigma'), findsWidgets);
      expect(find.textContaining('Total'), findsOneWidget);

      await tester.tap(find.text('Copier le texte'));
      await tester.pumpAndSettle();
      expect(clipboard, contains('BC-001'));
      expect(clipboard, contains('Ciment CPJ'));
      expect(clipboard, isNot(contains('DZD')));
      expect(find.text('Texte copié.'), findsOneWidget);

      await tester.tap(find.text('Envoyer par WhatsApp'));
      await tester.pump();
      expect(launched?.host, 'wa.me');
      expect(launched?.path, '/213550000011');
      expect(launched?.queryParameters['text'], contains('BC-001'));
    });

    testWidgets('sans téléphone du fournisseur : pas de WhatsApp', (
      tester,
    ) async {
      when(
        () => remote.purchaseOrder('site-1', 'po-1'),
      ).thenAnswer((_) async => detail());
      await tester.pumpWidget(
        testApp(
          home: PurchaseOrderScreen(
            remote: remote,
            siteId: 'site-1',
            purchaseOrderId: 'po-1',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Envoyer par WhatsApp'), findsNothing);
      expect(find.text('Copier le texte'), findsOneWidget);
      expect(Formatters.date(DateTime(2026, 12, 20)), '20/12/2026');
    });
  });
}

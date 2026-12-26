import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/features/materials/data/orders_remote.dart';
import 'package:chantier_mobile/features/materials/presentation/orders/order_edit_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/api_json.dart';
import '../../support/pump_app.dart';

class _MockRemote extends Mock implements OrdersRemote {}

MaterialRequestDetailResponse _detail({
  String version = '7',
  String? note,
  num price = 780,
}) => MaterialRequestDetailResponse.fromJson(
  requestJson(
    id: 'r1',
    siteId: 'site-1',
    status: 'Ordered',
    order: {
      'id': 'o1',
      'supplierId': 's1',
      'supplierName': 'Cimenterie Sigma',
      'orderDate': '2026-12-20',
      'expectedDeliveryDate': '2026-12-30',
      'plannedAfterNeedDays': 0,
      'note': note,
      'version': version,
      'number': 'BC-001',
      'purchaseOrderId': 'po-1',
      'commercial': {
        'unitPrice': price,
        'amount': price * 300,
        'receivedValue': 0,
        'purchaseOrderNumber': 'EXT-9',
        'priceUnit': 'sac',
      },
    },
  ),
);

void main() {
  late _MockRemote remote;

  setUpAll(() => registerFallbackValue(DateTime(2026)));

  setUp(() {
    remote = _MockRemote();
    when(
      () => remote.requestDetail('site-1', 'r1'),
    ).thenAnswer((_) async => _detail());
    when(remote.suppliers).thenAnswer(
      (_) async => [
        SupplierResponse.fromJson(
          supplierJson(id: 's1', name: 'Cimenterie Sigma'),
        ),
        SupplierResponse.fromJson(
          supplierJson(id: 's2', name: 'Quincaillerie Nord'),
        ),
      ],
    );
  });

  Future<void> pumpEdit(WidgetTester tester, {bool withPrices = true}) async {
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      testApp(
        home: OrderEditScreen(
          remote: remote,
          siteId: 'site-1',
          requestId: 'r1',
          withPrices: withPrices,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  void stubUpdate() => when(
    () => remote.updateOrder(
      any(),
      any(),
      version: any(named: 'version'),
      supplierId: any(named: 'supplierId'),
      expectedDeliveryDate: any(named: 'expectedDeliveryDate'),
      unitPrice: any(named: 'unitPrice'),
      purchaseOrderNumber: any(named: 'purchaseOrderNumber'),
      note: any(named: 'note'),
    ),
  ).thenAnswer((_) async => _detail(version: '8'));

  testWidgets('affiche la commande lue et n\'envoie que le prix changé', (
    tester,
  ) async {
    stubUpdate();
    await pumpEdit(tester);
    expect(find.textContaining('Cimenterie Sigma'), findsWidgets);
    expect(find.widgetWithText(TextField, 'EXT-9'), findsOneWidget);

    await tester.enterText(
      find.byWidgetPredicate(
        (w) =>
            w is TextField &&
            w.keyboardType ==
                const TextInputType.numberWithOptions(decimal: true),
      ),
      '800',
    );
    await tester.tap(find.text('Enregistrer la commande'));
    await tester.pumpAndSettle();

    verify(
      () => remote.updateOrder(
        'site-1',
        'r1',
        version: '7',
        supplierId: null,
        expectedDeliveryDate: null,
        unitPrice: 800,
        purchaseOrderNumber: null,
        note: null,
      ),
    ).called(1);
  });

  testWidgets('rien de changé : message, aucun envoi', (tester) async {
    await pumpEdit(tester);
    await tester.tap(find.text('Enregistrer la commande'));
    await tester.pumpAndSettle();
    expect(find.text("Rien n'a changé."), findsOneWidget);
    verifyNever(
      () => remote.updateOrder(any(), any(), version: any(named: 'version')),
    );
  });

  testWidgets('sans Prices.View : ni prix ni n° de bon externe', (
    tester,
  ) async {
    await pumpEdit(tester, withPrices: false);
    expect(find.widgetWithText(TextField, 'EXT-9'), findsNothing);
    expect(find.text('DZD'), findsNothing);
  });

  testWidgets('version périmée (409) : la commande est relue', (tester) async {
    when(
      () => remote.updateOrder(
        any(),
        any(),
        version: any(named: 'version'),
        supplierId: any(named: 'supplierId'),
        expectedDeliveryDate: any(named: 'expectedDeliveryDate'),
        unitPrice: any(named: 'unitPrice'),
        purchaseOrderNumber: any(named: 'purchaseOrderNumber'),
        note: any(named: 'note'),
      ),
    ).thenThrow(
      const ConflictApiException(status: 409, code: 'CONFLIT_VERSION'),
    );
    await pumpEdit(tester);
    await tester.enterText(
      find.widgetWithText(TextField, '').last,
      'Livrer le matin',
    );
    await tester.tap(find.text('Enregistrer la commande'));
    await tester.pumpAndSettle();
    verify(() => remote.requestDetail('site-1', 'r1')).called(2);
  });
}

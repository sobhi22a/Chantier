import 'dart:convert';

import 'package:chantier_mobile/core/api/api_clients.dart';
import 'package:chantier_mobile/core/config/app_config.dart';
import 'package:chantier_mobile/core/network/dio_client.dart';
import 'package:chantier_mobile/core/network/session_events.dart';
import 'package:chantier_mobile/core/storage/token_pair.dart';
import 'package:chantier_mobile/features/materials/data/orders_remote.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/api_json.dart';
import '../../support/fake_http_adapter.dart';
import '../../support/memory_token_store.dart';

Map<String, Object?> _sent(RecordedRequest call) {
  final body = call.body;
  return (body is String ? jsonDecode(body) : body)! as Map<String, Object?>;
}

/// Le serveur n'accepte qu'une date `yyyy-MM-dd` : le bon de commande passe par le client HTTP
/// avec des dates nues (le client genere enverrait un ISO complet, refuse en 400).
void main() {
  late FakeHttpAdapter adapter;
  late OrdersRemoteSource remote;

  setUp(() {
    adapter = FakeHttpAdapter();
    const config = AppConfig(apiBaseUrl: 'https://api.exemple.test/api/v1');
    final client = DioClient(
      config: config,
      tokenStore: MemoryTokenStore(
        const TokenPair(accessToken: 'ACCESS', refreshToken: 'REFRESH'),
      ),
      events: SessionEvents(),
      languageCode: () => 'fr',
      adapter: adapter,
    );
    remote = OrdersRemoteSource(
      ApiClients(config: config, dioClient: client),
      client,
    );
  });

  test('création du bon : dates nues, clientId, lignes et prix', () async {
    adapter.respond(
      'POST /sites/site-1/purchase-orders',
      const FakeResponse(
        201,
        body: {
          'id': 'po-1',
          'number': 'BC-001',
          'supplierId': 's-1',
          'supplierName': 'Sigma',
          'orderDate': '2026-12-04',
          'lines': <Object?>[],
        },
      ),
    );

    final created = await remote.createPurchaseOrder(
      'site-1',
      clientId: 'c-1',
      supplierId: 's-1',
      orderDate: DateTime(2026, 12, 4, 15, 30),
      expectedDeliveryDate: DateTime(2027, 1, 9),
      purchaseOrderNumber: '  ',
      note: ' Livrer le matin ',
      lines: const [
        PurchaseOrderLineInput(
          requestId: 'r1',
          expectedAmount: 240000,
          unitPrice: 800,
        ),
        PurchaseOrderLineInput(requestId: 'r2', expectedAmount: 1000),
      ],
    );

    expect(created.number, 'BC-001');
    final body = _sent(
      adapter.callsTo('POST /sites/site-1/purchase-orders').single,
    );
    expect(body['orderDate'], '2026-12-04');
    expect(body['expectedDeliveryDate'], '2027-01-09');
    expect(body['clientId'], 'c-1');
    expect(body['note'], 'Livrer le matin');
    expect(body.containsKey('purchaseOrderNumber'), isFalse);
    final lines = body['lines']! as List<Object?>;
    expect((lines[0]! as Map)['unitPrice'], 800);
    expect((lines[1]! as Map).containsKey('unitPrice'), isFalse);
  });

  test('modification : date nue, seuls les champs changés partent', () async {
    adapter.respond(
      'PUT /sites/site-1/requests/r1/order',
      FakeResponse(
        200,
        body: requestJson(id: 'r1', status: 'Ordered'),
      ),
    );

    await remote.updateOrder(
      'site-1',
      'r1',
      version: '7',
      expectedDeliveryDate: DateTime(2027, 2, 3, 22),
      unitPrice: 800,
      note: '  ',
    );

    final body = _sent(
      adapter.callsTo('PUT /sites/site-1/requests/r1/order').single,
    );
    expect(body['version'], '7');
    expect(body['expectedDeliveryDate'], '2027-02-03');
    expect(body['unitPrice'], 800);
    expect(body.containsKey('note'), isFalse);
    expect(body.containsKey('supplierId'), isFalse);
  });

  test('annulation : motif et remarque envoyés', () async {
    adapter.respond(
      'POST /sites/site-1/requests/r1/order/cancel',
      FakeResponse(
        200,
        body: requestJson(id: 'r1', status: 'Validated'),
      ),
    );

    await remote.cancelOrder(
      'site-1',
      'r1',
      reasonCode: 'Other',
      reasonNote: ' Fournisseur fermé ',
    );

    final body = _sent(
      adapter.callsTo('POST /sites/site-1/requests/r1/order/cancel').single,
    );
    expect(body['reasonCode'], 'Other');
    expect(body['reasonNote'], 'Fournisseur fermé');
  });
}

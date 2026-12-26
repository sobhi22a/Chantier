import 'dart:convert';

import 'package:chantier_mobile/core/api/api_clients.dart';
import 'package:chantier_mobile/core/config/app_config.dart';
import 'package:chantier_mobile/core/network/dio_client.dart';
import 'package:chantier_mobile/core/network/session_events.dart';
import 'package:chantier_mobile/core/storage/token_pair.dart';
import 'package:chantier_mobile/features/cash/data/cash_follow_remote.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/memory_token_store.dart';

Map<String, Object?> _box() => {
  'id': 'box-1',
  'clientId': null,
  'number': 'CAI-001',
  'siteId': 'site-1',
  'siteCode': 'ECO-1',
  'siteName': 'Ecole 1',
  'siteNameAr': null,
  'holderUserId': 'user-chef',
  'holderName': 'Karim B.',
  'status': 'Open',
  'openedOn': '2026-12-20',
  'closedAt': null,
  'closedByName': null,
  'lowBalanceThreshold': null,
  'balance': 0,
  'available': 0,
  'pendingFundingAmount': 5000,
  'pendingReturnAmount': 0,
  'receivedAmount': 0,
  'returnedAmount': 0,
  'spentAmount': 0,
  'toControlCount': 0,
  'toControlAmount': 0,
  'rejectedAmount': 0,
  'lastHolderOperationAt': null,
  'marks': <String>[],
  'version': 'v1',
  'createdAt': '2026-12-20T08:00:00Z',
  'createdByName': null,
};

Map<String, Object?> _result(String kind) => {
  'transfer': {
    'id': 'tr-1',
    'clientId': 'c-1',
    'clientCreatedAt': null,
    'cashBoxId': 'box-1',
    'siteId': 'site-1',
    'siteCode': 'ECO-1',
    'kind': kind,
    'number': 'ALM-001',
    'amount': 5000,
    'date': '2026-12-24',
    'paymentMode': 'Cash',
    'reference': null,
    'note': null,
    'status': 'AwaitingConfirmation',
    'observedByDirection': false,
    'dispute': null,
    'confirmedAt': null,
    'confirmedByName': null,
    'cancellation': null,
    'marks': <String>[],
    'version': 'v1',
    'createdAt': '2026-12-24T08:00:00Z',
    'createdByName': null,
  },
  'cashBox': _box(),
};

Map<String, Object?> _sent(RecordedRequest call) {
  final body = call.body;
  return (body is String ? jsonDecode(body) : body)! as Map<String, Object?>;
}

/// Le serveur n'accepte qu'une date `yyyy-MM-dd` : le client genere enverrait un ISO complet
/// (« 2026-12-24T00:00:00.000 », refuse en 400), donc l'alimentation et la restitution constatee
/// passent par le client HTTP avec la date nue.
void main() {
  late FakeHttpAdapter adapter;
  late CashFollowRemoteSource remote;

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
    remote = CashFollowRemoteSource(
      ApiClients(config: config, dioClient: client),
      client,
    );
  });

  test(
    'alimentation : date « yyyy-MM-dd », montant, mode et clientId',
    () async {
      adapter.respond(
        'POST /cash-boxes/box-1/fundings',
        FakeResponse(201, body: _result('Funding')),
      );

      final result = await remote.fund(
        'box-1',
        clientId: 'c-1',
        amount: 5000,
        date: DateTime(2026, 12, 4, 15, 30),
        paymentMode: 'Cheque',
        reference: '  ',
        note: 'Remise au bureau',
      );

      expect(result.transfer.number, 'ALM-001');
      final body = _sent(
        adapter.callsTo('POST /cash-boxes/box-1/fundings').single,
      );
      expect(body['date'], '2026-12-04');
      expect(body['amount'], 5000);
      expect(body['paymentMode'], 'Cheque');
      expect(body['clientId'], 'c-1');
      expect(body['reference'], isNull);
      expect(body['note'], 'Remise au bureau');
    },
  );

  test(
    'restitution constatée : date nue et remarque obligatoire envoyée',
    () async {
      adapter.respond(
        'POST /cash-boxes/box-1/returns/observed',
        FakeResponse(201, body: _result('Return')),
      );

      await remote.observedReturn(
        'box-1',
        clientId: 'c-2',
        amount: 2000,
        date: DateTime(2026, 1, 9),
        paymentMode: 'Cash',
        reasonNote: ' Chef absent ',
      );

      final body = _sent(
        adapter.callsTo('POST /cash-boxes/box-1/returns/observed').single,
      );
      expect(body['date'], '2026-01-09');
      expect(body['reasonNote'], 'Chef absent');
    },
  );
}

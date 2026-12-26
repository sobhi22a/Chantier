import 'dart:convert';

import 'package:chantier_mobile/core/api/api_clients.dart';
import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/config/app_config.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/network/dio_client.dart';
import 'package:chantier_mobile/core/network/session_events.dart';
import 'package:chantier_mobile/core/storage/token_pair.dart';
import 'package:chantier_mobile/features/sites/data/sites_admin_remote.dart';
import 'package:chantier_mobile/features/sites/presentation/admin/site_form_screen.dart';
import 'package:chantier_mobile/features/sites/presentation/admin/site_members_screen.dart';
import 'package:chantier_mobile/features/sites/presentation/admin/site_types_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/api_json.dart';
import '../../support/fake_http_adapter.dart';
import '../../support/memory_token_store.dart';
import '../../support/pump_app.dart';

class _MockRemote extends Mock implements SitesAdminRemote {}

SiteTypeResponse _type(
  String code,
  String name, {
  bool system = false,
  bool active = true,
}) => SiteTypeResponse.fromJson({
  'id': 't-$code',
  'code': code,
  'nameFr': name,
  'nameAr': null,
  'isSystem': system,
  'isActive': active,
  'version': '1',
});

SiteResponse _site({double? amount}) =>
    SiteResponse.fromJson(siteJson(id: 'site-1', contractAmount: amount));

Map<String, Object?> _sent(RecordedRequest call) {
  final body = call.body;
  return (body is String ? jsonDecode(body) : body)! as Map<String, Object?>;
}

void main() {
  late _MockRemote remote;

  setUpAll(
    () => registerFallbackValue(
      const SiteInput(name: '', type: '', wilaya: '', commune: '', owner: ''),
    ),
  );

  setUp(() {
    remote = _MockRemote();
    when(
      () => remote.siteTypes(includeInactive: any(named: 'includeInactive')),
    ).thenAnswer(
      (_) async => [_type('School', 'École', system: true), _type('X', 'Pont')],
    );
    when(remote.wilayas).thenAnswer(
      (_) async => const [
        WilayaResponse(code: '09', nameFr: 'Blida', nameAr: 'البليدة'),
        WilayaResponse(code: '16', nameFr: 'Alger', nameAr: 'الجزائر'),
      ],
    );
    when(() => remote.communes(any())).thenAnswer(
      (_) async => const [
        CommuneResponse(nameFr: 'Boufarik', nameAr: 'بوفاريك'),
      ],
    );
  });

  Future<void> pumpScreen(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(900, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(home: home));
    await tester.pumpAndSettle();
  }

  group('formulaire chantier', () {
    testWidgets('création : champs obligatoires signalés, rien envoyé', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        SiteFormScreen(remote: remote, canEditAmount: true),
      );
      await tester.tap(find.text('Créer le chantier'));
      await tester.pumpAndSettle();
      expect(find.text('Champ obligatoire.'), findsWidgets);
      expect(
        find.text('3 à 30 caractères : majuscules, chiffres et tirets.'),
        findsOneWidget,
      );
      verifyNever(() => remote.createSite(any(), code: any(named: 'code')));
    });

    testWidgets('modification : montant masqué sans ContractAmount.View', (
      tester,
    ) async {
      when(
        () => remote.site('site-1'),
      ).thenAnswer((_) async => _site(amount: 1000));
      await pumpScreen(
        tester,
        SiteFormScreen(remote: remote, siteId: 'site-1', canEditAmount: false),
      );
      expect(find.textContaining('(DZD)'), findsNothing);
      expect(find.widgetWithText(TextField, 'Code du chantier'), findsNothing);
    });

    testWidgets('modification : envoi avec la version et sans montant', (
      tester,
    ) async {
      when(() => remote.site('site-1')).thenAnswer((_) async => _site());
      when(
        () => remote.updateSite(
          any(),
          any(),
          version: any(named: 'version'),
          withAmount: any(named: 'withAmount'),
        ),
      ).thenAnswer((_) async => _site());
      await pumpScreen(
        tester,
        SiteFormScreen(remote: remote, siteId: 'site-1', canEditAmount: false),
      );
      await tester.tap(find.text('Enregistrer le chantier'));
      await tester.pumpAndSettle();
      final captured =
          verify(
                () => remote.updateSite(
                  'site-1',
                  captureAny(),
                  version: '48213',
                  withAmount: false,
                ),
              ).captured.single
              as SiteInput;
      expect(captured.name, 'École UV18');
      expect(captured.wilaya, 'Blida');
    });

    testWidgets('version périmée : chantier relu et message', (tester) async {
      when(() => remote.site('site-1')).thenAnswer((_) async => _site());
      when(
        () => remote.updateSite(
          any(),
          any(),
          version: any(named: 'version'),
          withAmount: any(named: 'withAmount'),
        ),
      ).thenThrow(
        const ConflictApiException(status: 409, code: 'CONFLIT_VERSION'),
      );
      await pumpScreen(
        tester,
        SiteFormScreen(remote: remote, siteId: 'site-1', canEditAmount: false),
      );
      await tester.tap(find.text('Enregistrer le chantier'));
      await tester.pumpAndSettle();
      verify(() => remote.site('site-1')).called(2);
      expect(find.textContaining('modifié entre-temps'), findsOneWidget);
    });
  });

  group('personnes affectées', () {
    testWidgets('liste, retrait confirmé et affectation', (tester) async {
      final members = [
        SiteMemberResponse.fromJson({
          'userId': 'u1',
          'fullName': 'Mourad B.',
          'role': 'ChefChantier',
          'assignedAt': '2026-11-24T08:10:00Z',
        }),
      ];
      when(() => remote.members('site-1')).thenAnswer((_) async => members);
      when(() => remote.activeUsers(query: any(named: 'query'))).thenAnswer(
        (_) async => [
          UserResponse.fromJson({
            ...userJson(id: 'u1', fullName: 'Mourad B.'),
            'isActive': true,
            'deactivatedAt': null,
            'version': '1',
            'createdAt': null,
            'createdByName': null,
            'updatedAt': null,
            'updatedByName': null,
          }),
          UserResponse.fromJson({
            ...userJson(id: 'u2', fullName: 'Karim A.', role: 'Achats'),
            'isActive': true,
            'deactivatedAt': null,
            'version': '1',
            'createdAt': null,
            'createdByName': null,
            'updatedAt': null,
            'updatedByName': null,
          }),
        ],
      );
      when(() => remote.assignMember(any(), any())).thenAnswer((_) async {});
      when(() => remote.removeMember(any(), any())).thenAnswer((_) async {});
      await pumpScreen(
        tester,
        SiteMembersScreen(remote: remote, siteId: 'site-1', canPick: true),
      );
      // Seul le compte pas encore affecté est proposé.
      expect(find.byKey(const ValueKey('add-u2')), findsOneWidget);
      expect(find.byKey(const ValueKey('add-u1')), findsNothing);

      await tester.tap(find.byTooltip('Affecter une personne').last);
      await tester.pumpAndSettle();
      verify(() => remote.assignMember('site-1', 'u2')).called(1);

      await tester.tap(find.byTooltip('Retirer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Retirer').last);
      await tester.pumpAndSettle();
      verify(() => remote.removeMember('site-1', 'u1')).called(1);
    });

    testWidgets('sans Users.View : pas de recherche de comptes', (
      tester,
    ) async {
      when(() => remote.members('site-1')).thenAnswer((_) async => const []);
      await pumpScreen(
        tester,
        SiteMembersScreen(remote: remote, siteId: 'site-1', canPick: false),
      );
      expect(find.text('Rechercher un compte'), findsNothing);
      verifyNever(() => remote.activeUsers(query: any(named: 'query')));
    });
  });

  group('types d\'ouvrage', () {
    testWidgets('désactiver, et pas de suppression d\'un type de départ', (
      tester,
    ) async {
      when(
        () => remote.deactivateSiteType(any()),
      ).thenAnswer((_) async => _type('X', 'Pont', active: false));
      await pumpScreen(
        tester,
        SiteTypesScreen(
          remote: remote,
          canCreate: true,
          canUpdate: true,
          canDelete: true,
        ),
      );
      expect(find.text('École'), findsOneWidget);
      expect(find.text('Type de départ'), findsOneWidget);

      await tester.tap(find.byType(PopupMenuButton<String>).first);
      await tester.pumpAndSettle();
      expect(find.text('Supprimer'), findsNothing);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(PopupMenuButton<String>).last);
      await tester.pumpAndSettle();
      expect(find.text('Supprimer'), findsOneWidget);
      await tester.tap(find.text('Désactiver'));
      await tester.pumpAndSettle();
      verify(() => remote.deactivateSiteType('t-X')).called(1);
    });

    testWidgets('sans droit de création : pas de bouton « Nouveau type »', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        SiteTypesScreen(
          remote: remote,
          canCreate: false,
          canUpdate: false,
          canDelete: false,
        ),
      );
      expect(find.text('Nouveau type'), findsNothing);
    });
  });

  group('dates envoyées au serveur', () {
    late FakeHttpAdapter adapter;
    late SitesAdminRemoteSource source;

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
      source = SitesAdminRemoteSource(
        ApiClients(config: config, dioClient: client),
        client,
      );
    });

    const input = SiteInput(
      name: ' École Nord ',
      nameAr: ' ',
      type: 'School',
      wilaya: 'Blida',
      commune: 'Boufarik',
      owner: 'DEP',
      contractAmount: 1500000,
      delayDays: 300,
      odsDate: null,
    );

    test('création : date nue et code', () async {
      adapter.respond(
        'POST /sites',
        FakeResponse(201, body: siteJson(id: 'site-2')),
      );
      await source.createSite(
        SiteInput(
          name: input.name,
          nameAr: input.nameAr,
          type: input.type,
          wilaya: input.wilaya,
          commune: input.commune,
          owner: input.owner,
          contractAmount: input.contractAmount,
          delayDays: input.delayDays,
          odsDate: DateTime(2027, 1, 9, 23),
        ),
        code: 'ECO-002',
      );
      final body = _sent(adapter.callsTo('POST /sites').single);
      expect(body['odsDate'], '2027-01-09');
      expect(body['code'], 'ECO-002');
      expect(body['name'], 'École Nord');
      expect(body['nameAr'], isNull);
      expect(body['contractAmount'], 1500000);
    });

    test('modification : montant seulement avec le droit', () async {
      adapter.respond(
        'PUT /sites/site-1',
        FakeResponse(200, body: siteJson(id: 'site-1')),
      );
      await source.updateSite('site-1', input, version: '9', withAmount: false);
      final body = _sent(adapter.callsTo('PUT /sites/site-1').single);
      expect(body['version'], '9');
      expect(body.containsKey('contractAmount'), isFalse);
    });
  });
}

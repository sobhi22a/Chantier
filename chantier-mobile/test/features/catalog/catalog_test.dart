import 'dart:convert';

import 'package:chantier_mobile/core/api/api_clients.dart';
import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/config/app_config.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/network/dio_client.dart';
import 'package:chantier_mobile/core/network/session_events.dart';
import 'package:chantier_mobile/core/storage/token_pair.dart';
import 'package:chantier_mobile/features/catalog/data/catalog_remote.dart';
import 'package:chantier_mobile/features/catalog/domain/catalog_product.dart';
import 'package:chantier_mobile/features/catalog/presentation/product_form_screen.dart';
import 'package:chantier_mobile/features/catalog/presentation/products_screen.dart';
import 'package:chantier_mobile/features/catalog/presentation/supplier_form_screen.dart';
import 'package:chantier_mobile/features/catalog/presentation/suppliers_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/api_json.dart';
import '../../support/fake_http_adapter.dart';
import '../../support/memory_token_store.dart';
import '../../support/pump_app.dart';

class _MockRemote extends Mock implements CatalogRemote {}

CatalogProduct _cement({
  String version = '5',
  double mass = 50,
  bool active = true,
  Map<String, double> prices = const {'sac': 780},
}) => CatalogProduct(
  id: 'p1',
  nameFr: 'Ciment CPJ 42,5',
  category: 'Binders',
  allowedUnits: const ['kg', 't', 'sac'],
  defaultUnit: 'sac',
  bagMassKg: mass,
  isActive: active,
  version: version,
  unitPrices: prices,
);

SupplierResponse _supplier({String version = '3', String? phone}) =>
    SupplierResponse.fromJson({
      ...supplierJson(id: 's1', name: 'Cimenterie Sigma'),
      'productIds': ['p1'],
      'version': version,
      'phone': phone,
    });

PagedResultOfSupplierResponse _suppliers(List<SupplierResponse> items) =>
    PagedResultOfSupplierResponse(
      items: items,
      page: 1,
      pageSize: 50,
      totalCount: items.length,
    );

Map<String, Object?> _sent(RecordedRequest call) {
  final body = call.body;
  return (body is String ? jsonDecode(body) : body)! as Map<String, Object?>;
}

void main() {
  late _MockRemote remote;

  setUpAll(
    () => registerFallbackValue(
      const ProductInput(
        nameFr: '',
        category: 'Other',
        allowedUnits: [],
        defaultUnit: '',
        unitPrices: {},
      ),
    ),
  );

  void stubProducts(List<CatalogProduct> items, {int? total}) =>
      when(
        () => remote.products(
          query: any(named: 'query'),
          category: any(named: 'category'),
          isActive: any(named: 'isActive'),
          missingPrice: any(named: 'missingPrice'),
          page: any(named: 'page'),
          pageSize: any(named: 'pageSize'),
        ),
      ).thenAnswer(
        (_) async =>
            CatalogProductPage(items: items, totalCount: total ?? items.length),
      );

  setUp(() {
    remote = _MockRemote();
    when(remote.activeUnitCodes).thenAnswer((_) async => measureUnitCodes);
    stubProducts([_cement()]);
  });

  Future<void> pumpScreen(
    WidgetTester tester,
    Widget home, {
    Locale locale = const Locale('fr'),
  }) async {
    tester.view.physicalSize = const Size(900, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(home: home, locale: locale));
    await tester.pumpAndSettle();
  }

  group('regles (miroir du serveur et du web)', () {
    test('un seul prix pour sac, kg et t ; un prix par autre unite', () {
      expect(priceUnits(['kg', 't', 'sac'], 'sac'), ['sac']);
      expect(priceUnits(['m2', 'sac', 'kg'], 'm2'), ['m2', 'sac']);
      // Une unite deja chiffree est gardee de preference.
      expect(priceUnits(['m2', 'kg', 'sac'], 'm2', ['sac']), ['m2', 'sac']);
      expect(priceUnits([], ''), isEmpty);
    });

    test('masse du sac : positive, trois decimales au plus', () {
      expect(parseBagMass('50'), 50);
      expect(parseBagMass('42,5'), 42.5);
      expect(parseBagMass('0'), isNull);
      expect(parseBagMass('1,2345'), isNull);
      expect(parseBagMass('abc'), isNull);
    });

    test('telephone algerien', () {
      expect(supplierPhonePattern.hasMatch('0550 00 00 21'), isTrue);
      expect(supplierPhonePattern.hasMatch('0550000021'), isTrue);
      expect(supplierPhonePattern.hasMatch('0450000021'), isFalse);
      expect(supplierPhonePattern.hasMatch('055000002'), isFalse);
    });
  });

  group('produits', () {
    Widget list({
      bool withPrices = true,
      bool canManage = true,
      VoidCallback? onChanged,
      Future<bool?> Function(CatalogProduct?)? onEdit,
    }) => ProductsScreen(
      remote: remote,
      withPrices: withPrices,
      canCreate: canManage,
      canUpdate: canManage,
      onEdit: onEdit ?? (_) async => null,
      onChanged: onChanged,
    );

    testWidgets('prix affiche avec Prices.View', (tester) async {
      await pumpScreen(tester, list());
      expect(find.textContaining('780,00'), findsOneWidget);
      expect(find.text('Sans prix'), findsOneWidget);
      expect(find.text('Nouveau produit'), findsOneWidget);
    });

    testWidgets('sans droit : ni prix, ni filtre, ni action', (tester) async {
      await pumpScreen(tester, list(withPrices: false, canManage: false));
      expect(find.textContaining('780'), findsNothing);
      expect(find.text('Sans prix'), findsNothing);
      expect(find.text('Nouveau produit'), findsNothing);
      expect(find.byType(PopupMenuButton<String>), findsNothing);
    });

    testWidgets('desactiver relance la synchronisation', (tester) async {
      var changed = 0;
      when(
        () => remote.setProductActive('p1', active: false),
      ).thenAnswer((_) async => _cement(active: false));
      await pumpScreen(tester, list(onChanged: () => changed++));
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Désactiver'));
      await tester.pumpAndSettle();
      verify(() => remote.setProductActive('p1', active: false)).called(1);
      expect(changed, 1);
    });

    testWidgets('« Voir plus » charge la page suivante', (tester) async {
      stubProducts([_cement()], total: 2);
      await pumpScreen(tester, list());
      await tester.tap(find.text('Voir plus'));
      await tester.pumpAndSettle();
      verify(
        () => remote.products(
          query: any(named: 'query'),
          page: 2,
          pageSize: productsPageSize,
        ),
      ).called(1);
    });

    testWidgets('creation : champs signales, rien envoye', (tester) async {
      await pumpScreen(tester, ProductFormScreen(remote: remote));
      await tester.tap(find.text('Créer le produit'));
      await tester.pumpAndSettle();
      expect(find.text('Le nom du produit est obligatoire.'), findsOneWidget);
      expect(find.text('Choisissez au moins une unité.'), findsOneWidget);
      verifyNever(() => remote.createProduct(any()));
    });

    testWidgets('creation : la premiere unite devient le defaut', (
      tester,
    ) async {
      when(
        () => remote.createProduct(any()),
      ).thenAnswer((_) async => _cement());
      await pumpScreen(tester, ProductFormScreen(remote: remote));
      await tester.enterText(find.byType(TextField).first, 'Sable 0/3');
      await tester.tap(find.byKey(const ValueKey('unit-m3')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('price-m3')), '2500,50');
      await tester.tap(find.text('Créer le produit'));
      await tester.pumpAndSettle();
      final input =
          verify(() => remote.createProduct(captureAny())).captured.single
              as ProductInput;
      expect(input.defaultUnit, 'm3');
      expect(input.unitPrices, {'m3': 2500.5});
      expect(input.bagMassKg, isNull);
    });

    testWidgets('masse du sac changee : confirmation avant l\'envoi', (
      tester,
    ) async {
      when(
        () =>
            remote.updateProduct(any(), any(), version: any(named: 'version')),
      ).thenAnswer((_) async => _cement(mass: 25));
      await pumpScreen(
        tester,
        ProductFormScreen(remote: remote, product: _cement()),
      );
      await tester.enterText(find.widgetWithText(TextField, '50'), '25');
      await tester.tap(find.text('Enregistrer le produit'));
      await tester.pumpAndSettle();
      expect(find.text('Changer la masse du sac ?'), findsOneWidget);
      verifyNever(
        () =>
            remote.updateProduct(any(), any(), version: any(named: 'version')),
      );
      await tester.tap(find.text('Changer la masse'));
      await tester.pumpAndSettle();
      final input =
          verify(
                () => remote.updateProduct('p1', captureAny(), version: '5'),
              ).captured.single
              as ProductInput;
      expect(input.bagMassKg, 25);
      expect(input.unitPrices, {'sac': 780});
    });

    testWidgets('version perimee : produit relu puis nouvel envoi', (
      tester,
    ) async {
      when(() => remote.updateProduct(any(), any(), version: '5')).thenThrow(
        const ConflictApiException(status: 409, code: 'CONFLIT_VERSION'),
      );
      when(
        () => remote.updateProduct(any(), any(), version: '6'),
      ).thenAnswer((_) async => _cement(version: '7'));
      when(() => remote.product('p1')).thenAnswer(
        (_) async => _cement(version: '6', prices: const {'sac': 900}),
      );
      await pumpScreen(
        tester,
        ProductFormScreen(remote: remote, product: _cement()),
      );
      await tester.tap(find.text('Enregistrer le produit'));
      await tester.pumpAndSettle();
      expect(find.textContaining('modifié entre-temps'), findsOneWidget);
      expect(find.widgetWithText(TextField, '900,0'), findsOneWidget);
      await tester.tap(find.text('Enregistrer le produit'));
      await tester.pumpAndSettle();
      verify(() => remote.updateProduct('p1', any(), version: '6')).called(1);
    });

    testWidgets('formulaire en arabe', (tester) async {
      await pumpScreen(
        tester,
        ProductFormScreen(remote: remote),
        locale: const Locale('ar'),
      );
      expect(find.text('إنشاء المادة'), findsOneWidget);
    });
  });

  group('fournisseurs', () {
    testWidgets('telephone seulement avec SupplierPhone.View', (tester) async {
      when(
        () => remote.suppliers(
          query: any(named: 'query'),
          isActive: any(named: 'isActive'),
          page: any(named: 'page'),
          pageSize: any(named: 'pageSize'),
        ),
      ).thenAnswer((_) async => _suppliers([_supplier(phone: '0550000021')]));
      Widget screen({required bool phone}) => SuppliersScreen(
        key: ValueKey(phone),
        remote: remote,
        showPhone: phone,
        canCreate: false,
        canUpdate: false,
        onEdit: (_) async => null,
      );
      await pumpScreen(tester, screen(phone: false));
      expect(find.textContaining('Cimenterie Sigma'), findsOneWidget);
      expect(find.textContaining('0550000021'), findsNothing);
      expect(find.text('Nouveau fournisseur'), findsNothing);
      await pumpScreen(tester, screen(phone: true));
      expect(find.textContaining('0550000021'), findsOneWidget);
    });

    testWidgets('numero invalide signale, puis creation avec produits', (
      tester,
    ) async {
      when(
        () => remote.createSupplier(
          name: any(named: 'name'),
          phone: any(named: 'phone'),
          productIds: any(named: 'productIds'),
        ),
      ).thenAnswer((_) async => _supplier());
      await pumpScreen(
        tester,
        SupplierFormScreen(remote: remote, canEditPhone: true),
      );
      await tester.enterText(find.byType(TextField).first, 'Sigma');
      await tester.enterText(find.byType(TextField).last, '0123');
      await tester.tap(find.text('Créer le fournisseur'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Numéro invalide'), findsOneWidget);

      await tester.enterText(find.byType(TextField).last, '0550 00 00 21');
      await tester.tap(find.text('Choisir les produits'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(CheckboxListTile));
      await tester.tap(find.text('Terminé'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Créer le fournisseur'));
      await tester.pumpAndSettle();
      verify(
        () => remote.createSupplier(
          name: 'Sigma',
          phone: '0550 00 00 21',
          productIds: ['p1'],
        ),
      ).called(1);
    });

    testWidgets('version perimee : fournisseur relu', (tester) async {
      when(
        () => remote.updateSupplier(
          any(),
          version: any(named: 'version'),
          name: any(named: 'name'),
          phone: any(named: 'phone'),
          productIds: any(named: 'productIds'),
        ),
      ).thenThrow(
        const ConflictApiException(status: 409, code: 'CONFLIT_VERSION'),
      );
      when(
        () => remote.supplier('s1'),
      ).thenAnswer((_) async => _supplier(version: '4'));
      await pumpScreen(
        tester,
        SupplierFormScreen(
          remote: remote,
          canEditPhone: false,
          supplier: _supplier(),
        ),
      );
      expect(find.text('Téléphone (facultatif)'), findsNothing);
      await tester.tap(find.text('Enregistrer le fournisseur'));
      await tester.pumpAndSettle();
      verify(() => remote.supplier('s1')).called(1);
      expect(find.textContaining('modifié entre-temps'), findsOneWidget);
    });
  });

  group('requetes envoyees', () {
    late FakeHttpAdapter adapter;
    late CatalogRemoteSource source;

    Map<String, Object?> productBody() => {
      ...productJson(id: 'p1'),
      'unitPrices': [
        {'unit': 'sac', 'price': 780},
      ],
    };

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
      source = CatalogRemoteSource(
        ApiClients(config: config, dioClient: client),
        client,
      );
    });

    test('modification : version, codes d\'unite et prix', () async {
      adapter.respond(
        'PUT /products/p1',
        FakeResponse(200, body: productBody()),
      );
      final saved = await source.updateProduct(
        'p1',
        const ProductInput(
          nameFr: ' Ciment ',
          nameAr: ' ',
          category: 'Binders',
          allowedUnits: ['kg', 'sac'],
          defaultUnit: 'sac',
          bagMassKg: 50,
          unitPrices: {'sac': 780},
        ),
        version: '5',
      );
      expect(saved.unitPrices, {'sac': 780});
      expect(_sent(adapter.callsTo('PUT /products/p1').single), {
        'version': '5',
        'nameFr': 'Ciment',
        'nameAr': null,
        'category': 'Binders',
        'allowedUnits': ['kg', 'sac'],
        'defaultUnit': 'sac',
        'bagMassKg': 50,
        'unitPrices': [
          {'unit': 'sac', 'price': 780},
        ],
      });
    });

    test('desactivation d\'un produit', () async {
      adapter.respond(
        'POST /products/p1/deactivate',
        FakeResponse(200, body: productBody()),
      );
      await source.setProductActive('p1', active: false);
      expect(adapter.callsTo('POST /products/p1/deactivate'), hasLength(1));
    });
  });
}

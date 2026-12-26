import 'package:chantier_mobile/core/api/api_clients.dart';
import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/network/dio_client.dart';
import 'package:chantier_mobile/features/catalog/domain/catalog_product.dart';

/// Catalogue (produits, fournisseurs, prix), **en ligne seulement** : le telephone garde une copie
/// du catalogue pour les demandes, mais sa gestion se fait sur le serveur (parite web, M-4).
abstract class CatalogRemote {
  Future<CatalogProductPage> products({
    String? query,
    String? category,
    bool? isActive,
    bool? missingPrice,
    int page = 1,
    int pageSize = 50,
  });
  Future<CatalogProduct> product(String id);
  Future<CatalogProduct> createProduct(ProductInput input);
  Future<CatalogProduct> updateProduct(
    String id,
    ProductInput input, {
    required String version,
  });
  Future<CatalogProduct> setProductActive(String id, {required bool active});

  /// Codes des unites actives (les unites desactivees ne se proposent plus).
  Future<List<String>> activeUnitCodes();

  Future<PagedResultOfSupplierResponse> suppliers({
    String? query,
    bool? isActive,
    int page = 1,
    int pageSize = 50,
  });
  Future<SupplierResponse> supplier(String id);
  Future<SupplierResponse> createSupplier({
    required String name,
    String? phone,
    required List<String> productIds,
  });
  Future<SupplierResponse> updateSupplier(
    String id, {
    required String version,
    required String name,
    String? phone,
    required List<String> productIds,
  });
  Future<SupplierResponse> setSupplierActive(String id, {required bool active});
}

class CatalogRemoteSource implements CatalogRemote {
  CatalogRemoteSource(this._clients, this._http);

  final ApiClients _clients;
  final DioClient _http;

  static String? _blankToNull(String? text) {
    final trimmed = text?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  Map<String, Object?> _body(ProductInput input) => {
    'nameFr': input.nameFr.trim(),
    'nameAr': _blankToNull(input.nameAr),
    'category': input.category,
    'allowedUnits': input.allowedUnits,
    'defaultUnit': input.defaultUnit,
    'bagMassKg': input.allowedUnits.contains('sac') ? input.bagMassKg : null,
    'unitPrices': [
      for (final entry in input.unitPrices.entries)
        {'unit': entry.key, 'price': entry.value},
    ],
  };

  @override
  Future<CatalogProductPage> products({
    String? query,
    String? category,
    bool? isActive,
    bool? missingPrice,
    int page = 1,
    int pageSize = 50,
  }) async {
    final response = await _http.get<Map<String, dynamic>>(
      '/products',
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
        if (_blankToNull(query) != null) 'q': _blankToNull(query),
        'category': ?category,
        'isActive': ?isActive,
        'missingPrice': ?missingPrice,
      },
    );
    final data = response.data!;
    return CatalogProductPage(
      items: [
        for (final item in data['items']! as List<Object?>)
          CatalogProduct.fromJson((item! as Map).cast<String, Object?>()),
      ],
      totalCount: data['totalCount']! as int,
    );
  }

  @override
  Future<CatalogProduct> product(String id) async {
    final response = await _http.get<Map<String, dynamic>>('/products/$id');
    return CatalogProduct.fromJson(response.data!);
  }

  @override
  Future<CatalogProduct> createProduct(ProductInput input) async {
    final response = await _http.post<Map<String, dynamic>>(
      '/products',
      data: _body(input),
    );
    return CatalogProduct.fromJson(response.data!);
  }

  @override
  Future<CatalogProduct> updateProduct(
    String id,
    ProductInput input, {
    required String version,
  }) async {
    final response = await _http.put<Map<String, dynamic>>(
      '/products/$id',
      data: {'version': version, ..._body(input)},
    );
    return CatalogProduct.fromJson(response.data!);
  }

  @override
  Future<CatalogProduct> setProductActive(
    String id, {
    required bool active,
  }) async {
    final response = await _http.post<Map<String, dynamic>>(
      '/products/$id/${active ? 'activate' : 'deactivate'}',
    );
    return CatalogProduct.fromJson(response.data!);
  }

  @override
  Future<List<String>> activeUnitCodes() async => [
    for (final unit in (await ApiClients.guard(
      () => _clients.units.unitsList(includeInactive: false),
    )).items)
      unit.code,
  ];

  @override
  Future<PagedResultOfSupplierResponse> suppliers({
    String? query,
    bool? isActive,
    int page = 1,
    int pageSize = 50,
  }) => ApiClients.guard(
    () => _clients.suppliers.suppliersList(
      page: page,
      pageSize: pageSize,
      q: _blankToNull(query),
      isActive: isActive,
    ),
  );

  @override
  Future<SupplierResponse> supplier(String id) =>
      ApiClients.guard(() => _clients.suppliers.suppliersGet(supplierId: id));

  @override
  Future<SupplierResponse> createSupplier({
    required String name,
    String? phone,
    required List<String> productIds,
  }) => ApiClients.guard(
    () => _clients.suppliers.suppliersCreate(
      body: CreateSupplierRequest(
        name: name.trim(),
        phone: _blankToNull(phone),
        productIds: productIds,
      ),
    ),
  );

  @override
  Future<SupplierResponse> updateSupplier(
    String id, {
    required String version,
    required String name,
    String? phone,
    required List<String> productIds,
  }) => ApiClients.guard(
    () => _clients.suppliers.suppliersUpdate(
      supplierId: id,
      body: UpdateSupplierRequest(
        version: version,
        name: name.trim(),
        phone: _blankToNull(phone),
        productIds: productIds,
      ),
    ),
  );

  @override
  Future<SupplierResponse> setSupplierActive(
    String id, {
    required bool active,
  }) => ApiClients.guard(
    () => active
        ? _clients.suppliers.suppliersActivate(supplierId: id)
        : _clients.suppliers.suppliersDeactivate(supplierId: id),
  );
}

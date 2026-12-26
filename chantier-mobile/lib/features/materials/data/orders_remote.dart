import 'package:chantier_mobile/core/api/api_clients.dart';
import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/network/dio_client.dart';

/// Une ligne d'un bon de commande a creer.
class PurchaseOrderLineInput {
  const PurchaseOrderLineInput({
    required this.requestId,
    this.expectedAmount,
    this.unitPrice,
  });

  final String requestId;

  /// Montant vu a l'apercu : la ligne est refusee s'il a change depuis.
  final double? expectedAmount;

  /// Seulement un prix different de la fiche produit.
  final double? unitPrice;
}

/// Commandes de demandes validees, **en ligne seulement** (Achats, Admin) : demandes a commander,
/// apercu des prix, creation d'un bon, lecture d'un bon. Montants et totaux viennent du serveur ;
/// le telephone ne calcule rien. Toute methode leve une `ApiException` typee.
abstract interface class OrdersRemote {
  /// Demandes validees de tous les chantiers affectes, urgence puis date de besoin.
  Future<PagedResultOfMaterialRequestResponse> toOrder({required int page});

  /// Apercu : prix de la fiche (ou prix saisi), montant de chaque demande et motif de refus.
  Future<OrderPreviewResponse> preview(Map<String, double?> unitPriceByRequest);

  /// Dernier fournisseur actif de chaque produit.
  Future<List<LastSupplierResponse>> lastSuppliers(List<String> productIds);

  /// Fournisseurs actifs.
  Future<List<SupplierResponse>> suppliers();

  /// Cree un bon `BC-nnn` (tout ou rien). [clientId] rend un renvoi idempotent.
  Future<PurchaseOrderResponse> createPurchaseOrder(
    String siteId, {
    required String clientId,
    required String supplierId,
    required DateTime orderDate,
    DateTime? expectedDeliveryDate,
    String? purchaseOrderNumber,
    String? note,
    required List<PurchaseOrderLineInput> lines,
  });

  Future<PurchaseOrderDetailResponse> purchaseOrder(
    String siteId,
    String purchaseOrderId,
  );

  /// Demande en entier, lue en ligne : donne la commande, sa `version` et ses champs commerciaux.
  Future<MaterialRequestDetailResponse> requestDetail(
    String siteId,
    String requestId,
  );

  /// Modifie la commande d'une demande (seuls les champs donnes changent ; une valeur posee se
  /// remplace, elle ne s'efface pas). 409 `CONFLIT_VERSION` si [version] est perimee.
  Future<MaterialRequestDetailResponse> updateOrder(
    String siteId,
    String requestId, {
    required String version,
    String? supplierId,
    DateTime? expectedDeliveryDate,
    double? unitPrice,
    String? purchaseOrderNumber,
    String? note,
  });

  /// Annule la commande (sans livraison retenue) avec un motif : la demande redevient validee.
  Future<MaterialRequestDetailResponse> cancelOrder(
    String siteId,
    String requestId, {
    String? reasonCode,
    String? reasonNote,
  });
}

class OrdersRemoteSource implements OrdersRemote {
  OrdersRemoteSource(this._clients, this._http);

  final ApiClients _clients;
  final DioClient _http;

  static const int pageSize = 50;

  /// `yyyy-MM-dd` : le serveur refuse une date avec heure (le client genere envoie un ISO complet).
  static String _dateOnly(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static String? _blankToNull(String? text) {
    final trimmed = text?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  Future<PagedResultOfMaterialRequestResponse> toOrder({required int page}) =>
      ApiClients.guard(
        () => _clients.crossSiteRequests.crossSiteRequestsList(
          view: 'toOrder',
          page: page,
          pageSize: pageSize,
        ),
      );

  @override
  Future<OrderPreviewResponse> preview(
    Map<String, double?> unitPriceByRequest,
  ) => ApiClients.guard(
    () => _clients.orderSuggestions.orderSuggestionsPrices(
      body: OrderPreviewRequest(
        lines: [
          for (final entry in unitPriceByRequest.entries)
            OrderPreviewLineRequest(
              requestId: entry.key,
              unitPrice: entry.value,
            ),
        ],
      ),
    ),
  );

  @override
  Future<List<LastSupplierResponse>> lastSuppliers(List<String> productIds) =>
      productIds.isEmpty
      ? Future.value(const [])
      : ApiClients.guard(
          () => _clients.orderSuggestions.orderSuggestionsLastSuppliers(
            productId: productIds,
          ),
        );

  @override
  Future<List<SupplierResponse>> suppliers() async => (await ApiClients.guard(
    () => _clients.suppliers.suppliersList(pageSize: 200, isActive: true),
  )).items;

  @override
  Future<PurchaseOrderResponse> createPurchaseOrder(
    String siteId, {
    required String clientId,
    required String supplierId,
    required DateTime orderDate,
    DateTime? expectedDeliveryDate,
    String? purchaseOrderNumber,
    String? note,
    required List<PurchaseOrderLineInput> lines,
  }) async {
    final response = await _http.post<Map<String, dynamic>>(
      '/sites/$siteId/purchase-orders',
      data: {
        'clientId': clientId,
        'supplierId': supplierId,
        'orderDate': _dateOnly(orderDate),
        'expectedDeliveryDate': expectedDeliveryDate == null
            ? null
            : _dateOnly(expectedDeliveryDate),
        'note': _blankToNull(note),
        if (_blankToNull(purchaseOrderNumber) != null)
          'purchaseOrderNumber': _blankToNull(purchaseOrderNumber),
        'lines': [
          for (final line in lines)
            {
              'requestId': line.requestId,
              'expectedAmount': line.expectedAmount,
              if (line.unitPrice != null) 'unitPrice': line.unitPrice,
            },
        ],
      },
    );
    return PurchaseOrderResponse.fromJson(response.data!);
  }

  @override
  Future<PurchaseOrderDetailResponse> purchaseOrder(
    String siteId,
    String purchaseOrderId,
  ) => ApiClients.guard(
    () => _clients.purchaseOrders.purchaseOrdersGet(
      siteId: siteId,
      purchaseOrderId: purchaseOrderId,
    ),
  );

  @override
  Future<MaterialRequestDetailResponse> requestDetail(
    String siteId,
    String requestId,
  ) async {
    final response = await _http.get<Map<String, dynamic>>(
      '/sites/$siteId/requests/$requestId',
    );
    return MaterialRequestDetailResponse.fromJson(response.data!);
  }

  @override
  Future<MaterialRequestDetailResponse> updateOrder(
    String siteId,
    String requestId, {
    required String version,
    String? supplierId,
    DateTime? expectedDeliveryDate,
    double? unitPrice,
    String? purchaseOrderNumber,
    String? note,
  }) async {
    final response = await _http.put<Map<String, dynamic>>(
      '/sites/$siteId/requests/$requestId/order',
      data: {
        'version': version,
        if (supplierId != null) 'supplierId': supplierId,
        if (expectedDeliveryDate != null)
          'expectedDeliveryDate': _dateOnly(expectedDeliveryDate),
        if (unitPrice != null) 'unitPrice': unitPrice,
        if (_blankToNull(purchaseOrderNumber) != null)
          'purchaseOrderNumber': _blankToNull(purchaseOrderNumber),
        if (_blankToNull(note) != null) 'note': _blankToNull(note),
      },
    );
    return MaterialRequestDetailResponse.fromJson(response.data!);
  }

  @override
  Future<MaterialRequestDetailResponse> cancelOrder(
    String siteId,
    String requestId, {
    String? reasonCode,
    String? reasonNote,
  }) async {
    final response = await _http.post<Map<String, dynamic>>(
      '/sites/$siteId/requests/$requestId/order/cancel',
      data: {'reasonCode': reasonCode, 'reasonNote': _blankToNull(reasonNote)},
    );
    return MaterialRequestDetailResponse.fromJson(response.data!);
  }
}

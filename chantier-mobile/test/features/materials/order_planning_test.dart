import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/features/materials/domain/order_planning.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/api_json.dart';

MaterialRequestResponse _request(
  String id, {
  String siteId = 'site-1',
  String? productId = 'prod-1',
}) => MaterialRequestResponse.fromJson({
  ...requestJson(id: id, siteId: siteId, productId: productId, number: id),
  'groupId': 'g-$id',
  'lineNumber': 1,
});

LastSupplierResponse _last(String productId, String supplierId) =>
    LastSupplierResponse(productId: productId, supplierId: supplierId);

void main() {
  group('parseOrderPrice', () {
    test('virgule ou point, deux décimales au plus, strictement positif', () {
      expect(parseOrderPrice('780'), 780);
      expect(parseOrderPrice('780,5'), 780.5);
      expect(parseOrderPrice(' 1 250.25 '), 1250.25);
      expect(parseOrderPrice('780,255'), isNull);
      expect(parseOrderPrice('0'), isNull);
      expect(parseOrderPrice(''), isNull);
      expect(parseOrderPrice('abc'), isNull);
      expect(parseOrderPrice('-5'), isNull);
    });
  });

  group('commonSupplierId', () {
    test('le même fournisseur pour tous les produits : proposé', () {
      expect(
        commonSupplierId(['a', 'b'], [_last('a', 's1'), _last('b', 's1')]),
        's1',
      );
    });

    test('fournisseurs différents ou produit jamais commandé : rien', () {
      expect(
        commonSupplierId(['a', 'b'], [_last('a', 's1'), _last('b', 's2')]),
        isNull,
      );
      expect(commonSupplierId(['a', 'b'], [_last('a', 's1')]), isNull);
      expect(commonSupplierId(const [], [_last('a', 's1')]), isNull);
    });
  });

  group('planOrders', () {
    test('un bon par chantier et par fournisseur', () {
      final requests = [
        _request('DEM-1'),
        _request('DEM-2', productId: 'prod-2'),
        _request('DEM-3', siteId: 'site-2'),
      ];
      final groups = planOrders(
        requests,
        (r) => r.product.productId == 'prod-2' ? 's2' : 's1',
      );
      expect(
        groups.map((g) => '${g.siteId}/${g.supplierId}/${g.requests.length}'),
        ['site-1/s1/1', 'site-1/s2/1', 'site-2/s1/1'],
      );
    });

    test('un seul fournisseur : un bon par chantier', () {
      final groups = planOrders([
        _request('DEM-1'),
        _request('DEM-2'),
      ], (_) => 's1');
      expect(groups, hasLength(1));
      expect(groups.single.requests, hasLength(2));
    });
  });

  group('refusedLines', () {
    test('lit le premier motif de chaque demande envoyée', () {
      const error = BusinessRuleApiException(
        status: 422,
        code: 'COMMANDE_REFUSEE',
        errors: {
          'r1': ['PRIX_PRODUIT_MANQUANT', 'AUTRE'],
          'r9': ['X'],
        },
      );
      expect(refusedLines(error, ['r1', 'r2']), {
        'r1': 'PRIX_PRODUIT_MANQUANT',
      });
    });

    test('refus commun (sans détail par demande) : rien', () {
      const error = BusinessRuleApiException(
        status: 422,
        code: 'FOURNISSEUR_INACTIF',
      );
      expect(refusedLines(error, ['r1']), isEmpty);
    });
  });

  group('whatsappNumber', () {
    test('numéro local, international et trop court', () {
      expect(whatsappNumber('0550 00 00 11'), '213550000011');
      expect(whatsappNumber('+213 550 00 00 11'), '213550000011');
      expect(whatsappNumber('00213550000011'), '213550000011');
      expect(whatsappNumber('12345'), isNull);
      expect(whatsappNumber(null), isNull);
    });
  });
}

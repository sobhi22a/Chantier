import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';

/// Regles de la commande de demandes validees (memes que le back-office web) : une commande par
/// chantier et par fournisseur, fournisseur propose seulement s'il est le meme pour tous les
/// produits, prix saisis en dinars a 2 decimales.

/// Une demande ne se commande qu'a 50 au plus par envoi (une page).
const int orderGroupLimit = 50;

const int purchaseOrderNumberMaxLength = 50;
const int orderNoteMaxLength = 200;

/// Motifs qui se reglent sans quitter l'ecran (prix a saisir, montant a revoir) : la ligne reste.
const Set<String> fixableOrderBlockers = {
  'PRIX_PRODUIT_MANQUANT',
  'PRODUIT_HORS_CATALOGUE',
  'PRIX_MODIFIE',
  'QUANTITE_INVALIDE',
};

/// Prix tel qu'il se saisit : virgule ou point, 2 decimales au plus, strictement positif.
/// `null` si le texte n'est pas un prix.
double? parseOrderPrice(String text) {
  final compact = text.replaceAll(RegExp(r'[\s\u00A0]'), '');
  if (!RegExp(r'^\d+([.,]\d{1,2})?$').hasMatch(compact)) return null;
  final value = double.parse(compact.replaceAll(',', '.'));
  return value > 0 ? value : null;
}

/// Prix pour un champ de saisie : virgule decimale.
String orderPriceText(double? value) =>
    value == null ? '' : value.toString().replaceAll('.', ',');

/// Fournisseur propose : le dernier utilise, seulement s'il est le meme pour tous les produits
/// choisis (jamais d'invention).
String? commonSupplierId(
  List<String> productIds,
  List<LastSupplierResponse> lastSuppliers,
) {
  if (productIds.isEmpty) return null;
  final found = [
    for (final productId in productIds)
      lastSuppliers
          .where((last) => last.productId == productId)
          .map((last) => last.supplierId)
          .firstOrNull,
  ];
  final first = found.first;
  return first != null && found.every((id) => id == first) ? first : null;
}

/// Motif de chaque demande refusee quand un bon est refuse en entier (`errors` : demande -> codes).
Map<String, String> refusedLines(
  ApiException error,
  Iterable<String> requestIds,
) {
  final errors = switch (error) {
    BusinessRuleApiException(:final errors) => errors,
    ValidationApiException(:final errors) => errors,
    _ => const <String, List<String>>{},
  };
  return {
    for (final id in requestIds)
      if (errors[id]?.firstOrNull != null) id: errors[id]!.first,
  };
}

/// Un bon : un chantier, un fournisseur, les demandes commandees ensemble.
class OrderGroup {
  const OrderGroup({
    required this.siteId,
    required this.supplierId,
    required this.requests,
  });

  final String siteId;
  final String supplierId;
  final List<MaterialRequestResponse> requests;

  /// Un `clientId` par bon (chantier et demandes) : un renvoi apres une coupure ne commande
  /// pas deux fois.
  String get key => '$siteId:${requests.map((r) => r.id).join(',')}';
}

/// Regroupe les demandes par chantier puis par fournisseur (`supplierOf`).
List<OrderGroup> planOrders(
  List<MaterialRequestResponse> requests,
  String Function(MaterialRequestResponse request) supplierOf,
) {
  final bySite = <String, List<MaterialRequestResponse>>{};
  for (final request in requests) {
    bySite.putIfAbsent(request.siteId, () => []).add(request);
  }
  return [
    for (final site in bySite.entries)
      for (final supplierId in {...site.value.map(supplierOf)})
        OrderGroup(
          siteId: site.key,
          supplierId: supplierId,
          requests: [
            for (final request in site.value)
              if (supplierOf(request) == supplierId) request,
          ],
        ),
  ];
}

/// Numero WhatsApp international sans « + » (Algerie : « 0550 00 00 11 » devient `213550000011`),
/// `null` si le texte n'a pas la forme d'un numero.
String? whatsappNumber(String? phone) {
  final text = (phone ?? '').trim();
  final digits = text.replaceAll(RegExp(r'\D'), '');
  if (digits.length < 8) return null;
  if (text.startsWith('+')) return digits;
  if (digits.startsWith('00')) return digits.substring(2);
  return digits.startsWith('0') ? '213${digits.substring(1)}' : digits;
}

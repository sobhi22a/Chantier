import 'package:chantier_mobile/features/materials/domain/material_enums.dart';
import 'package:chantier_mobile/features/materials/domain/material_row_extensions.dart';
import 'package:chantier_mobile/features/materials/domain/order_info.dart';
import 'package:chantier_mobile/features/materials/domain/quantity.dart';
import 'package:chantier_mobile/features/materials/domain/request_overlay.dart';
import 'package:decimal/decimal.dart';

/// Lignes d'un bon de commande qui attendent encore une livraison (ADR 0021) : commandees ou
/// livrees partiellement (statut affiche, saisies en attente comprises), non archivees, dans
/// l'ordre des numeros. Fonction pure, testee.
List<RequestView> linesToDeliver(
  Iterable<RequestView> all,
  String purchaseOrderId,
) {
  final lines = [
    for (final view in all)
      if (view.row.archivedAt == null &&
          view.row.order?.purchaseOrderId == purchaseOrderId &&
          const {
            RequestStatus.ordered,
            RequestStatus.partiallyDelivered,
          }.contains(view.row.statusValue) &&
          quantityToDeliver(view) != null)
        view,
  ];
  lines.sort((a, b) => (a.row.number ?? '').compareTo(b.row.number ?? ''));
  return lines;
}

/// Quantite a preremplir : le reste a livrer connu du serveur, sinon la quantite commandee tant que
/// rien n'a ete recu ; `null` quand il ne reste rien.
Quantity? quantityToDeliver(RequestView view) {
  final row = view.row;
  final remaining = row.remainingQuantity;
  if (remaining != null) {
    return remaining.value > Decimal.zero ? remaining : null;
  }
  return row.receivedValue == null ? row.quantity : null;
}

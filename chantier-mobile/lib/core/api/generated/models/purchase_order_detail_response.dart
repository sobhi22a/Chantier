// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'material_request_response.dart';
import 'purchase_order_commercial_response.dart';

part 'purchase_order_detail_response.freezed.dart';
part 'purchase_order_detail_response.g.dart';

/// Bon de commande complet (ADR 0021), pour l'imprimer et saisir « Tout livre » : fournisseur, chantier et les demandes dont la commande active est sur ce bon.
/// (une commande annulee n'y figure plus). Telephone du fournisseur : `SupplierPhone.View` ; prix et montants : `Prices.View`.
@Freezed()
abstract class PurchaseOrderDetailResponse with _$PurchaseOrderDetailResponse {
  const factory PurchaseOrderDetailResponse({
    required String id,
    required String number,
    required DateTime orderDate,
    required String supplierId,
    required String? supplierName,
    required String siteId,
    required String siteCode,
    required String siteName,
    required List<MaterialRequestResponse> lines,
    String? supplierPhone,
    String? siteNameAr,

    /// Total du bon ; absent sans `Prices.View` (construit uniquement par CommercialProjection).
    PurchaseOrderCommercialResponse? commercial,
  }) = _PurchaseOrderDetailResponse;

  factory PurchaseOrderDetailResponse.fromJson(Map<String, Object?> json) =>
      _$PurchaseOrderDetailResponseFromJson(json);
}

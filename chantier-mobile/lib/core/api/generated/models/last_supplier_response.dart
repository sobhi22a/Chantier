// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'last_supplier_response.freezed.dart';
part 'last_supplier_response.g.dart';

/// Dernier fournisseur chez qui un produit du catalogue a ete commande (fournisseur encore actif, chantiers visibles).
@Freezed()
abstract class LastSupplierResponse with _$LastSupplierResponse {
  const factory LastSupplierResponse({
    required String productId,
    required String supplierId,
  }) = _LastSupplierResponse;

  factory LastSupplierResponse.fromJson(Map<String, Object?> json) =>
      _$LastSupplierResponseFromJson(json);
}

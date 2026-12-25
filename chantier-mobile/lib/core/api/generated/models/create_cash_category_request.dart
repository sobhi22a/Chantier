// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'create_cash_category_request.freezed.dart';
part 'create_cash_category_request.g.dart';

/// Nouvelle catégorie de dépense.
@Freezed()
abstract class CreateCashCategoryRequest with _$CreateCashCategoryRequest {
  const factory CreateCashCategoryRequest({
    /// Nom en français.
    required String nameFr,

    /// Nom en arabe (facultatif).
    String? nameAr,

    /// La personne payée se choisit dans la liste des personnes du chantier.
    bool? requiresPerson,

    /// Une remarque est obligatoire.
    bool? requiresNote,

    /// Rang d'affichage ; absent : à la suite des autres (création) ou inchangé (modification).
    int? sortOrder,
  }) = _CreateCashCategoryRequest;

  factory CreateCashCategoryRequest.fromJson(Map<String, Object?> json) =>
      _$CreateCashCategoryRequestFromJson(json);
}

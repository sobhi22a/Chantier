// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'product2.dart';
import 'quantity.dart';
import 'status2.dart';

part 'lines.freezed.dart';
part 'lines.g.dart';

@Freezed()
abstract class Lines with _$Lines {
  const factory Lines({
    required String id,
    required int lineNumber,
    required String number,

    /// Produit d'une demande : du catalogue (`productId`, `name`) et/ou le nom libre saisi (`freeName`, conserve apres un rattachement).
    required Product2 product,
    required Quantity quantity,

    /// Statut d'une demande de materiaux : calcule et change par le serveur seulement (le client ne fixe jamais un statut).
    required Status2 status,
  }) = _Lines;

  factory Lines.fromJson(Map<String, Object?> json) => _$LinesFromJson(json);
}

// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'create_trade_request.freezed.dart';
part 'create_trade_request.g.dart';

@Freezed()
abstract class CreateTradeRequest with _$CreateTradeRequest {
  const factory CreateTradeRequest({
    /// Nom en français (obligatoire, unique sans tenir compte de la casse, des accents ni des espaces superflus).
    required String nameFr,

    /// Nom en arabe (facultatif).
    String? nameAr,
  }) = _CreateTradeRequest;

  factory CreateTradeRequest.fromJson(Map<String, Object?> json) =>
      _$CreateTradeRequestFromJson(json);
}

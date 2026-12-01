// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_trade_request.freezed.dart';
part 'update_trade_request.g.dart';

@Freezed()
abstract class UpdateTradeRequest with _$UpdateTradeRequest {
  const factory UpdateTradeRequest({
    /// Version lue avec le métier ; une version périmée donne 409 `CONFLIT_VERSION`.
    required String version,

    /// Nom en français (obligatoire, unique sans tenir compte de la casse, des accents ni des espaces superflus).
    required String nameFr,

    /// Nom en arabe (facultatif).
    String? nameAr,
  }) = _UpdateTradeRequest;

  factory UpdateTradeRequest.fromJson(Map<String, Object?> json) =>
      _$UpdateTradeRequestFromJson(json);
}

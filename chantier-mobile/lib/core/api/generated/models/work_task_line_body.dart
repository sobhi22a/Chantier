// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'work_task_line_body.freezed.dart';
part 'work_task_line_body.g.dart';

/// Une zone et la quantité à y réaliser.
@Freezed()
abstract class WorkTaskLineBody with _$WorkTaskLineBody {
  const factory WorkTaskLineBody({
    /// Zone du chantier.
    required String zoneId,

    /// Quantité, supérieure à 0, 3 décimales au plus.
    required double quantity,

    /// Identifiant généré par le client : le même envoi répété ne crée pas une seconde tâche.
    String? clientId,
  }) = _WorkTaskLineBody;

  factory WorkTaskLineBody.fromJson(Map<String, Object?> json) =>
      _$WorkTaskLineBodyFromJson(json);
}

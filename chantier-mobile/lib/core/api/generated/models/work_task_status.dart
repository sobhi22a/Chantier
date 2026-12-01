// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

/// Statuts d'une tache (referentiel metier) : A venir, En cours, Terminee, Receptionnee. `Cancelled` sert a corriger une.
/// saisie : rien n'est efface. « Bloquee » viendra avec les problemes (un motif lie a un probleme y est obligatoire).
@JsonEnum()
enum WorkTaskStatus {
  @JsonValue('Planned')
  planned('Planned'),
  @JsonValue('InProgress')
  inProgress('InProgress'),
  @JsonValue('Done')
  done('Done'),
  @JsonValue('Accepted')
  accepted('Accepted'),
  @JsonValue('Cancelled')
  cancelled('Cancelled'),

  /// Default value for all unparsed values, allows backward compatibility when adding new values on the backend.
  $unknown(null);

  const WorkTaskStatus(this.json);

  factory WorkTaskStatus.fromJson(String json) =>
      values.firstWhere((e) => e.json == json, orElse: () => $unknown);

  final String? json;
  String toJson() {
    final value = json;
    if (value == null) {
      throw StateError(
        'Cannot convert enum value with null JSON representation to String. '
        'This usually happens for \$unknown or @JsonValue(null) entries.',
      );
    }
    return value as String;
  }

  @override
  String toString() => json?.toString() ?? super.toString();

  /// Returns all defined enum values excluding the $unknown value.
  static List<WorkTaskStatus> get $valuesDefined =>
      values.where((value) => value != $unknown).toList();
}

// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

/// Origine d'une action : API REST (web) ou synchronisation du telephone.
@JsonEnum()
enum CashEventSource {
  @JsonValue('Api')
  api('Api'),

  /// The name has been replaced because it contains a keyword. Original name: `Sync`.
  @JsonValue('Sync')
  valueSync('Sync'),

  /// Default value for all unparsed values, allows backward compatibility when adding new values on the backend.
  $unknown(null);

  const CashEventSource(this.json);

  factory CashEventSource.fromJson(String json) =>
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
  static List<CashEventSource> get $valuesDefined =>
      values.where((value) => value != $unknown).toList();
}

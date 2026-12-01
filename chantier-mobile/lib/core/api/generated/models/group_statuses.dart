// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'status2.dart';

part 'group_statuses.freezed.dart';
part 'group_statuses.g.dart';

@Freezed()
abstract class GroupStatuses with _$GroupStatuses {
  const factory GroupStatuses({
    /// Statut d'une demande de materiaux : calcule et change par le serveur seulement (le client ne fixe jamais un statut).
    required Status2 status,
    required int count,
  }) = _GroupStatuses;

  factory GroupStatuses.fromJson(Map<String, Object?> json) =>
      _$GroupStatusesFromJson(json);
}

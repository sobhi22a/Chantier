// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'set_sub_status_body.freezed.dart';
part 'set_sub_status_body.g.dart';

/// Sous-statut à poser sur une ligne ; `null` le retire.
@Freezed()
abstract class SetSubStatusBody with _$SetSubStatusBody {
  const factory SetSubStatusBody({String? subStatusId}) = _SetSubStatusBody;

  factory SetSubStatusBody.fromJson(Map<String, Object?> json) =>
      _$SetSubStatusBodyFromJson(json);
}

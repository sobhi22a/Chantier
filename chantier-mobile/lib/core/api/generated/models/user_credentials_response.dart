// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'user_response.dart';

part 'user_credentials_response.freezed.dart';
part 'user_credentials_response.g.dart';

/// Compte avec son mot de passe provisoire : montré <b>une seule fois</b>, jamais relu ni journalisé.
@Freezed()
abstract class UserCredentialsResponse with _$UserCredentialsResponse {
  const factory UserCredentialsResponse({
    required UserResponse user,
    required String temporaryPassword,
  }) = _UserCredentialsResponse;

  factory UserCredentialsResponse.fromJson(Map<String, Object?> json) =>
      _$UserCredentialsResponseFromJson(json);
}

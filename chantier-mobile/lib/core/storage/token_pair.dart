import 'package:equatable/equatable.dart';

/// Jetons de la session : acces (15 min) et rafraichissement (14 jours, rotatif).
///
/// [toString] est masque : un jeton ne doit jamais atteindre un journal (CT-14).
class TokenPair extends Equatable {
  const TokenPair({required this.accessToken, required this.refreshToken});

  final String accessToken;
  final String refreshToken;

  @override
  List<Object?> get props => [accessToken, refreshToken];

  @override
  String toString() => 'TokenPair(***)';
}

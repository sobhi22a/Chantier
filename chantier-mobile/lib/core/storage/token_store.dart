import 'package:chantier_mobile/core/storage/token_pair.dart';

/// Stockage des jetons de session. L'implementation de production est
/// `SecureTokenStore` (Keystore Android) ; les tests utilisent une version en memoire.
///
/// Un echec de rafraichissement ne vide **que** ce stockage : jamais la base locale
/// ni la file d'envoi (CT-12).
abstract interface class TokenStore {
  Future<TokenPair?> read();

  Future<void> save(TokenPair tokens);

  Future<void> clear();
}

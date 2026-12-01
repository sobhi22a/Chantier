import 'package:chantier_mobile/core/storage/token_pair.dart';
import 'package:chantier_mobile/core/storage/token_store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:logging/logging.dart';

/// Jetons dans `flutter_secure_storage` (Keystore Android), jamais dans `SharedPreferences`
/// comme chez Kardinal (M-2).
class SecureTokenStore implements TokenStore {
  SecureTokenStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';

  final FlutterSecureStorage _storage;
  static final Logger _log = Logger('SecureTokenStore');

  @override
  Future<TokenPair?> read() async {
    try {
      final access = await _storage.read(key: accessTokenKey);
      final refresh = await _storage.read(key: refreshTokenKey);
      if (access == null || refresh == null) return null;
      return TokenPair(accessToken: access, refreshToken: refresh);
    } on PlatformException {
      // Cles du Keystore perdues (restauration de sauvegarde, changement de verrouillage) :
      // les jetons sont inutilisables. On les efface ; l'utilisateur se reconnecte.
      // Seule la session est perdue, jamais la base locale ni la file d'envoi.
      _log.warning(
        'Jetons illisibles dans le stockage securise : session effacee.',
      );
      await _safeClear();
      return null;
    }
  }

  @override
  Future<void> save(TokenPair tokens) async {
    await _storage.write(key: accessTokenKey, value: tokens.accessToken);
    await _storage.write(key: refreshTokenKey, value: tokens.refreshToken);
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: accessTokenKey);
    await _storage.delete(key: refreshTokenKey);
  }

  Future<void> _safeClear() async {
    try {
      await clear();
    } on PlatformException {
      // Rien de plus a faire : la lecture suivante echouera de la meme facon.
    }
  }
}

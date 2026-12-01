import 'package:chantier_mobile/core/storage/secure_token_store.dart';
import 'package:chantier_mobile/core/storage/token_pair.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  late _MockSecureStorage storage;
  late SecureTokenStore store;

  setUp(() {
    storage = _MockSecureStorage();
    store = SecureTokenStore(storage);
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((_) async {});
    when(() => storage.delete(key: any(named: 'key'))).thenAnswer((_) async {});
  });

  test('enregistre les deux jetons dans le stockage securise', () async {
    await store.save(const TokenPair(accessToken: 'A', refreshToken: 'R'));

    verify(
      () => storage.write(key: SecureTokenStore.accessTokenKey, value: 'A'),
    ).called(1);
    verify(
      () => storage.write(key: SecureTokenStore.refreshTokenKey, value: 'R'),
    ).called(1);
  });

  test('relit la paire', () async {
    when(
      () => storage.read(key: SecureTokenStore.accessTokenKey),
    ).thenAnswer((_) async => 'A');
    when(
      () => storage.read(key: SecureTokenStore.refreshTokenKey),
    ).thenAnswer((_) async => 'R');

    expect(
      await store.read(),
      const TokenPair(accessToken: 'A', refreshToken: 'R'),
    );
  });

  test('un jeton manquant : pas de session', () async {
    when(
      () => storage.read(key: SecureTokenStore.accessTokenKey),
    ).thenAnswer((_) async => 'A');
    when(
      () => storage.read(key: SecureTokenStore.refreshTokenKey),
    ).thenAnswer((_) async => null);

    expect(await store.read(), isNull);
  });

  test('efface les deux jetons', () async {
    await store.clear();

    verify(
      () => storage.delete(key: SecureTokenStore.accessTokenKey),
    ).called(1);
    verify(
      () => storage.delete(key: SecureTokenStore.refreshTokenKey),
    ).called(1);
  });

  test('Keystore illisible : jetons effaces, pas d exception', () async {
    when(
      () => storage.read(key: any(named: 'key')),
    ).thenThrow(PlatformException(code: 'BadPaddingException'));

    expect(await store.read(), isNull);
    verify(
      () => storage.delete(key: SecureTokenStore.accessTokenKey),
    ).called(1);
    verify(
      () => storage.delete(key: SecureTokenStore.refreshTokenKey),
    ).called(1);
  });

  test('un TokenPair ne se laisse pas afficher en clair', () {
    const pair = TokenPair(accessToken: 'SECRET-A', refreshToken: 'SECRET-R');

    expect(pair.toString(), isNot(contains('SECRET')));
  });
}

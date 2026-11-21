import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {

  static const FlutterSecureStorage _storage =
      FlutterSecureStorage();

  // SAUVEGARDER LES TOKENS

  static Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {

    await _storage.write(
      key: 'access_token',
      value: accessToken,
    );

    await _storage.write(
      key: 'refresh_token',
      value: refreshToken,
    );
  }

  // RÉCUPÉRER ACCESS TOKEN

  static Future<String?> getAccessToken() async {

    return await _storage.read(
      key: 'access_token',
    );
  }

  // RÉCUPÉRER REFRESH TOKEN

  static Future<String?> getRefreshToken() async {

    return await _storage.read(
      key: 'refresh_token',
    );
  }

  // VÉRIFIER LA SESSION

  static Future<bool> hasToken() async {

    final accessToken = await getAccessToken();

    final refreshToken = await getRefreshToken();

    return accessToken != null &&
        accessToken.isNotEmpty &&
        refreshToken != null &&
        refreshToken.isNotEmpty;
  }

  // SUPPRIMER LES TOKENS

  static Future<void> clearTokens() async {

    await _storage.deleteAll();
  }
}

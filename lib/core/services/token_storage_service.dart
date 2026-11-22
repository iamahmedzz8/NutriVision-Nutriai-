import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorageService {
  final FlutterSecureStorage _secureStorage;

  static const String _kAccessToken = 'nutrivision_access_token';
  static const String _kRefreshToken = 'nutrivision_refresh_token';
  static const String _kExpiresAt = 'nutrivision_expires_at';

  TokenStorageService({FlutterSecureStorage? secureStorage})
    : _secureStorage =
          secureStorage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(resetOnError: true),
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock,
            ),
          );

  Future<String?> getAccessToken() {
    return _secureStorage.read(key: _kAccessToken);
  }

  Future<String?> getRefreshToken() {
    return _secureStorage.read(key: _kRefreshToken);
  }

  Future<DateTime?> getExpiresAt() async {
    final value = await _secureStorage.read(key: _kExpiresAt);

    return value != null ? DateTime.tryParse(value) : null;
  }

  Future<bool> hasAccessToken() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    DateTime? expiresAt,
  }) async {
    await _secureStorage.write(key: _kAccessToken, value: accessToken);

    await _secureStorage.write(key: _kRefreshToken, value: refreshToken);

    if (expiresAt != null) {
      await _secureStorage.write(
        key: _kExpiresAt,
        value: expiresAt.toUtc().toIso8601String(),
      );
    } else {
      await _secureStorage.delete(key: _kExpiresAt);
    }
  }

  Future<void> updateAccessToken(String newAccessToken) {
    return _secureStorage.write(key: _kAccessToken, value: newAccessToken);
  }

  Future<void> clearTokens() async {
    await _secureStorage.delete(key: _kAccessToken);
    await _secureStorage.delete(key: _kRefreshToken);
    await _secureStorage.delete(key: _kExpiresAt);
  }
}

// ─── Token Store ──────────────────────────────────────────────────
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Where the member's tokens live.
///
/// - The **access token** (15 minutes) stays in memory only.
/// - The **refresh token** goes to the Keychain (iOS) or Keystore-backed
///   storage (Android), never to shared preferences or plain files. The API
///   rotates it on every refresh (docs/17-api-server.md, section 5).
class TokenStore {
  TokenStore([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _refreshKey = 'a360.refresh_token';

  String? accessToken;

  Future<String?> readRefreshToken() => _storage.read(key: _refreshKey);

  Future<void> save({required String access, required String refresh}) async {
    accessToken = access;
    await _storage.write(key: _refreshKey, value: refresh);
  }

  Future<void> clear() async {
    accessToken = null;
    await _storage.delete(key: _refreshKey);
  }
}

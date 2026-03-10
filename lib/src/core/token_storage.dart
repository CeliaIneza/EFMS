import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenPair {
  final String accessToken;
  final String? refreshToken;

  const TokenPair({required this.accessToken, this.refreshToken});
}

class TokenStorage {
  static const _kAccess = 'efms_access_token';
  static const _kRefresh = 'efms_refresh_token';

  final FlutterSecureStorage _storage;

  TokenStorage(this._storage);

  Future<TokenPair?> read() async {
    final access = await _storage.read(key: _kAccess);
    if (access == null || access.isEmpty) return null;
    final refresh = await _storage.read(key: _kRefresh);
    return TokenPair(accessToken: access, refreshToken: refresh);
  }

  Future<void> write(TokenPair pair) async {
    await _storage.write(key: _kAccess, value: pair.accessToken);
    if (pair.refreshToken != null) {
      await _storage.write(key: _kRefresh, value: pair.refreshToken);
    }
  }

  Future<void> clear() async {
    await _storage.delete(key: _kAccess);
    await _storage.delete(key: _kRefresh);
  }

  /// Helper to get just the access token
  Future<String?> readAccessToken() async {
    final pair = await read();
    return pair?.accessToken;
  }
}
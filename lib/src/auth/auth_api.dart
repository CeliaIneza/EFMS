import 'package:dio/dio.dart';

import '../core/token_storage.dart';
import 'models/user_profile.dart';

class AuthApi {
  final Dio _dio;

  AuthApi(this._dio);

  /// Backend endpoints (prefix: /api/v1/auth/)
  /// - POST /api/v1/auth/login/  {email, password} -> {access, refresh, user}
  /// - GET  /api/v1/auth/me/
  /// - POST /api/v1/auth/password/change/
  /// - POST /api/v1/auth/password/request-reset/
  Future<(TokenPair, UserProfile)> login({
    required String email,
    required String password,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/v1/auth/login/',
      data: {'email': email, 'password': password},
    );
    final data = res.data ?? const <String, dynamic>{};
    final access = (data['access'] ?? '').toString();
    final refresh = (data['refresh'] ?? '').toString();
    final userJson = (data['user'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};

    if (access.isEmpty) {
      throw StateError('Login did not return an access token.');
    }

    return (
      TokenPair(accessToken: access, refreshToken: refresh.isEmpty ? null : refresh),
      UserProfile.fromJson(userJson),
    );
  }

  Future<UserProfile> me() async {
    final res = await _dio.get<Map<String, dynamic>>('/v1/auth/me/');
    return UserProfile.fromJson(res.data ?? const <String, dynamic>{});
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _dio.post<void>(
      '/v1/auth/password/change/',
      data: {
        'current_password': currentPassword,
        'new_password': newPassword,
      },
    );
  }

  Future<void> requestPasswordReset({required String email}) async {
    await _dio.post<void>(
      '/v1/auth/password/request-reset/',
      data: {'email': email},
    );
  }
}


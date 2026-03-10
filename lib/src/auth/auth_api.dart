import 'package:dio/dio.dart';

import '../core/token_storage.dart';
import 'models/user_profile.dart';

class AuthApi {
  final Dio _dio;

  AuthApi(this._dio);

  /// Expected backend endpoints (Django REST + JWT):
  /// - POST /api/auth/login/  {username, password} -> {access, refresh, user}
  /// - POST /api/auth/logout/ (optional)
  /// - GET  /api/auth/me/ -> {id, username, department, role}
  Future<(TokenPair, UserProfile)> login({
    required String username,
    required String password,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/v1/auth/login/',
      data: {'username': username, 'password': password},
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
    final res = await _dio.get<Map<String, dynamic>>('/api/auth/me/');
    return UserProfile.fromJson(res.data ?? const <String, dynamic>{});
  }
}


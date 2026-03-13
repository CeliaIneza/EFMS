import 'package:dio/dio.dart';

import '../core/token_storage.dart';
import 'models/user_profile.dart';

class AuthApi {
  final Dio _dio;
  AuthApi(this._dio);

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

  Future<UserProfile> updateProfile({
    String? firstName,
    String? lastName,
    String? email,
  }) async {
    final data = <String, dynamic>{};
    if (firstName != null) data['first_name'] = firstName;
    if (lastName != null) data['last_name'] = lastName;
    if (email != null) data['email'] = email;
    final res = await _dio.patch<Map<String, dynamic>>('/v1/auth/me/', data: data);
    return UserProfile.fromJson(res.data ?? const <String, dynamic>{});
  }

  /// Backend expects: old_password, new_password, new_password_confirm
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    await _dio.post<void>(
      '/v1/auth/password/change/',
      data: {
        'old_password': oldPassword,
        'new_password': newPassword,
        'new_password_confirm': newPassword,
      },
    );
  }

  Future<void> requestPasswordReset({required String email}) async {
    await _dio.post<void>(
      '/v1/auth/password/request-reset/',
      data: {'email': email},
    );
  }

  Future<String> activateAccount({
    required String uid,
    required String token,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/v1/auth/activate/',
      data: {'uid': uid, 'token': token},
    );
    return (res.data?['password'] ?? '').toString();
  }

  Future<void> logout(String refreshToken) async {
    try {
      await _dio.post<void>(
        '/v1/auth/logout/',
        data: {'refresh': refreshToken},
      );
    } catch (_) {
      // Ignore logout errors — token already invalid or expired
    }
  }
}

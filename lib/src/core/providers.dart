import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../auth/auth_api.dart';
import '../auth/auth_controller.dart';
import 'config.dart';
import 'token_storage.dart';

/// Secure storage provider
final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

/// TokenStorage provider
final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage(ref.watch(secureStorageProvider));
});

/// Dio provider with Bearer token + 401 token-refresh interceptor
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 60),
      sendTimeout: const Duration(seconds: 120), // large files
      headers: {'Accept': 'application/json'},
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final ts = ref.read(tokenStorageProvider);
        final token = await ts.readAccessToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (DioException e, handler) async {
        if (e.response?.statusCode == 401) {
          // Try once to refresh the token
          final ts = ref.read(tokenStorageProvider);
          final pair = await ts.read();
          final refreshToken = pair?.refreshToken;

          if (refreshToken != null && refreshToken.isNotEmpty) {
            try {
              // Use a clean Dio instance to avoid interceptor loops
              final refreshDio = Dio(BaseOptions(baseUrl: AppConfig.baseUrl));
              final res = await refreshDio.post<Map<String, dynamic>>(
                '/v1/auth/token/refresh/',
                data: {'refresh': refreshToken},
              );
              final newAccess = res.data?['access'] as String?;
              if (newAccess != null && newAccess.isNotEmpty) {
                await ts.write(TokenPair(
                  accessToken: newAccess,
                  refreshToken: refreshToken,
                ));
                // Retry with new token
                final opts = e.requestOptions;
                opts.headers['Authorization'] = 'Bearer $newAccess';
                final retry = await dio.fetch<dynamic>(opts);
                return handler.resolve(retry);
              }
            } catch (_) {
              // Refresh failed — force logout
            }
          }
          // Logout user
          ref.read(authControllerProvider.notifier).forceLogout();
        }
        handler.next(e);
      },
    ),
  );

  return dio;
});

/// AuthApi provider
final authApiProvider = Provider<AuthApi>((ref) {
  return AuthApi(ref.read(dioProvider));
});
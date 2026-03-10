import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers.dart';
import '../core/token_storage.dart';
import 'auth_api.dart';
import 'models/user_profile.dart';

class AuthState {
  final bool isLoading;
  final String? accessToken;
  final UserProfile? user;
  final String? errorMessage;

  const AuthState({
    required this.isLoading,
    required this.accessToken,
    required this.user,
    required this.errorMessage,
  });

  bool get isAuthed => accessToken != null && accessToken!.isNotEmpty;

  AuthState copyWith({
    bool? isLoading,
    String? accessToken,
    UserProfile? user,
    String? errorMessage,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      accessToken: accessToken ?? this.accessToken,
      user: user ?? this.user,
      errorMessage: errorMessage,
    );
  }

  static const unauthenticated =
      AuthState(isLoading: false, accessToken: null, user: null, errorMessage: null);
}

/// Auth API provider
final authApiProvider = Provider<AuthApi>((ref) {
  return AuthApi(ref.watch(dioProvider));
});

/// Auth controller provider
final StateNotifierProvider<AuthController, AuthState> authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(
    tokenStorage: ref.watch(tokenStorageProvider),
    authApi: ref.watch(authApiProvider),
  )..bootstrap();
});

class AuthController extends StateNotifier<AuthState> {
  final TokenStorage _tokenStorage;
  final AuthApi _authApi;

  AuthController({required TokenStorage tokenStorage, required AuthApi authApi})
      : _tokenStorage = tokenStorage,
        _authApi = authApi,
        super(AuthState.unauthenticated);

  Future<void> bootstrap() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final pair = await _tokenStorage.read();
      if (pair == null) {
        state = AuthState.unauthenticated;
        return;
      }
      state = state.copyWith(isLoading: false, accessToken: pair.accessToken, user: null);
      final me = await _authApi.me();
      state = state.copyWith(user: me);
    } catch (_) {
      await _tokenStorage.clear();
      state = AuthState.unauthenticated;
    }
  }

  Future<void> login(String username, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final (pair, user) = await _authApi.login(username: username, password: password);
      await _tokenStorage.write(pair);
      state = AuthState(isLoading: false, accessToken: pair.accessToken, user: user, errorMessage: null);
    } catch (e) {
      state = AuthState(isLoading: false, accessToken: null, user: null, errorMessage: e.toString());
      rethrow;
    }
  }

  Future<void> logout() async {
    await _tokenStorage.clear();
    state = AuthState.unauthenticated;
  }
}
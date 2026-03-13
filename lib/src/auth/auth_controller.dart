import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers.dart';
import '../core/token_storage.dart';
import 'auth_api.dart';
import 'models/user_profile.dart';

class AuthState {
  final bool isLoading;
  final String? accessToken;
  final String? refreshToken;
  final UserProfile? user;
  final String? errorMessage;

  const AuthState({
    required this.isLoading,
    this.accessToken,
    this.refreshToken,
    this.user,
    this.errorMessage,
  });

  bool get isAuthed => accessToken != null && accessToken!.isNotEmpty;

  AuthState copyWith({
    bool? isLoading,
    String? accessToken,
    String? refreshToken,
    UserProfile? user,
    String? errorMessage,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      user: user ?? this.user,
      errorMessage: errorMessage,
    );
  }

  static const unauthenticated = AuthState(isLoading: false);
}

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

  AuthController({
    required TokenStorage tokenStorage,
    required AuthApi authApi,
  })  : _tokenStorage = tokenStorage,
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
      state = state.copyWith(
        isLoading: false,
        accessToken: pair.accessToken,
        refreshToken: pair.refreshToken,
      );
      final me = await _authApi.me();
      state = state.copyWith(user: me, isLoading: false);
    } catch (_) {
      await _tokenStorage.clear();
      state = AuthState.unauthenticated;
    }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final (pair, user) = await _authApi.login(email: email, password: password);
      await _tokenStorage.write(pair);
      state = AuthState(
        isLoading: false,
        accessToken: pair.accessToken,
        refreshToken: pair.refreshToken,
        user: user,
      );
    } catch (e) {
      String msg = 'Login failed. Please check your credentials.';
      if (e.toString().contains('Account is temporarily locked')) {
        msg = 'Account is temporarily locked. Try again later.';
      } else if (e.toString().contains('401')) {
        msg = 'Invalid email or password.';
      }
      state = AuthState(isLoading: false, errorMessage: msg);
      rethrow;
    }
  }

  Future<void> logout() async {
    final refreshToken = state.refreshToken;
    if (refreshToken != null) {
      await _authApi.logout(refreshToken);
    }
    await _tokenStorage.clear();
    state = AuthState.unauthenticated;
  }

  /// Called by the Dio interceptor when refresh fails
  void forceLogout() {
    _tokenStorage.clear();
    state = AuthState.unauthenticated;
  }

  Future<void> refreshProfile() async {
    try {
      final me = await _authApi.me();
      state = state.copyWith(user: me);
    } catch (_) {}
  }

  void updateUserProfile(UserProfile updated) {
    state = state.copyWith(user: updated);
  }
}
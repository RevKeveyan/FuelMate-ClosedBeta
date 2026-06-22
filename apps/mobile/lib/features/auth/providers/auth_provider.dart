import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../core/config/auth_config.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/notifications/fcm_service.dart';
import '../../../core/storage/token_storage.dart';

class AuthState {
  const AuthState({this.isAuthenticated = false, this.isGuest = true, this.isLoading = false});

  final bool isAuthenticated;
  final bool isGuest;
  final bool isLoading;

  AuthState copyWith({bool? isAuthenticated, bool? isGuest, bool? isLoading}) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isGuest: isGuest ?? this.isGuest,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._ref) : super(const AuthState()) {
    _init();
  }

  final Ref _ref;

  Future<void> _init() async {
    final token = await _ref.read(tokenStorageProvider).getAccessToken();
    if (token != null) {
      state = state.copyWith(isAuthenticated: true, isGuest: false);
      await _ref.read(fcmServiceProvider).registerIfAuthenticated();
    }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true);
    try {
      final dio = _ref.read(dioProvider);
      final response = await dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });
      await _ref.read(tokenStorageProvider).saveTokens(
        response.data['accessToken'] as String,
        response.data['refreshToken'] as String,
      );
      state = state.copyWith(isAuthenticated: true, isGuest: false, isLoading: false);
      await _ref.read(fcmServiceProvider).registerIfAuthenticated();
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  Future<void> loginWithGoogle() async {
    if (!AuthConfig.googleSignInEnabled) {
      throw StateError('Google Sign-In is not configured');
    }
    state = state.copyWith(isLoading: true);
    try {
      final googleSignIn = GoogleSignIn(serverClientId: AuthConfig.googleClientId);
      final account = await googleSignIn.signIn();
      if (account == null) {
        state = state.copyWith(isLoading: false);
        return;
      }
      final googleAuth = await account.authentication;
      final idToken = googleAuth.idToken;
      if (idToken == null) {
        throw StateError('Google ID token is missing');
      }
      final dio = _ref.read(dioProvider);
      final response = await dio.post('/auth/google', data: {'idToken': idToken});
      await _ref.read(tokenStorageProvider).saveTokens(
        response.data['accessToken'] as String,
        response.data['refreshToken'] as String,
      );
      state = state.copyWith(isAuthenticated: true, isGuest: false, isLoading: false);
      await _ref.read(fcmServiceProvider).registerIfAuthenticated();
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  Future<void> register(String email, String password) async {
    state = state.copyWith(isLoading: true);
    try {
      final dio = _ref.read(dioProvider);
      final response = await dio.post('/auth/register', data: {
        'email': email,
        'password': password,
      });
      await _ref.read(tokenStorageProvider).saveTokens(
        response.data['accessToken'] as String,
        response.data['refreshToken'] as String,
      );
      state = state.copyWith(isAuthenticated: true, isGuest: false, isLoading: false);
      await _ref.read(fcmServiceProvider).registerIfAuthenticated();
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  Future<void> continueAsGuest() async {
    state = state.copyWith(isGuest: true, isAuthenticated: false);
  }

  Future<void> logout() async {
    final refresh = await _ref.read(tokenStorageProvider).getRefreshToken();
    if (refresh != null) {
      try {
        await _ref.read(dioProvider).post('/auth/logout', data: {'refreshToken': refresh});
      } catch (_) {}
    }
    await _ref.read(tokenStorageProvider).clear();
    state = const AuthState(isGuest: false);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(ref),
);

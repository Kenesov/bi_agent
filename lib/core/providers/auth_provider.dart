import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/api_service.dart';
import '../api/dio_client.dart';
import '../models/models.dart';
import '../utils/storage_service.dart';

/// Auth State
@immutable
class AuthState {
  final bool isLoading;
  final bool isAuthenticated;
  final String? username;
  final String? error;

  const AuthState({
    this.isLoading = false,
    this.isAuthenticated = false,
    this.username,
    this.error,
  });

  AuthState copyWith({
    bool? isLoading,
    bool? isAuthenticated,
    String? username,
    String? error,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      username: username ?? this.username,
      error: error,
    );
  }
}

/// Auth Provider
class AuthNotifier extends StateNotifier<AuthState> {
  final ApiService _apiService;
  final StorageService _storageService;

  AuthNotifier(this._apiService, this._storageService)
      : super(const AuthState());

  /// Check if user is already logged in
  Future<void> checkAuthStatus() async {
    state = state.copyWith(isLoading: true);
    try {
      final isLoggedIn = await _storageService.isLoggedIn();
      final accessToken = await _storageService.getAccessToken();
      final username = await _storageService.getUsername();

      if (isLoggedIn && accessToken != null) {
        state = AuthState(
          isAuthenticated: true,
          username: username,
        );
      } else {
        state = const AuthState(isAuthenticated: false);
      }
    } catch (e) {
      state = const AuthState(isAuthenticated: false);
    }
  }

  /// Login with username and password
  Future<bool> login({
    required String username,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final tokens = await _apiService.login(
        username: username,
        password: password,
      );

      // Save tokens
      await _storageService.saveTokens(
        accessToken: tokens.access,
        refreshToken: tokens.refresh,
      );
      await _storageService.saveUsername(username);
      await _storageService.setLoggedIn(true);

      state = AuthState(
        isAuthenticated: true,
        username: username,
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Login failed. Please try again.',
      );
      return false;
    }
  }

  /// Logout
  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    try {
      await _storageService.clearTokens();
      await _storageService.setLoggedIn(false);
      state = const AuthState(isAuthenticated: false);
    } catch (e) {
      state = const AuthState(isAuthenticated: false);
    }
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Auth Provider instance
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  final storageService = ref.watch(storageServiceProvider);
  return AuthNotifier(apiService, storageService);
});

/// Is authenticated provider
final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).isAuthenticated;
});

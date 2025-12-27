import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exceptions.dart';
import '../../core/storage/secure_storage_service.dart';
import '../models/user_model.dart';

enum AuthStatus {
  initial,
  authenticated,
  unauthenticated,
  loading,
}

class AuthState {
  final AuthStatus status;
  final UserModel? user;
  final String? error;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.error,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    String? error,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      error: error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState());

  Future<void> checkAuthStatus() async {
    state = state.copyWith(status: AuthStatus.loading);

    try {
      final hasTokens = await SecureStorageService.instance.hasTokens();

      if (!hasTokens) {
        state = state.copyWith(status: AuthStatus.unauthenticated);
        return;
      }

      // Validate token by fetching user data
      final response = await ApiClient.instance.get(ApiEndpoints.me);

      if (response.statusCode == 200) {
        final user = UserModel.fromJson(response.data['data'] ?? response.data);
        state = state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
        );
      } else {
        // Only clear tokens, NOT credentials (keep for biometric login)
        await SecureStorageService.instance.deleteAccessToken();
        await SecureStorageService.instance.deleteRefreshToken();
        state = state.copyWith(status: AuthStatus.unauthenticated);
      }
    } catch (e) {
      // Only clear tokens, NOT credentials (keep for biometric login)
      await SecureStorageService.instance.deleteAccessToken();
      await SecureStorageService.instance.deleteRefreshToken();
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  Future<bool> login({
    required String username,
    required String password,
    bool rememberMe = false,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, error: null);

    try {
      final response = await ApiClient.instance.post(
        ApiEndpoints.login,
        data: {
          'username': username,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        // Handle nested data structure from API
        final data = responseData['data'] ?? responseData;
        final accessToken = data['access_token'];
        final refreshToken = data['refresh_token'];
        final userData = data['customer'] ?? data['user'] ?? data;

        // Save tokens
        await SecureStorageService.instance.saveAccessToken(accessToken);
        if (refreshToken != null) {
          await SecureStorageService.instance.saveRefreshToken(refreshToken);
        }

        // Save credentials for biometric login
        if (rememberMe) {
          await SecureStorageService.instance.saveCredentials(username, password);
        }

        final user = UserModel.fromJson(userData);
        state = state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
        );

        return true;
      }

      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        error: 'فشل تسجيل الدخول',
      );
      return false;
    } on DioException catch (e) {
      String errorMessage;
      if (e.response?.data != null) {
        final data = e.response!.data;
        if (data is Map) {
          errorMessage = data['message'] ??
                         data['error'] ??
                         data['detail'] ??
                         'فشل تسجيل الدخول: ${e.response?.statusCode}';
        } else {
          errorMessage = 'فشل تسجيل الدخول: ${e.response?.statusCode}';
        }
      } else if (e.type == DioExceptionType.connectionError) {
        errorMessage = 'لا يوجد اتصال بالإنترنت';
      } else if (e.type == DioExceptionType.connectionTimeout) {
        errorMessage = 'انتهت مهلة الاتصال';
      } else {
        errorMessage = 'فشل الاتصال بالخادم';
      }
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        error: errorMessage,
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        error: 'خطأ: ${e.toString()}',
      );
      return false;
    }
  }

  Future<bool> loginWithBiometrics() async {
    state = state.copyWith(status: AuthStatus.loading, error: null);

    try {
      final credentials = await SecureStorageService.instance.getCredentials();
      if (credentials == null) {
        state = state.copyWith(
          status: AuthStatus.unauthenticated,
          error: 'لا توجد بيانات محفوظة',
        );
        return false;
      }

      return await login(
        username: credentials['username']!,
        password: credentials['password']!,
        rememberMe: true,
      );
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        error: 'فشل تسجيل الدخول بالبصمة',
      );
      return false;
    }
  }

  Future<void> logout() async {
    await SecureStorageService.instance.deleteAccessToken();
    await SecureStorageService.instance.deleteRefreshToken();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<bool> updateProfile({
    String? fullName,
    String? email,
    String? phone,
    String? city,
    String? district,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (fullName != null) data['full_name_ar'] = fullName;
      if (email != null) data['email'] = email;
      if (phone != null) data['phone'] = phone;
      if (city != null) data['city'] = city;
      if (district != null) data['district'] = district;

      final response = await ApiClient.instance.put(
        ApiEndpoints.customerMe,
        data: data,
      );

      if (response.statusCode == 200) {
        final userData = response.data['data'] ?? response.data;
        final updatedUser = UserModel.fromJson(userData);
        state = state.copyWith(user: updatedUser);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  void updateUser(UserModel user) {
    state = state.copyWith(user: user);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

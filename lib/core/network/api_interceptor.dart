import 'package:dio/dio.dart';
import '../storage/secure_storage_service.dart';

class AuthInterceptor extends Interceptor {
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip auth header for login endpoint
    if (options.path.contains('/login')) {
      return handler.next(options);
    }

    final token = await SecureStorageService.instance.getAccessToken();
    print('Token for ${options.path}: ${token != null ? "exists (${token.length} chars)" : "null"}');
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    return handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    return handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      // Token expired, try to refresh
      final refreshed = await _refreshToken();
      if (refreshed) {
        // Retry the request with new token
        try {
          final token = await SecureStorageService.instance.getAccessToken();
          err.requestOptions.headers['Authorization'] = 'Bearer $token';

          final dio = Dio();
          final response = await dio.fetch(err.requestOptions);
          return handler.resolve(response);
        } catch (e) {
          return handler.next(err);
        }
      } else {
        // Refresh failed, clear tokens only (NOT credentials for biometric)
        await SecureStorageService.instance.deleteAccessToken();
        await SecureStorageService.instance.deleteRefreshToken();
      }
    }
    return handler.next(err);
  }

  Future<bool> _refreshToken() async {
    try {
      final refreshToken = await SecureStorageService.instance.getRefreshToken();
      if (refreshToken == null) return false;

      final dio = Dio();
      final response = await dio.post(
        '${const String.fromEnvironment('API_BASE_URL', defaultValue: 'https://bariqalyuser.pythonanywhere.com/api/v1')}/auth/refresh',
        data: {'refresh_token': refreshToken},
      );

      if (response.statusCode == 200) {
        final newAccessToken = response.data['access_token'];
        final newRefreshToken = response.data['refresh_token'];

        await SecureStorageService.instance.saveAccessToken(newAccessToken);
        if (newRefreshToken != null) {
          await SecureStorageService.instance.saveRefreshToken(newRefreshToken);
        }
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}

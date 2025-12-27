import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  ApiException({
    required this.message,
    this.statusCode,
    this.data,
  });

  factory ApiException.fromDioException(DioException exception) {
    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException(
          message: 'انتهت مهلة الاتصال، يرجى المحاولة مرة أخرى',
          statusCode: null,
        );

      case DioExceptionType.badResponse:
        return _handleBadResponse(exception.response);

      case DioExceptionType.cancel:
        return ApiException(
          message: 'تم إلغاء الطلب',
          statusCode: null,
        );

      case DioExceptionType.connectionError:
        return ApiException(
          message: 'لا يوجد اتصال بالإنترنت',
          statusCode: null,
        );

      case DioExceptionType.badCertificate:
        return ApiException(
          message: 'خطأ في شهادة الأمان',
          statusCode: null,
        );

      case DioExceptionType.unknown:
      default:
        return ApiException(
          message: 'حدث خطأ غير متوقع',
          statusCode: null,
        );
    }
  }

  static ApiException _handleBadResponse(Response? response) {
    final statusCode = response?.statusCode;
    final data = response?.data;

    String message = 'حدث خطأ غير متوقع';

    if (data is Map<String, dynamic>) {
      message = data['message'] ?? data['error'] ?? message;
    }

    switch (statusCode) {
      case 400:
        return ApiException(
          message: message,
          statusCode: 400,
          data: data,
        );
      case 401:
        return ApiException(
          message: 'انتهت صلاحية الجلسة، يرجى تسجيل الدخول مرة أخرى',
          statusCode: 401,
          data: data,
        );
      case 403:
        return ApiException(
          message: 'ليس لديك صلاحية للوصول',
          statusCode: 403,
          data: data,
        );
      case 404:
        return ApiException(
          message: 'المورد غير موجود',
          statusCode: 404,
          data: data,
        );
      case 422:
        return ApiException(
          message: message,
          statusCode: 422,
          data: data,
        );
      case 500:
      case 502:
      case 503:
        return ApiException(
          message: 'خطأ في الخادم، يرجى المحاولة لاحقاً',
          statusCode: statusCode,
          data: data,
        );
      default:
        return ApiException(
          message: message,
          statusCode: statusCode,
          data: data,
        );
    }
  }

  @override
  String toString() => message;
}

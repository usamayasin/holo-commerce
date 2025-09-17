import 'package:dio/dio.dart';

import 'failure.dart';

/// Maps [DioException] into domain [Failure].
class NetworkExceptions {
  static Failure fromDio(Object error) {
    if (error is DioException) {
      final type = error.type;
      switch (type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return const Failure('Connection timed out', code: 'timeout');
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;
          final message = _extractMessage(error.response) ?? 'Server error';
          return Failure(
            message,
            code: 'http_' + (statusCode?.toString() ?? 'unknown'),
          );
        case DioExceptionType.cancel:
          return const Failure('Request cancelled', code: 'cancelled');
        case DioExceptionType.badCertificate:
          return const Failure('Bad certificate', code: 'bad_certificate');
        case DioExceptionType.connectionError:
          return const Failure('Network connection error', code: 'network');
        case DioExceptionType.unknown:
          return Failure('Unexpected error: ${error.message}', code: 'unknown');
      }
    }
    return Failure('Unexpected error: $error', code: 'unknown');
  }

  static String? _extractMessage(Response<dynamic>? response) {
    final data = response?.data;
    if (data is Map<String, dynamic>) {
      final message = data['message'] ?? data['error'] ?? data['detail'];
      if (message is String) return message;
    }
    return null;
  }
}

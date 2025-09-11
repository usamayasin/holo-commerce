import 'package:dio/dio.dart';

/// Lightweight API client wrapper around [Dio].
///
/// - Sets FakeStoreAPI base URL and JSON headers
/// - Applies sensible timeouts
/// - Exposes small `get`/`post` helpers that return decoded JSON
class ApiClient {
  ApiClient({Dio? dio}) : _dio = dio ?? _createDefaultDio();

  final Dio _dio;

  /// Exposes the underlying Dio for advanced use/testing.
  Dio get dio => _dio;

  /// Perform a GET request and return the decoded JSON body.
  Future<T> get<T>(String path, {Map<String, dynamic>? queryParameters}) async {
    final response = await _dio.get<dynamic>(
      path,
      queryParameters: queryParameters,
    );
    return response.data as T;
  }

  /// Perform a POST request with a JSON body and return the decoded JSON body.
  Future<T> post<T>(String path, Map<String, dynamic> body) async {
    final response = await _dio.post<dynamic>(path, data: body);
    return response.data as T;
  }

  static Dio _createDefaultDio() {
    return Dio(
      BaseOptions(
        baseUrl: 'https://fakestoreapi.com',
        connectTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        responseType: ResponseType.json,
      ),
    );
  }
}

import 'package:dio/dio.dart';
import 'package:task_manager_with_complete/utils/constants/app_constants.dart';

class ApiService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(milliseconds: AppConstants.timeout),
      receiveTimeout: const Duration(milliseconds: AppConstants.timeout),
      contentType: Headers.jsonContentType,
    ),
  );

  ApiService() {
    _dio.interceptors.add(LoggingInterceptor());
  }

  // GET Request
  Future<Response> get({
    required String endpoint,
    String? token,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final headers = _getHeaders(token);
      final response = await _dio.get(
        endpoint,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // POST Request
  Future<Response> post({
    required String endpoint,
    required Map<String, dynamic> data,
    String? token,
  }) async {
    try {
      final headers = _getHeaders(token);
      final response = await _dio.post(
        endpoint,
        data: data,
        options: Options(headers: headers),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // PUT Request
  Future<Response> put({
    required String endpoint,
    required Map<String, dynamic> data,
    String? token,
  }) async {
    try {
      final headers = _getHeaders(token);
      final response = await _dio.put(
        endpoint,
        data: data,
        options: Options(headers: headers),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // DELETE Request
  Future<Response> delete({
    required String endpoint,
    String? token,
  }) async {
    try {
      final headers = _getHeaders(token);
      final response = await _dio.delete(
        endpoint,
        options: Options(headers: headers),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // Get Headers with Token
  Map<String, String> _getHeaders(String? token) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['token'] = token;
    }
    return headers;
  }
}

// Logging Interceptor
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    print('REQUEST[${options.method}] => PATH: ${options.path}');
    print('Headers: ${options.headers}');
    print('Data: ${options.data}');
    return super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    print('RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}');
    print('Data: ${response.data}');
    return super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    print('ERROR[${err.response?.statusCode}] => PATH: ${err.requestOptions.path}');
    print('Message: ${err.message}');
    print('Response: ${err.response?.data}');
    return super.onError(err, handler);
  }
}
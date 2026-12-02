import 'package:dio/dio.dart';
import '../../app/config/app_config.dart';
import '../constants/storage_keys.dart';
import 'api_exception.dart';
import 'secure_storage_service.dart';

class ApiClient {
  ApiClient()
    : _dio = Dio(
        BaseOptions(
          baseUrl: AppConfig.apiBaseUrl,
          connectTimeout: AppConfig.connectTimeout,
          receiveTimeout: AppConfig.receiveTimeout,
          headers: {'Accept': 'application/json'},
        ),
      ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await SecureStorageService.read(
            StorageKeys.accessToken,
          );
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          final response = error.response;
          String message = 'Something went wrong. Please try again.';
          if (response?.data is Map && response!.data['message'] is String) {
            message = response.data['message'] as String;
          } else if (error.type == DioExceptionType.connectionTimeout) {
            message = 'Connection timed out.';
          } else if (error.type == DioExceptionType.connectionError) {
            message = 'No internet connection.';
          }
          handler.reject(
            DioException(
              requestOptions: error.requestOptions,
              response: response,
              type: error.type,
              error: ApiException(message, statusCode: response?.statusCode),
            ),
          );
        },
      ),
    );
  }

  final Dio _dio;

  bool get isConfigured => AppConfig.apiBaseUrl.trim().isNotEmpty;

  void _requireConfiguredBackend() {
    if (!isConfigured) {
      throw const ApiException('Backend API is not configured.');
    }
  }

  Future<Response<T>> get<T>(String path, {Map<String, dynamic>? query}) {
    _requireConfiguredBackend();
    return _dio.get<T>(path, queryParameters: query);
  }

  Future<Response<T>> post<T>(String path, {dynamic data}) {
    _requireConfiguredBackend();
    return _dio.post<T>(path, data: data);
  }

  Future<Response<T>> put<T>(String path, {dynamic data}) {
    _requireConfiguredBackend();
    return _dio.put<T>(path, data: data);
  }

  Future<Response<T>> patch<T>(String path, {dynamic data}) {
    _requireConfiguredBackend();
    return _dio.patch<T>(path, data: data);
  }

  Future<Response<T>> delete<T>(String path, {dynamic data}) {
    _requireConfiguredBackend();
    return _dio.delete<T>(path, data: data);
  }
}

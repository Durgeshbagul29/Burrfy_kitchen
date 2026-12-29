import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:get/get.dart' hide FormData, MultipartFile, Response;

import '../config/app_config.dart';
import '../services/auth_session_service.dart';
import 'api_exceptions.dart';
import 'api_response.dart';
import 'network_connectivity.dart';
import 'network_interceptor.dart';
import 'network_manager.dart';

/// Centralized, reusable HTTP client for all features.
///
/// Every feature service must use this single [ApiClient] instance instead of
/// creating separate [Dio] or HTTP clients.
class ApiClient extends GetxService {
  ApiClient({
    Dio? dio,
    AuthSessionService? authSession,
    NetworkConnectivity? connectivity,
  })  : _authSessionOverride = authSession,
        _connectivity = connectivity ?? const NetworkConnectivity() {
    _dio = dio ??
        Dio(
          BaseOptions(
            baseUrl: _normalizedBaseUrl(AppConfig.baseUrl),
            connectTimeout: AppConfig.connectTimeout,
            receiveTimeout: AppConfig.receiveTimeout,
            sendTimeout: AppConfig.sendTimeout,
            headers: <String, dynamic>{
              'Accept': 'application/json',
              'X-localization': AppConfig.defaultLocale,
            },
          ),
        );

    _dio.interceptors.addAll([
      AuthInterceptor(
        tokenProvider: () => _authSession.getValidToken(),
        onUnauthorized: () =>
            _authSession.forceLogout(reason: SessionEndReason.expired),
        onAccountSuspended: (message) => _authSession.forceLogout(
          reason: SessionEndReason.suspended,
          customMessage: message,
        ),
      ),
      SafeLoggingInterceptor(),
    ]);
  }

  final AuthSessionService? _authSessionOverride;
  final NetworkConnectivity _connectivity;
  late final Dio _dio;

  AuthSessionService get _authSession =>
      _authSessionOverride ?? Get.find<AuthSessionService>();

  static String _normalizedBaseUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.endsWith('/')) {
      return trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  void _ensureConfigured() {
    if (!AppConfig.isBaseUrlConfigured) {
      throw const ConfigurationException(
        'API_BASE_URL is not configured. Pass --dart-define=API_BASE_URL=<url>.',
      );
    }
    if (_dio.options.baseUrl.isEmpty) {
      _dio.options.baseUrl = _normalizedBaseUrl(AppConfig.baseUrl);
    }
  }

  Future<ApiResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool requiresAuth = true,
    T Function(dynamic data)? parser,
    CancelToken? cancelToken,
  }) {
    return _request<T>(
      method: 'GET',
      path: path,
      queryParameters: queryParameters,
      headers: headers,
      requiresAuth: requiresAuth,
      parser: parser,
      cancelToken: cancelToken,
    );
  }

  Future<ApiResponse<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool requiresAuth = true,
    T Function(dynamic data)? parser,
    CancelToken? cancelToken,
  }) {
    return _request<T>(
      method: 'POST',
      path: path,
      data: data,
      queryParameters: queryParameters,
      headers: headers,
      requiresAuth: requiresAuth,
      parser: parser,
      cancelToken: cancelToken,
    );
  }

  Future<ApiResponse<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool requiresAuth = true,
    T Function(dynamic data)? parser,
    CancelToken? cancelToken,
  }) {
    return _request<T>(
      method: 'PUT',
      path: path,
      data: data,
      queryParameters: queryParameters,
      headers: headers,
      requiresAuth: requiresAuth,
      parser: parser,
      cancelToken: cancelToken,
    );
  }

  Future<ApiResponse<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool requiresAuth = true,
    T Function(dynamic data)? parser,
    CancelToken? cancelToken,
  }) {
    return _request<T>(
      method: 'PATCH',
      path: path,
      data: data,
      queryParameters: queryParameters,
      headers: headers,
      requiresAuth: requiresAuth,
      parser: parser,
      cancelToken: cancelToken,
    );
  }

  Future<ApiResponse<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool requiresAuth = true,
    T Function(dynamic data)? parser,
    CancelToken? cancelToken,
  }) {
    return _request<T>(
      method: 'DELETE',
      path: path,
      data: data,
      queryParameters: queryParameters,
      headers: headers,
      requiresAuth: requiresAuth,
      parser: parser,
      cancelToken: cancelToken,
    );
  }

  /// Sends a `multipart/form-data` request supporting both text fields and
  /// image/document file uploads.
  Future<ApiResponse<T>> uploadMultipart<T>(
    String path, {
    required Map<String, dynamic> fields,
    Map<String, String>? filePaths,
    Map<String, ({Uint8List bytes, String filename})>? fileBytes,
    String method = 'POST',
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool requiresAuth = true,
    T Function(dynamic data)? parser,
    ProgressCallback? onSendProgress,
    CancelToken? cancelToken,
  }) async {
    _ensureConfigured();
    try {
      final formMap = <String, dynamic>{};
      fields.forEach((key, value) {
        if (value != null) {
          formMap[key] = value;
        }
      });

      if (filePaths != null) {
        for (final entry in filePaths.entries) {
          if (entry.value.trim().isNotEmpty) {
            formMap[entry.key] = await MultipartFile.fromFile(entry.value);
          }
        }
      }

      if (fileBytes != null) {
        for (final entry in fileBytes.entries) {
          formMap[entry.key] = MultipartFile.fromBytes(
            entry.value.bytes,
            filename: entry.value.filename,
          );
        }
      }

      final formData = FormData.fromMap(formMap);
      final response = await _dio.request<dynamic>(
        path,
        data: formData,
        queryParameters: queryParameters,
        onSendProgress: onSendProgress,
        cancelToken: cancelToken,
        options: Options(
          method: method,
          headers: <String, dynamic>{
            if (headers != null) ...headers,
          },
          contentType: 'multipart/form-data',
          extra: <String, dynamic>{'requiresAuth': requiresAuth},
        ),
      );

      return _buildSuccessResponse<T>(response, parser);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const UploadException(
        'Failed to upload files. Please verify the selected files and try again.',
      );
    }
  }

  /// Downloads binary bytes along with the response `content-type`.
  Future<({Uint8List bytes, String contentType})> downloadBytesWithType(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool requiresAuth = true,
    CancelToken? cancelToken,
  }) async {
    _ensureConfigured();
    try {
      final response = await _dio.get<List<int>>(
        path,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        options: Options(
          responseType: ResponseType.bytes,
          headers: headers,
          extra: <String, dynamic>{'requiresAuth': requiresAuth},
        ),
      );
      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) {
        throw const ParseException('Downloaded file is empty.');
      }
      final contentType =
          response.headers.value('content-type')?.toLowerCase() ?? '';
      return (bytes: Uint8List.fromList(bytes), contentType: contentType);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const UnknownApiException('Failed to download document.');
    }
  }

  /// Downloads binary bytes (e.g., signed KYC documents).
  Future<Uint8List> downloadBytes(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool requiresAuth = true,
    CancelToken? cancelToken,
  }) async {
    final result = await downloadBytesWithType(
      path,
      queryParameters: queryParameters,
      headers: headers,
      requiresAuth: requiresAuth,
      cancelToken: cancelToken,
    );
    return result.bytes;
  }

  Future<ApiResponse<T>> _request<T>({
    required String method,
    required String path,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool requiresAuth = true,
    T Function(dynamic data)? parser,
    CancelToken? cancelToken,
  }) async {
    _ensureConfigured();
    try {
      final response = await _dio.request<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        options: Options(
          method: method,
          headers: <String, dynamic>{
            'Content-Type': 'application/json',
            if (headers != null) ...headers,
          },
          extra: <String, dynamic>{'requiresAuth': requiresAuth},
        ),
      );

      return _buildSuccessResponse<T>(response, parser);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError &&
          !await _connectivity.hasConnection()) {
        if (Get.isRegistered<NetworkManager>()) {
          Get.find<NetworkManager>().notifyConnectionLost();
        }
        throw const NetworkException(
          'No internet connection. Please check your network and try again.',
        );
      }
      throw ApiException.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const UnknownApiException(
        'An unexpected error occurred. Please try again.',
      );
    }
  }

  ApiResponse<T> _buildSuccessResponse<T>(
    Response<dynamic> response,
    T Function(dynamic data)? parser,
  ) {
    final statusCode = response.statusCode ?? 200;
    final raw = response.data;

    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException.fromStatusCode(statusCode, raw);
    }

    String? message;
    if (raw is Map<String, dynamic> && raw['message'] is String) {
      message = raw['message'] as String;
    }

    T? parsedData;
    if (parser != null) {
      try {
        parsedData = parser(raw);
      } catch (e) {
        throw ParseException(
          'Unexpected response format from server.',
          statusCode: statusCode,
        );
      }
    } else if (raw is T) {
      parsedData = raw;
    }

    return ApiResponse<T>(
      success: true,
      statusCode: statusCode,
      message: message,
      data: parsedData,
      raw: raw,
    );
  }
}

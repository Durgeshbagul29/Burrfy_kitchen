import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';

typedef TokenProvider = Future<String?> Function();
typedef UnauthorizedHandler = Future<void> Function();
typedef AccountSuspendedHandler = Future<void> Function(String? message);

/// Attaches standard headers and Bearer tokens to outgoing requests,
/// delegates 401 (`auth-001`) to [onUnauthorized], and delegates
/// 403 (`auth-002` only) to [onAccountSuspended].
///
/// Does NOT log out on 403 `forbidden` or `status`.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required TokenProvider tokenProvider,
    required UnauthorizedHandler onUnauthorized,
    AccountSuspendedHandler? onAccountSuspended,
  })  : _tokenProvider = tokenProvider,
        _onUnauthorized = onUnauthorized,
        _onAccountSuspended = onAccountSuspended;

  final TokenProvider _tokenProvider;
  final UnauthorizedHandler _onUnauthorized;
  final AccountSuspendedHandler? _onAccountSuspended;
  bool _handlingUnauthorized = false;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    options.headers.putIfAbsent('Accept', () => 'application/json');
    options.headers.putIfAbsent(
      'X-localization',
      () => AppConfig.defaultLocale,
    );

    final requiresAuth = options.extra['requiresAuth'] != false;
    if (requiresAuth) {
      final customToken = options.extra['customToken'] as String?;
      final token = (customToken != null && customToken.trim().isNotEmpty)
          ? customToken.trim()
          : await _tokenProvider();

      if (token != null && token.trim().isNotEmpty) {
        options.headers['Authorization'] = 'Bearer ${token.trim()}';
      } else {
        if (!_handlingUnauthorized) {
          _handlingUnauthorized = true;
          try {
            await _onUnauthorized();
          } finally {
            _handlingUnauthorized = false;
          }
        }
        handler.reject(
          DioException(
            requestOptions: options,
            type: DioExceptionType.badResponse,
            response: Response<dynamic>(
              requestOptions: options,
              statusCode: 401,
              data: const <String, dynamic>{
                'message': 'Your session has expired. Please sign in again.',
              },
            ),
          ),
        );
        return;
      }
    }

    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final requiresAuth = err.requestOptions.extra['requiresAuth'] != false;
    final statusCode = err.response?.statusCode;
    final errorCode = _extractErrorCode(err.response?.data);

    if (requiresAuth && !_handlingUnauthorized) {
      if (statusCode == 401) {
        _handlingUnauthorized = true;
        try {
          await _onUnauthorized();
        } finally {
          _handlingUnauthorized = false;
        }
      } else if (statusCode == 403 && errorCode == 'auth-002') {
        _handlingUnauthorized = true;
        try {
          await _onAccountSuspended?.call(_extractMessage(err.response?.data));
        } finally {
          _handlingUnauthorized = false;
        }
      }
    }
    handler.next(err);
  }

  String? _extractErrorCode(dynamic data) {
    if (data is Map) {
      final errors = data['errors'];
      if (errors is List && errors.isNotEmpty) {
        final first = errors.first;
        if (first is Map && first['code'] != null) {
          return first['code'].toString().trim().toLowerCase();
        }
      }
      if (data['code'] != null) {
        return data['code'].toString().trim().toLowerCase();
      }
    }
    return null;
  }

  String? _extractMessage(dynamic data) {
    if (data is Map) {
      final msg = data['message'];
      if (msg is String && msg.trim().isNotEmpty) return msg.trim();
      final errors = data['errors'];
      if (errors is List && errors.isNotEmpty) {
        final first = errors.first;
        if (first is Map && first['message'] is String) {
          return (first['message'] as String).trim();
        }
      }
    }
    return null;
  }
}

/// Debug-only HTTP logger that prints request, response, and error details
/// while redacting sensitive headers and payload fields.
class SafeLoggingInterceptor extends Interceptor {
  static const _sensitiveKeys = <String>{
    'authorization',
    'x-api-key',
    'password',
    'current_password',
    'confirm_password',
    'token',
    'reset_token',
    'fcm_token',
    'secret',
  };

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      final query = options.queryParameters.isNotEmpty
          ? ' | query=${_redactDynamic(options.queryParameters)}'
          : '';
      final body = options.data != null
          ? ' | body=${_formatData(options.data)}'
          : '';
      debugPrint(
        '[API ->] ${options.method} ${options.uri}'
        '$query$body | headers=${_redactMap(options.headers)}',
      );
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint(
        '[API <-] ${response.statusCode} ${response.requestOptions.method} '
        '${response.requestOptions.path} | response=${_formatData(response.data)}',
      );
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      final status = err.response?.statusCode ?? err.type.name;
      final resp = err.response?.data != null
          ? ' | response=${_formatData(err.response?.data)}'
          : '';
      debugPrint(
        '[API !!] $status ${err.requestOptions.method} '
        '${err.requestOptions.path} | error=${err.message}$resp',
      );
    }
    handler.next(err);
  }

  String _formatData(dynamic data) {
    if (data == null) return 'null';
    if (data is FormData) {
      final fields = <String, dynamic>{
        for (final f in data.fields) f.key: f.value,
      };
      final files = [
        for (final f in data.files) '${f.key}:${f.value.filename ?? "file"}',
      ];
      return 'FormData(fields=${_redactMap(fields)}, files=$files)';
    }
    final sanitized = _redactDynamic(data).toString();
    const maxLen = 2500;
    if (sanitized.length > maxLen) {
      return '${sanitized.substring(0, maxLen)}... [truncated ${sanitized.length - maxLen} chars]';
    }
    return sanitized;
  }

  dynamic _redactDynamic(dynamic value) {
    if (value is Map) {
      return _redactMap(
        value.map((k, v) => MapEntry(k.toString(), v)),
      );
    }
    if (value is List) {
      return value.map(_redactDynamic).toList();
    }
    return value;
  }

  Map<String, dynamic> _redactMap(Map<String, dynamic> input) {
    return input.map((key, value) {
      if (_sensitiveKeys.contains(key.toLowerCase())) {
        return MapEntry(key, '***REDACTED***');
      }
      return MapEntry(key, _redactDynamic(value));
    });
  }
}

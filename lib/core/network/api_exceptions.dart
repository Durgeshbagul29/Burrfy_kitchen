import 'package:dio/dio.dart';

/// Base exception for all API and networking failures.
abstract class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.fieldErrors,
  });

  final String message;
  final int? statusCode;
  final Map<String, List<String>>? fieldErrors;

  @override
  String toString() => message;

  /// Maps a [DioException] into a typed, user-friendly [ApiException].
  static ApiException fromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return TimeoutException(
          'Request timed out. Please check your connection and try again.',
          statusCode: error.response?.statusCode,
        );
      case DioExceptionType.connectionError:
        return const NetworkException(
          'Unable to connect to the server. Please check your internet connection.',
        );
      case DioExceptionType.cancel:
        return const CancelledException('Request was cancelled.');
      case DioExceptionType.badCertificate:
        return const NetworkException(
          'Secure connection could not be verified.',
        );
      case DioExceptionType.badResponse:
        return fromStatusCode(
          error.response?.statusCode,
          error.response?.data,
        );
      case DioExceptionType.unknown:
        final msg = error.message ?? '';
        if (msg.contains('SocketException') ||
            msg.contains('Failed host lookup')) {
          return const NetworkException(
            'No internet connection. Please check your network and try again.',
          );
        }
        return const UnknownApiException(
          'An unexpected network error occurred. Please try again.',
        );
    }
  }

  /// Maps an HTTP status code and optional response body into a typed [ApiException].
  static ApiException fromStatusCode(int? statusCode, dynamic data) {
    final extracted = _extractMessage(data);
    final fieldErrors = _extractFieldErrors(data);

    switch (statusCode) {
      case 400:
        return BadRequestException(
          extracted ?? 'Invalid request. Please verify your input.',
          statusCode: statusCode,
          fieldErrors: fieldErrors,
        );
      case 401:
        final normalized = extracted?.trim().toLowerCase().replaceAll('.', '');
        final message = (normalized == null ||
                normalized.isEmpty ||
                normalized == 'unauthorized')
            ? 'Your session has expired. Please sign in again.'
            : extracted!;
        return UnauthorizedException(
          message,
          statusCode: statusCode,
        );
      case 403:
        return ForbiddenException(
          extracted ?? 'You do not have permission to perform this action.',
          statusCode: statusCode,
        );
      case 404:
        return NotFoundException(
          extracted ?? 'The requested resource was not found.',
          statusCode: statusCode,
        );
      case 422:
        return ValidationException(
          extracted ?? 'Please check the highlighted fields and try again.',
          statusCode: statusCode,
          fieldErrors: fieldErrors,
        );
      case 429:
        return const ServerException(
          'Too many requests. Please wait a moment and try again.',
          statusCode: 429,
        );
      default:
        if (statusCode != null && statusCode >= 500) {
          return ServerException(
            extracted ?? 'Server error. Please try again later.',
            statusCode: statusCode,
          );
        }
        return UnknownApiException(
          extracted ?? 'Something went wrong. Please try again.',
          statusCode: statusCode,
          fieldErrors: fieldErrors,
        );
    }
  }

  static String? _extractMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final msg = data['message'];
      if (msg is String && msg.trim().isNotEmpty) {
        return msg.trim();
      }
      final errors = data['errors'];
      if (errors is List && errors.isNotEmpty) {
        final first = errors.first;
        if (first is Map && first['message'] is String) {
          return (first['message'] as String).trim();
        }
        if (first is String && first.trim().isNotEmpty) {
          return first.trim();
        }
      } else if (errors is Map && errors.isNotEmpty) {
        final firstVal = errors.values.first;
        if (firstVal is List && firstVal.isNotEmpty) {
          return firstVal.first.toString();
        }
        if (firstVal is String && firstVal.trim().isNotEmpty) {
          return firstVal.trim();
        }
      }
    } else if (data is String && data.trim().isNotEmpty && data.length < 200) {
      return data.trim();
    }
    return null;
  }

  static Map<String, List<String>>? _extractFieldErrors(dynamic data) {
    if (data is! Map<String, dynamic>) return null;
    final errors = data['errors'];
    if (errors is Map) {
      final result = <String, List<String>>{};
      for (final entry in errors.entries) {
        final key = entry.key.toString();
        final value = entry.value;
        if (value is List) {
          result[key] = value.map((e) => e.toString()).toList();
        } else if (value != null) {
          result[key] = [value.toString()];
        }
      }
      return result.isEmpty ? null : result;
    }
    return null;
  }
}

class NetworkException extends ApiException {
  const NetworkException(super.message, {super.statusCode});
}

class TimeoutException extends ApiException {
  const TimeoutException(super.message, {super.statusCode});
}

class BadRequestException extends ApiException {
  const BadRequestException(
    super.message, {
    super.statusCode,
    super.fieldErrors,
  });
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException(super.message, {super.statusCode});
}

class ForbiddenException extends ApiException {
  const ForbiddenException(super.message, {super.statusCode});
}

class NotFoundException extends ApiException {
  const NotFoundException(super.message, {super.statusCode});
}

class ValidationException extends ApiException {
  const ValidationException(
    super.message, {
    super.statusCode,
    super.fieldErrors,
  });
}

class ServerException extends ApiException {
  const ServerException(super.message, {super.statusCode});
}

class CancelledException extends ApiException {
  const CancelledException(super.message);
}

class ParseException extends ApiException {
  const ParseException(super.message, {super.statusCode});
}

class UploadException extends ApiException {
  const UploadException(super.message, {super.statusCode});
}

class ConfigurationException extends ApiException {
  const ConfigurationException(super.message);
}

class UnknownApiException extends ApiException {
  const UnknownApiException(
    super.message, {
    super.statusCode,
    super.fieldErrors,
  });
}

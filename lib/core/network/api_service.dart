import 'dart:io';

import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import '../error/failure.dart';

Dio createDio() => Dio(BaseOptions(
      connectTimeout: AppConstants.timeout,
      receiveTimeout: AppConstants.timeout,
      sendTimeout: AppConstants.timeout,
      headers: {'Accept': 'application/json'},
    ));

Failure mapError(Object e) {
  if (e is Failure) return e;
  if (e is DioException) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const TimeoutFailure();
      case DioExceptionType.connectionError:
        return const NoInternetFailure();
      case DioExceptionType.badResponse:
        {
          final code = e.response?.statusCode ?? 0;
          final data = e.response?.data;
          // Binance errors look like {"code": -1121, "msg": "Invalid symbol."}
          final msg = data is Map && data['msg'] is String
              ? data['msg'] as String
              : null;
          if (code == 429 || code == 418) return const RateLimitedFailure();
          if (code == 451 || code == 403) return const BlockedFailure();
          if (code == 404) return const NotFoundFailure();
          if (code >= 500) {
            return msg == null ? const ServerFailure() : ServerFailure(msg);
          }
          return msg == null ? const UnknownFailure() : UnknownFailure(msg);
        }
      default:
        if (e.error is SocketException) return const NoInternetFailure();
        return const UnknownFailure();
    }
  }
  return const UnknownFailure();
}

/// Runs a parser and converts any exception into a Failure.
T guardParse<T>(T Function() f) {
  try {
    return f();
  } catch (_) {
    throw const UnknownFailure('Received unexpected data from Binance.');
  }
}

/// Thin wrapper around Dio for Binance's public REST API. Only ever throws [Failure]s.
class ApiService {
  ApiService(this._dio);
  final Dio _dio;

  /// Index of the host that worked last, so dead hosts are not retried first.
  int _host = 0;

  /// GET [path] (e.g. `/api/v3/ticker/24hr`). On network errors or a geo-block it
  /// tries the next Binance host; errors another host cannot fix (bad symbol,
  /// rate limit) are thrown straight away.
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    const hosts = AppConstants.binanceHosts;
    Object? last;
    for (var i = 0; i < hosts.length; i++) {
      final idx = (_host + i) % hosts.length;
      try {
        final res =
            await _dio.get('${hosts[idx]}$path', queryParameters: query);
        _host = idx;
        return res.data;
      } catch (e) {
        last = e;
        if (e is DioException && e.type == DioExceptionType.badResponse) {
          final code = e.response?.statusCode ?? 0;
          if (code == 400 || code == 404 || code == 418 || code == 429) {
            throw mapError(e);
          }
        }
      }
    }
    throw mapError(last ?? const UnknownFailure());
  }
}

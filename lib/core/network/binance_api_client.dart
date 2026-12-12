import 'package:dio/dio.dart';
import 'package:pulsetrade/core/error/app_failure.dart';
import 'package:pulsetrade/core/result/result.dart';

/// Platform-agnostic REST client for Binance Spot API v3.
class BinanceApiClient {
  BinanceApiClient({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: defaultBaseUrl,
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
                headers: const {'Accept': 'application/json'},
              ),
            );

  static const String defaultBaseUrl = 'https://api.binance.com/api/v3';

  final Dio _dio;

  Future<Result<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic data) decoder,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
      );
      return Success<T>(decoder(response.data));
    } on DioException catch (e) {
      return FailureResult<T>(_mapDioException(e));
    } on FormatException catch (e) {
      return FailureResult<T>(
        UnexpectedFailure(
          message: 'Invalid response format from Binance API.',
          cause: e,
        ),
      );
    } catch (e) {
      return FailureResult<T>(
        UnexpectedFailure(
          message: 'Unexpected error communicating with Binance API.',
          cause: e,
        ),
      );
    }
  }

  AppFailure _mapDioException(DioException e) {
    final statusCode = e.response?.statusCode;
    final data = e.response?.data;
    String? apiMessage;
    String? apiCode;

    if (data is Map) {
      apiMessage = data['msg']?.toString();
      apiCode = data['code']?.toString();
    }

    if (statusCode == 404) {
      return NotFoundFailure(
        message: apiMessage ?? 'Requested Binance resource was not found.',
        code: apiCode ?? '404',
        cause: e,
      );
    }

    final message = switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout =>
        'Connection to Binance timed out. Please retry.',
      DioExceptionType.connectionError =>
        'Unable to reach Binance Spot API. Check your network connection.',
      DioExceptionType.badResponse =>
        apiMessage ?? 'Binance API returned HTTP ${statusCode ?? 'error'}.',
      DioExceptionType.cancel => 'Binance API request was cancelled.',
      DioExceptionType.badCertificate =>
        'TLS certificate verification failed for Binance API.',
      DioExceptionType.unknown =>
        apiMessage ?? e.message ?? 'Network request to Binance failed.',
    };

    return NetworkFailure(
      message: message,
      code: apiCode ?? statusCode?.toString(),
      cause: e,
    );
  }
}

import 'package:dio/dio.dart';

/// The generated client hands `DateTime` query parameters to Dio as objects, and Dio writes them with `toString()`
/// (`2026-11-21 22:00:00.000Z`, a space, not the `T` the server's ISO check requires). Turn them into ISO 8601 instants.
class QueryDateTimeInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.queryParameters = {
      for (final e in options.queryParameters.entries) e.key: e.value is DateTime ? (e.value as DateTime).toUtc().toIso8601String() : e.value,
    };
    handler.next(options);
  }
}

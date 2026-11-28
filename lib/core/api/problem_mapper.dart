import 'package:dio/dio.dart';

import '../errors/app_error.dart';

/// Turns whatever a call threw into an [AppError]. A `problem+json` body keeps the server's code and text.
AppError appErrorFrom(Object error) {
  if (error is AppError) return error;
  if (error is! DioException) return AppError.unexpected;
  final response = error.response;
  if (response == null) return AppError.network;
  final data = response.data;
  if (data is Map && data['code'] is String) {
    final detail = data['detail'];
    return AppError(
      code: data['code'] as String,
      message: detail is String && detail.isNotEmpty ? detail : AppError.unexpected.message,
      status: response.statusCode,
      fields: _fields(data['errors']),
    );
  }
  // Not ours (a proxy page, a gateway error): keep the status so callers can tell 5xx from 4xx.
  return AppError(code: AppError.unexpected.code, message: AppError.unexpected.message, status: response.statusCode);
}

Map<String, String> _fields(Object? errors) {
  if (errors is! List) return const {};
  return {
    for (final e in errors)
      if (e is Map && e['path'] is String && e['message'] is String) e['path'] as String: e['message'] as String,
  };
}

/// Runs a call and rethrows any failure as an [AppError], so repositories never leak Dio types.
Future<T> guard<T>(Future<T> Function() call) async {
  try {
    return await call();
  } catch (error) {
    throw appErrorFrom(error);
  }
}

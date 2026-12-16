import 'package:dio/dio.dart';

import 'session_tokens.dart';

const _retried = 'authRetried';

/// Adds the bearer token and, on a 401 from a protected route, refreshes once and replays the request.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({required this.dio, required this.session});

  final Dio dio;
  final SessionTokens session;

  /// `/v1/auth/*` is public except `/me` and the passkey routes that need a signed-in member (list, remove, register): a 401
  /// on a public one means wrong credentials or a dead token, not "refresh me". Passkey sign-in (`login/*`) stays public.
  static bool isPublic(String path) {
    if (!path.startsWith('/v1/auth/') || path.endsWith('/me')) return false;
    if (path.startsWith('/v1/auth/passkeys')) return path.startsWith('/v1/auth/passkeys/login/');
    return true;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = session.accessToken;
    if (token != null && !isPublic(options.path) && !options.headers.containsKey('Authorization')) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final request = err.requestOptions;
    if (err.response?.statusCode != 401 || isPublic(request.path) || request.extra[_retried] == true) {
      return handler.next(err);
    }
    if (!await session.refresh()) return handler.next(err);
    request.extra[_retried] = true;
    request.headers['Authorization'] = 'Bearer ${session.accessToken}';
    try {
      handler.resolve(await dio.fetch<dynamic>(request));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }
}

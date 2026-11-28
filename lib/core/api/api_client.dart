import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:inkmind_api/inkmind_api.dart';

import '../config/app_config.dart';
import 'auth_interceptor.dart';
import 'session_tokens.dart';

/// The one place that builds the HTTP stack. Repositories take [api]; nothing else touches Dio.
class ApiClient {
  ApiClient({required AppConfig config, required SessionTokens session, HttpClientAdapter? adapter}) {
    dio = Dio(
      BaseOptions(
        baseUrl: config.apiBaseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 30),
        // Web keeps the refresh token in an httpOnly cookie, so it needs credentials on every call and the header
        // that tells the server not to return the token in the body.
        headers: {if (kIsWeb) 'X-Client': 'web'},
        extra: {if (kIsWeb) 'withCredentials': true},
      ),
    );
    if (adapter != null) dio.httpClientAdapter = adapter;
    dio.interceptors.add(AuthInterceptor(dio: dio, session: session));
    api = InkmindApi(dio: dio, interceptors: const []);
  }

  late final Dio dio;
  late final InkmindApi api;
}

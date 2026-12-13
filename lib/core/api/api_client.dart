import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:inkmind_api/inkmind_api.dart';

import '../config/app_config.dart';
import 'auth_interceptor.dart';
import 'query_datetime_interceptor.dart';
import 'mock/mock_api_adapter.dart';
import 'mock/mock_presets.dart';
import 'session_tokens.dart';

/// The one place that builds the HTTP stack. Repositories take [api]; nothing else touches Dio.
class ApiClient {
  ApiClient({required AppConfig config, required SessionTokens session, HttpClientAdapter? adapter, String mockPreset = MockPreset.defaultId}) {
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
    // An explicit adapter (tests) wins; otherwise offline mode swaps the network for the in-memory mock.
    if (adapter != null) {
      dio.httpClientAdapter = adapter;
    } else if (config.useMockApi) {
      dio.httpClientAdapter = MockApiAdapter(presetId: mockPreset);
    }
    dio.interceptors.add(QueryDateTimeInterceptor());
    dio.interceptors.add(AuthInterceptor(dio: dio, session: session));
    api = InkmindApi(dio: dio, interceptors: const []);
  }

  late final Dio dio;
  late final InkmindApi api;
}

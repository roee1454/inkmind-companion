import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Answers requests from a script and records what was asked, so tests run without a server.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.responses);

  /// One entry per expected request, in order: (status, json body).
  final List<(int, Object?)> responses;
  final List<RequestOptions> requests = [];

  /// The headers each request carried when it was sent (a replay mutates the same [RequestOptions]).
  final List<Map<String, dynamic>> sentHeaders = [];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    sentHeaders.add(Map.of(options.headers));
    final (status, body) = responses[requests.length - 1];
    return ResponseBody.fromString(
      body == null ? '' : jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [status >= 400 ? 'application/problem+json' : 'application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// A [SessionTokens]-like double: a token that changes on refresh, and a count of refreshes.
class ScriptedSession {
  ScriptedSession({this.token, this.refreshResult = true, this.tokenAfterRefresh = 'fresh'});

  String? token;
  final bool refreshResult;
  final String tokenAfterRefresh;
  int refreshCalls = 0;
}

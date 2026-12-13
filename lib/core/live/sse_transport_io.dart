import 'dart:convert';
import 'dart:io';

import 'sse_transport.dart';

/// Opens `text/event-stream` and yields its lines. Ends when the server closes it; throws [SseHttpError] on a non-200.
Stream<String> openEventStream(Uri url, Map<String, String> headers) async* {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
  try {
    final request = await client.getUrl(url);
    headers.forEach(request.headers.set);
    final response = await request.close();
    if (response.statusCode != 200) {
      await response.drain<void>();
      throw SseHttpError(response.statusCode);
    }
    yield* response.transform(utf8.decoder).transform(const LineSplitter());
  } finally {
    client.close(force: true);
  }
}

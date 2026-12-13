import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'sse_transport.dart';

/// Same as the io version, over `fetch`: the browser's EventSource cannot send the Authorization header.
Stream<String> openEventStream(Uri url, Map<String, String> headers) {
  final abort = web.AbortController();
  final controller = StreamController<String>();

  Future<void> pump() async {
    try {
      final init = web.RequestInit(
        method: 'GET',
        headers: headers.jsify()! as web.HeadersInit,
        signal: abort.signal,
      );
      final response = await web.window.fetch(url.toString().toJS, init).toDart;
      if (response.status != 200) throw SseHttpError(response.status);
      final reader = response.body!.getReader() as web.ReadableStreamDefaultReader;
      var rest = '';
      // Multi-byte characters can be split across chunks, so decode through one stateful sink.
      final text = StringBuffer();
      final sink = const Utf8Decoder(allowMalformed: true).startChunkedConversion(StringConversionSink.fromStringSink(text));
      while (true) {
        final result = await reader.read().toDart;
        if (result.done) break;
        sink.add((result.value! as JSUint8Array).toDart);
        rest += text.toString();
        text.clear();
        // A chunk may end mid-line: keep the tail until its newline arrives.
        final parts = rest.split('\n');
        rest = parts.removeLast();
        for (final line in parts) {
          controller.add(line.endsWith('\r') ? line.substring(0, line.length - 1) : line);
        }
      }
    } catch (error, stack) {
      if (!controller.isClosed) controller.addError(error, stack);
    } finally {
      if (!controller.isClosed) await controller.close();
    }
  }

  controller.onListen = () => unawaited(pump());
  controller.onCancel = () => abort.abort();
  return controller.stream;
}

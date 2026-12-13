export 'sse_transport_io.dart' if (dart.library.js_interop) 'sse_transport_web.dart';

/// The server answered the stream request with a status other than 200.
class SseHttpError implements Exception {
  const SseHttpError(this.status);
  final int status;

  @override
  String toString() => 'SseHttpError($status)';
}

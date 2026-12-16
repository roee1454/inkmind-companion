import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// A local `/v1/stream` WebSocket server for tests: records what the app sends and lets the test send frames back.
class FakeStreamServer {
  FakeStreamServer._(this._http);

  static Future<FakeStreamServer> start() async {
    final server = FakeStreamServer._(await HttpServer.bind(InternetAddress.loopbackIPv4, 0));
    server._http.listen((req) async {
      if (req.uri.path != '/v1/stream') {
        req.response.statusCode = 404;
        await req.response.close();
        return;
      }
      final ws = await WebSocketTransformer.upgrade(req);
      server._socket = ws;
      server.connections++;
      ws.listen((raw) => server.received.add(jsonDecode(raw as String) as Map<String, dynamic>));
      server._connected.add(ws);
    });
    return server;
  }

  final HttpServer _http;
  WebSocket? _socket;
  final _connected = StreamController<WebSocket>.broadcast();
  final List<Map<String, dynamic>> received = [];
  int connections = 0;

  String get baseUrl => 'http://${_http.address.host}:${_http.port}';

  /// Waits for the next connection (or returns at once when [connections] already passed [count]).
  Future<void> connected(int count) async {
    if (connections >= count) return;
    await _connected.stream.firstWhere((_) => connections >= count).timeout(const Duration(seconds: 5));
  }

  /// Waits until the app sent [count] frames.
  Future<void> heard(int count) async {
    final end = DateTime.now().add(const Duration(seconds: 5));
    while (received.length < count && DateTime.now().isBefore(end)) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  }

  void send(Map<String, dynamic> frame) => _socket!.add(jsonEncode(frame));

  Future<void> drop({int code = 1001}) async => _socket?.close(code);

  Future<void> close() async {
    await _socket?.close();
    await _http.close(force: true);
    await _connected.close();
  }
}

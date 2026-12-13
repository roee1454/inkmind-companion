import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_providers.dart';
import '../api/session_tokens.dart';
import '../config/app_config.dart';
import 'sse_transport.dart';

/// One change the server announced: its type and the ids it carries (never content; the app refetches).
class LiveEvent {
  const LiveEvent(this.type, [this.data = const {}]);
  final String type;
  final Map<String, dynamic> data;

  /// The conversation this event is about, when it is about one.
  String? get conversationId => data['conversationId'] as String?;

  /// Not from the server: the stream just (re)connected, so anything may have changed meanwhile.
  static const reconnected = 'reconnected';
}

/// The server's `/v1/events` stream (SSE), kept open while somebody listens and reopened after a drop.
/// Events are not replayed, so every (re)connect is announced as [LiveEvent.reconnected].
class LiveEvents {
  LiveEvents({required this.baseUrl, required this.session, this.enabled = true, this.open = openEventStream});

  final String baseUrl;
  final SessionTokens session;
  final bool enabled;
  final Stream<String> Function(Uri url, Map<String, String> headers) open;

  late final StreamController<LiveEvent> _controller = StreamController<LiveEvent>.broadcast(onListen: _start, onCancel: _stop);
  bool _running = false;
  Timer? _retry;
  int _failures = 0;

  Stream<LiveEvent> get stream => _controller.stream;

  void _start() {
    if (!enabled || _running) return;
    _running = true;
    unawaited(_loop());
  }

  void _stop() {
    if (_controller.hasListener) return;
    _running = false;
    _retry?.cancel();
  }

  void dispose() {
    _running = false;
    _retry?.cancel();
    unawaited(_controller.close());
  }

  Future<void> _loop() async {
    while (_running) {
      final token = session.accessToken;
      if (token == null) {
        // Signed out: look again soon, the sign-in may be a moment away.
        await _wait(const Duration(seconds: 3));
        continue;
      }
      try {
        final url = Uri.parse('$baseUrl/v1/events');
        var first = true;
        String? type;
        final data = StringBuffer();
        await for (final line in open(url, {'Authorization': 'Bearer $token', 'Accept': 'text/event-stream', 'Cache-Control': 'no-cache'})) {
          if (!_running) return;
          if (first) {
            first = false;
            _failures = 0;
            _emit(const LiveEvent(LiveEvent.reconnected));
          }
          if (line.isEmpty) {
            if (type != null && type != 'heartbeat') _emit(LiveEvent(type, _decode(data.toString())));
            type = null;
            data.clear();
          } else if (line.startsWith('event:')) {
            type = line.substring(6).trim();
          } else if (line.startsWith('data:')) {
            data.write(line.substring(5).trim());
          }
        }
      } on SseHttpError catch (e) {
        if (e.status == 401) await session.refresh();
      } on Object {
        // A dropped connection: fall through to the retry below.
      }
      if (!_running) return;
      _failures++;
      await _wait(Duration(seconds: _failures > 5 ? 30 : _failures * 2));
    }
  }

  Map<String, dynamic> _decode(String raw) {
    try {
      final v = jsonDecode(raw);
      return v is Map<String, dynamic> ? v : const {};
    } on FormatException {
      return const {};
    }
  }

  void _emit(LiveEvent e) {
    if (!_controller.isClosed) _controller.add(e);
  }

  Future<void> _wait(Duration d) {
    final done = Completer<void>();
    _retry = Timer(d, done.complete);
    return done.future;
  }
}

final liveEventsProvider = Provider<LiveEvents>((ref) {
  final config = ref.watch(appConfigProvider);
  final live = LiveEvents(baseUrl: config.apiBaseUrl, session: ref.watch(sessionTokensProvider), enabled: !config.useMockApi);
  ref.onDispose(live.dispose);
  return live;
});

/// Calls [onChange] shortly after the last matching event, so a burst of events (a message, its status, the typing phase) is one refetch.
/// Returns what stops listening.
void Function() listenToLiveEvents(
  LiveEvents live, {
  required bool Function(LiveEvent e) matches,
  required void Function() onChange,
  Duration debounce = const Duration(milliseconds: 250),
}) {
  Timer? timer;
  final sub = live.stream.where(matches).listen((_) {
    timer?.cancel();
    timer = Timer(debounce, onChange);
  });
  return () {
    timer?.cancel();
    unawaited(sub.cancel());
  };
}

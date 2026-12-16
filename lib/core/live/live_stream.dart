import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../api/api_providers.dart';
import '../api/session_tokens.dart';

/// One entity the server says changed, as it is now. [data] is the same JSON the REST route returns, for the entities the
/// server sends whole (messages, inbox rows); without it, load the entity again.
class LiveChange {
  const LiveChange({required this.entity, required this.id, required this.deleted, this.data, this.conversationId});

  factory LiveChange.fromJson(Map<String, dynamic> j) => LiveChange(
    entity: j['entity'] as String,
    id: j['id'] as String,
    deleted: j['op'] == 'delete',
    data: j['data'] as Map<String, dynamic>?,
    conversationId: j['conversationId'] as String?,
  );

  final String entity;
  final String id;
  final bool deleted;
  final Map<String, dynamic>? data;
  final String? conversationId;
}

/// What the stream hands to the screens.
sealed class LiveFrame {
  const LiveFrame();
}

/// The server cannot say what changed since the last frame: load every screen again.
class LiveReset extends LiveFrame {
  const LiveReset();
}

class LiveChanges extends LiveFrame {
  const LiveChanges(this.changes);
  final List<LiveChange> changes;
}

enum LiveStatus { connecting, live }

/// The server's `/v1/stream` WebSocket (docs/live-stream.md on the server). Open while somebody listens. It keeps the
/// cursor of the last frame, so a reconnect brings only what was missed. 45 seconds without a frame (the server pings
/// every 20) count as a dead connection, so a half-open socket never leaves the screens silently stale.
class LiveStream {
  LiveStream({
    required this.baseUrl,
    required this.session,
    this.enabled = true,
    WebSocketChannel Function(Uri url)? connect,
    this.silence = const Duration(seconds: 45),
    Random? random,
  }) : _connect = connect ?? WebSocketChannel.connect,
       _random = random ?? Random();

  final String baseUrl;
  final SessionTokens session;
  final bool enabled;
  final Duration silence;
  final WebSocketChannel Function(Uri url) _connect;
  final Random _random;

  late final StreamController<LiveFrame> _frames = StreamController<LiveFrame>.broadcast(onListen: _start, onCancel: _stop);

  /// Whether changes arrive right now; screens show "connecting" when it stays [LiveStatus.connecting].
  final ValueNotifier<LiveStatus> status = ValueNotifier(LiveStatus.connecting);

  String? _cursor;
  bool _running = false;
  int _failures = 0;
  DateTime _lastFrame = DateTime.fromMillisecondsSinceEpoch(0);
  WebSocketChannel? _channel;
  Completer<void>? _pause;
  Timer? _pauseTimer;
  void Function()? _abort;

  Stream<LiveFrame> get frames => _frames.stream;

  @visibleForTesting
  String? get cursor => _cursor;

  Uri get _url {
    final base = Uri.parse(baseUrl);
    return base.replace(scheme: base.scheme == 'https' ? 'wss' : 'ws', path: '${base.path.replaceAll(RegExp(r'/$'), '')}/v1/stream');
  }

  void _start() {
    if (!enabled || _running) return;
    _running = true;
    unawaited(_loop());
  }

  void _stop() {
    if (_frames.hasListener) return;
    _halt();
  }

  void _halt() {
    _running = false;
    _pauseTimer?.cancel();
    _abort?.call();
    final pause = _pause;
    if (pause != null && !pause.isCompleted) pause.complete();
    unawaited(_channel?.sink.close());
  }

  void dispose() {
    _halt();
    unawaited(_frames.close());
    status.dispose();
  }

  /// The app came back to the front: a socket that has been quiet for a while may be dead without knowing it, and a
  /// retry may be waiting out its backoff. Either way, connect now.
  void wake() {
    if (!_running) return;
    if (status.value == LiveStatus.live && DateTime.now().difference(_lastFrame) < const Duration(seconds: 25)) return;
    _failures = 0;
    final pause = _pause;
    if (pause != null && !pause.isCompleted) {
      pause.complete();
    } else {
      _abort?.call();
      unawaited(_channel?.sink.close());
    }
  }

  Future<void> _loop() async {
    while (_running) {
      final token = session.accessToken;
      if (token == null) {
        // Signed out: look again soon, the sign-in may be a moment away.
        await _sleep(const Duration(seconds: 3));
        continue;
      }
      final closeCode = await _session(token);
      _setStatus(LiveStatus.connecting);
      if (!_running) return;
      if (closeCode == 4401 && !await session.refresh()) {
        await _sleep(const Duration(seconds: 30));
        continue;
      }
      if (closeCode != 4401) _failures++;
      await _sleep(_backoff());
    }
  }

  /// One connection, from hello to close. Returns the close code.
  Future<int?> _session(String token) async {
    final channel = _channel = _connect(_url);
    final done = Completer<void>();
    Timer? watchdog;
    void finish() {
      watchdog?.cancel();
      if (!done.isCompleted) done.complete();
    }

    // The watchdog runs from the start, so a connect that hangs is given up like a silent socket.
    void feed() {
      _lastFrame = DateTime.now();
      watchdog?.cancel();
      watchdog = Timer(silence, () {
        unawaited(channel.sink.close());
        finish();
      });
    }

    _abort = finish;
    feed();
    unawaited(channel.ready.then((_) {}, onError: (Object _) => finish()));
    final sub = channel.stream.listen(
      (raw) {
        feed();
        _onFrame(raw);
      },
      onError: (Object _) => finish(),
      onDone: finish,
      cancelOnError: true,
    );
    try {
      channel.sink.add(jsonEncode({'type': 'hello', 'token': token, if (_cursor != null) 'cursor': _cursor}));
      await done.future;
    } on Object {
      // Could not connect: the loop waits and tries again.
    } finally {
      _abort = null;
      watchdog?.cancel();
      await sub.cancel();
      unawaited(channel.sink.close());
      if (identical(_channel, channel)) _channel = null;
    }
    return channel.closeCode;
  }

  void _onFrame(Object? raw) {
    if (raw is! String) return;
    final Map<String, dynamic> frame;
    try {
      final v = jsonDecode(raw);
      if (v is! Map<String, dynamic>) return;
      frame = v;
    } on FormatException {
      return;
    }
    final cursor = frame['cursor'] as String?;
    switch (frame['type']) {
      case 'reset':
        _cursor = cursor;
        _emit(const LiveReset());
      case 'changes':
        final list = frame['changes'];
        if (list is List) {
          _emit(
            LiveChanges([
              for (final c in list)
                if (c is Map<String, dynamic>) LiveChange.fromJson(c),
            ]),
          );
        }
        _cursor = cursor ?? _cursor;
      case 'live':
        _cursor = cursor ?? _cursor;
        _failures = 0;
        _setStatus(LiveStatus.live);
    }
  }

  void _emit(LiveFrame f) {
    if (!_frames.isClosed) _frames.add(f);
  }

  void _setStatus(LiveStatus s) {
    if (_running || s == LiveStatus.connecting) status.value = s;
  }

  /// 0.5 s doubling to 15 s, each wait between half and all of it so a restarted server is not hit by every app at once.
  Duration _backoff() {
    final ms = min(15000, 500 * pow(2, max(0, _failures - 1)).toInt());
    return Duration(milliseconds: ms ~/ 2 + _random.nextInt(ms ~/ 2 + 1));
  }

  Future<void> _sleep(Duration d) async {
    final pause = _pause = Completer<void>();
    final timer = _pauseTimer = Timer(d, () {
      if (!pause.isCompleted) pause.complete();
    });
    await pause.future;
    timer.cancel();
    _pause = null;
  }
}

final liveStreamProvider = Provider<LiveStream>((ref) {
  final config = ref.watch(appConfigProvider);
  final live = LiveStream(baseUrl: config.apiBaseUrl, session: ref.watch(sessionTokensProvider), enabled: !config.useMockApi);
  ref.onDispose(live.dispose);
  return live;
});

/// The stream's state for screens: connecting only after a few seconds without it, so a quick reconnect shows nothing.
final liveDownProvider = NotifierProvider<LiveDown, bool>(LiveDown.new);

class LiveDown extends Notifier<bool> {
  @override
  bool build() {
    final live = ref.watch(liveStreamProvider);
    if (!live.enabled) return false;
    Timer? timer;
    void schedule() => timer = Timer(const Duration(seconds: 4), () => state = true);
    void onStatus() {
      timer?.cancel();
      if (live.status.value == LiveStatus.live) {
        state = false;
      } else {
        schedule();
      }
    }

    live.status.addListener(onStatus);
    ref.onDispose(() {
      timer?.cancel();
      live.status.removeListener(onStatus);
    });
    if (live.status.value != LiveStatus.live) schedule();
    return false;
  }
}

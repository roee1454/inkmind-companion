import 'dart:async';

import 'package:companion/core/api/session_tokens.dart';
import 'package:companion/core/live/live_events.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('turns SSE lines into events, announces the connect and ignores heartbeats', () async {
    final lines = StreamController<String>();
    final session = TokenHolder()..accessToken = 't';
    Map<String, String>? sentHeaders;
    final live = LiveEvents(
      baseUrl: 'http://x',
      session: session,
      open: (url, headers) {
        sentHeaders = headers;
        return lines.stream;
      },
    );
    final seen = <LiveEvent>[];
    final sub = live.stream.listen(seen.add);

    lines
      ..add('event: heartbeat')
      ..add('data: {}')
      ..add('')
      ..add('event: message.created')
      ..add('data: {"conversationId":"c1","messageId":"m1"}')
      ..add('');
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(sentHeaders!['Authorization'], 'Bearer t');
    expect(seen.map((e) => e.type), [LiveEvent.reconnected, 'message.created']);
    expect(seen.last.conversationId, 'c1');
    expect(seen.last.data['messageId'], 'm1');

    await sub.cancel();
    live.dispose();
    await lines.close();
  });
}

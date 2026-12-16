import 'dart:math';

import 'package:companion/core/api/session_tokens.dart';
import 'package:companion/core/live/live_stream.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_stream_server.dart';

void main() {
  late FakeStreamServer server;
  setUp(() async => server = await FakeStreamServer.start());
  tearDown(() async => server.close());

  LiveStream open(SessionTokens session, {Duration silence = const Duration(seconds: 45)}) =>
      LiveStream(baseUrl: server.baseUrl, session: session, silence: silence, random: Random(1));

  test('says hello with the token, hands over changes and goes live', () async {
    final live = open(TokenHolder()..accessToken = 't1');
    addTearDown(live.dispose);
    final frames = <LiveFrame>[];
    final sub = live.frames.listen(frames.add);
    addTearDown(sub.cancel);

    await server.connected(1);
    await server.heard(1);
    expect(server.received.first, {'type': 'hello', 'token': 't1'});

    server
      ..send({'type': 'reset', 'cursor': '5:10'})
      ..send({
        'type': 'changes',
        'cursor': '6:12',
        'changes': [
          {
            'entity': 'message',
            'id': 'm1',
            'op': 'upsert',
            'conversationId': 'c1',
            'data': {'id': 'm1'},
          },
          {'entity': 'customer', 'id': 'k1', 'op': 'delete'},
        ],
      })
      ..send({'type': 'live', 'cursor': '6:12'});
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(frames.first, isA<LiveReset>());
    final changes = (frames[1] as LiveChanges).changes;
    expect(changes.map((c) => (c.entity, c.id, c.deleted, c.conversationId)), [
      ('message', 'm1', false, 'c1'),
      ('customer', 'k1', true, null),
    ]);
    expect(live.status.value, LiveStatus.live);
    expect(live.cursor, '6:12');
  });

  test('reconnects after a drop and sends the last cursor', () async {
    final live = open(TokenHolder()..accessToken = 't');
    addTearDown(live.dispose);
    final sub = live.frames.listen((_) {});
    addTearDown(sub.cancel);

    await server.connected(1);
    await server.heard(1);
    server.send({'type': 'live', 'cursor': '9:40'});
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await server.drop();

    await server.connected(2);
    await server.heard(2);
    expect(server.received[1], {'type': 'hello', 'token': 't', 'cursor': '9:40'});
  });

  test('a silent connection counts as dead and is replaced', () async {
    final live = open(TokenHolder()..accessToken = 't', silence: const Duration(milliseconds: 300));
    addTearDown(live.dispose);
    final sub = live.frames.listen((_) {});
    addTearDown(sub.cancel);

    await server.connected(1);
    server.send({'type': 'live', 'cursor': '1:1'});
    // The server says nothing more: the watchdog closes the socket and a new one opens.
    await server.connected(2);
    expect(server.connections, 2);
  });

  test('a rejected token is refreshed before the next try', () async {
    final session = TokenHolder()..accessToken = 'old';
    var refreshed = 0;
    session.refresher = () async {
      refreshed++;
      session.accessToken = 'new';
      return true;
    };
    final live = open(session);
    addTearDown(live.dispose);
    final sub = live.frames.listen((_) {});
    addTearDown(sub.cancel);

    await server.connected(1);
    await server.heard(1);
    await server.drop(code: 4401);

    await server.connected(2);
    await server.heard(2);
    expect(refreshed, 1);
    expect(server.received[1]['token'], 'new');
  });
}

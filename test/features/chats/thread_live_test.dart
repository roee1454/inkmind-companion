import 'package:companion/core/api/api_client.dart';
import 'package:companion/core/api/mock/mock_api_adapter.dart';
import 'package:companion/core/api/session_tokens.dart';
import 'package:companion/core/config/app_config.dart';
import 'package:companion/core/live/live_stream.dart';
import 'package:companion/features/chats/data/chat_models.dart';
import 'package:companion/features/chats/data/chats_repository.dart';
import 'package:companion/features/chats/state/thread_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_stream_server.dart';

/// Counts the message loads, so the test sees that a live message needs none.
class _CountingChats extends ChatsRepository {
  _CountingChats(super.api);
  int pages = 0;

  @override
  Future<MessagesPage> messages(String id, {int limit = 50, String? before}) {
    pages++;
    return super.messages(id, limit: limit, before: before);
  }
}

Map<String, dynamic> _message(String id, String body, {String status = 'sent'}) => {
  'id': id,
  'direction': 'inbound',
  'senderType': 'customer',
  'senderStaffId': null,
  'senderStaffName': null,
  'type': 'text',
  'body': body,
  'mediaUrl': null,
  'mediaDownloadUrl': null,
  'mediaMime': null,
  'mediaName': null,
  'mediaBytes': null,
  'mediaWidth': null,
  'mediaHeight': null,
  'audio': null,
  'status': status,
  'timestamp': DateTime.now().toUtc().toIso8601String(),
  'replyToWamid': null,
  'errorDetail': null,
  'seen': false,
  'mediaCategory': null,
  'whatsappMessageId': 'wamid.$id',
  'appointmentId': null,
  'clientId': null,
  'answersParkedQuestion': null,
  'quoted': null,
  'customerReaction': null,
  'studioReaction': null,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a message on the stream shows in the open thread without loading it again', () async {
    final server = await FakeStreamServer.start();
    addTearDown(server.close);
    final client = ApiClient(
      config: const AppConfig(apiBaseUrl: 'http://unused', useMockApi: true),
      session: const NoSession(),
      adapter: MockApiAdapter(latency: Duration.zero),
    );
    final repo = _CountingChats(client.api);
    final container = ProviderContainer(
      overrides: [
        chatsRepositoryProvider.overrideWithValue(repo),
        liveStreamProvider.overrideWithValue(LiveStream(baseUrl: server.baseUrl, session: TokenHolder()..accessToken = 't')),
      ],
    );
    addTearDown(container.dispose);
    container.listen(threadProvider('c3'), (_, _) {});
    final first = await container.read(threadProvider('c3').future);
    await server.connected(1);
    final loads = repo.pages;

    server.send({
      'type': 'changes',
      'cursor': '1:1',
      'changes': [
        {'entity': 'message', 'id': 'live-1', 'op': 'upsert', 'conversationId': 'c3', 'data': _message('live-1', 'שלום')},
        {'entity': 'message', 'id': 'other', 'op': 'upsert', 'conversationId': 'c4', 'data': _message('other', 'לא כאן')},
      ],
    });
    await Future<void>.delayed(const Duration(milliseconds: 200));

    final now = container.read(threadProvider('c3')).value!;
    expect(now.messages.length, first.messages.length + 1);
    expect(now.messages.last.body, 'שלום');
    expect(repo.pages, loads, reason: 'the message came whole');

    server.send({
      'type': 'changes',
      'cursor': '1:2',
      'changes': [
        {'entity': 'message', 'id': 'live-1', 'op': 'upsert', 'conversationId': 'c3', 'data': _message('live-1', 'שלום', status: 'read')},
      ],
    });
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final ticked = container.read(threadProvider('c3')).value!;
    expect(ticked.messages.length, now.messages.length, reason: 'an update replaces, it does not add');
  });
}

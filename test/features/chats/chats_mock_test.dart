import 'package:companion/core/api/mock/mock_api_adapter.dart';
import 'package:companion/features/chats/data/chats_repository.dart';
import 'package:companion/features/chats/logic/thread_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:companion/core/api/api_client.dart';
import 'package:companion/core/api/session_tokens.dart';
import 'package:companion/core/config/app_config.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ChatsRepository repo() {
    final client = ApiClient(
      config: const AppConfig(apiBaseUrl: 'http://unused', useMockApi: true),
      session: const NoSession(),
      adapter: MockApiAdapter(latency: Duration.zero),
    );
    return ChatsRepository(client.api);
  }

  test('lists the seeded conversations and their messages', () async {
    final r = repo();
    final chats = await r.list();
    expect(chats.length, 12);
    final page = await r.messages('c3');
    expect(page.messages, isNotEmpty);
    expect(page.messages.first.timestamp.isBefore(page.messages.last.timestamp), isTrue);
  });

  test('take over then send adds a staff message', () async {
    final r = repo();
    await r.takeOver('c3');
    await r.send('c3', 'שלום');
    final page = await r.messages('c3');
    expect(page.messages.last.body, 'שלום');
    expect((await r.list()).firstWhere((c) => c.id == 'c3').status.name, 'staffHandling');
  });

  test('a closed window disables the composer', () async {
    final r = repo();
    final chat = (await r.list()).firstWhere((c) => c.id == 'c9');
    final view = deriveThreadView(chat: chat, appointment: null, messages: const [], now: DateTime.now(), problems: const ThreadProblems());
    expect(view.footer, ThreadFooter.disabled);
  });

  test('templates are the approved ones only', () async {
    expect((await repo().templates()).length, 3);
  });
}

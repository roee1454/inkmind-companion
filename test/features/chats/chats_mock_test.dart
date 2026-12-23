import 'package:companion/core/api/mock/mock_api_adapter.dart';
import 'package:companion/features/bot_cards/data/bot_cards_repository.dart';
import 'package:companion/features/bot_cards/logic/decisions.dart';
import 'package:companion/features/chats/data/chat_models.dart';
import 'package:companion/features/chats/data/chats_repository.dart';
import 'package:companion/features/chats/modals/chat_modals.dart' show pauseUntil;
import 'package:companion/features/chats/state/chats_state.dart';
import 'package:companion/features/chats/logic/thread_view.dart';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:companion/ui/app_voice.dart';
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

  test('a send repeated with its client id is stored once (BC-068)', () async {
    final r = repo();
    await r.takeOver('c3');
    final before = (await r.messages('c3')).messages.length;
    final a = await r.send('c3', 'שוב', clientId: 'id-1');
    final b = await r.send('c3', 'שוב', clientId: 'id-1');
    expect(b.id, a.id);
    expect(a.clientId, 'id-1');
    expect((await r.messages('c3')).messages.length, before + 1);
  });

  test('a voice note goes up with its recording and comes back as a voice message (BC-070)', () async {
    final r = repo();
    await r.takeOver('c3');
    final clip = VoiceClip(
      audio: RecordedAudio(bytes: [1, 2, 3, 4], mimeType: 'audio/mp4', filename: 'voice.m4a'),
      duration: const Duration(seconds: 3),
      waveform: const [10, 20],
    );
    final sent = await r.sendVoice('c3', clip, clientId: 'voice-1');
    expect(sent.isVoice, isTrue);
    expect(sent.clientId, 'voice-1');
    expect((await r.sendVoice('c3', clip, clientId: 'voice-1')).id, sent.id);
  });

  test('a picture sent with a caption comes back as a picture message, once per client id (BC-069)', () async {
    final r = repo();
    await r.takeOver('c3');
    final before = (await r.messages('c3')).messages.length;
    final file = PickedAttachment(
      bytes: Uint8List.fromList([0xff, 0xd8, 0xff, 0xe0, 1, 2, 3]),
      name: 'סקיצה.jpg',
      mime: 'image/jpeg',
    );
    final a = await r.sendAttachment('c3', file, caption: 'ככה?', clientId: 'pic-1');
    final b = await r.sendAttachment('c3', file, caption: 'ככה?', clientId: 'pic-1');
    expect(b.id, a.id);
    expect(a.type, 'image');
    expect(a.body, 'ככה?');
    expect(a.media?.name, 'סקיצה.jpg');
    expect(a.media?.url, startsWith('data:image/jpeg'));
    expect((await r.messages('c3')).messages.length, before + 1);
  });

  test('a closed window disables the composer', () async {
    final r = repo();
    final chat = (await r.list()).firstWhere((c) => c.id == 'c9');
    final view = deriveThreadView(chat: chat, messages: const [], now: DateTime.now(), problems: const ThreadProblems());
    expect(view.footer, ThreadFooter.disabled);
  });

  test('a draft waiting for staff is a decision (B-88)', () async {
    final chats = await repo().list();
    final c4 = chats.firstWhere((c) => c.id == 'c4');
    expect(c4.draftWaiting, isTrue);
    expect(c4.needsStaff, isFalse);
    final d = decisionsOf(cards: const [], chats: chats, now: DateTime.now()).where((d) => d.conversationId == 'c4');
    expect(d.map((d) => d.type), [DecisionType.draft]);
    expect(ChatFilter.bot.matches(c4), isTrue);
  });

  test('a decision card names its conversation, and the conversation shows that a card waits (B-27)', () async {
    final client = ApiClient(
      config: const AppConfig(apiBaseUrl: 'http://unused', useMockApi: true),
      session: const NoSession(),
      adapter: MockApiAdapter(latency: Duration.zero),
    );
    final cards = await BotCardsRepository(client).list();
    final c1 = (await repo().list()).firstWhere((c) => c.id == 'c1');
    expect(cards.where((c) => c.conversationId == 'c1').map((c) => c.customerId), [c1.customerId]);
    expect(hasCard({for (final c in cards) c.conversationId ?? c.customerId}, c1), isTrue);
  });

  test('pause, block and unblock move who answers (B-60)', () async {
    final r = repo();
    final until = DateTime.now().add(const Duration(hours: 3));
    await r.pause('c3', until);
    var c3 = (await r.list()).firstWhere((c) => c.id == 'c3');
    expect(c3.control, ChatControl.paused);
    expect(c3.pausedUntil!.isAtSameMomentAs(until), isTrue);
    expect(ChatFilter.bot.matches(c3), isFalse);
    await r.block('c3');
    c3 = (await r.list()).firstWhere((c) => c.id == 'c3');
    expect(c3.blocked, isTrue);
    expect(c3.pausedUntil, isNull);
    await r.unblock('c3');
    c3 = (await r.list()).firstWhere((c) => c.id == 'c3');
    expect(c3.botActive, isTrue);
  });

  test('the bot writes Hebrew until staff set English (B-58)', () async {
    final r = repo();
    expect((await r.list()).firstWhere((c) => c.id == 'c3').language, ChatLanguage.he);
    expect(await r.setLanguage('c3', ChatLanguage.en), ChatLanguage.en);
    expect((await r.list()).firstWhere((c) => c.id == 'c3').language, ChatLanguage.en);
  });

  test('the pause lengths count from now; "tomorrow" is 10:00', () {
    final now = DateTime(2026, 12, 16, 22, 30);
    expect(pauseUntil('3h', now), DateTime(2026, 12, 17, 1, 30));
    expect(pauseUntil('tomorrow', now), DateTime(2026, 12, 17, 10));
    expect(pauseUntil('week', now), DateTime(2026, 12, 23, 22, 30));
  });

  test('templates are the approved ones only', () async {
    final he = await repo().templates();
    expect(he.length, 13);
    final names = (await repo().templates(language: ChatLanguage.en)).where((t) => t.name == 'booking_nudge');
    expect(names.length, 1, reason: 'one template per name, not one per language');
    expect(names.single.languageCode, 'en');
    // The studio's own wording stands in place of the original it replaces, under its own name on Meta.
    final hold = he.where((t) => t.displayName == 'תזכורת לשריון').single;
    expect(hold.name, startsWith('hold_reminder_w'));
    expect(hold.bodyText, contains('שמרתי לך את יום {{2}} בשעה {{3}}'));
  });
}

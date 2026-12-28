import 'package:companion/core/api/api_providers.dart';
import 'package:companion/core/auth/session_controller.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/chats/data/chat_models.dart';
import 'package:companion/features/chats/data/chats_repository.dart';
import 'package:companion/features/chats/state/chats_state.dart';
import 'package:companion/features/chats/state/thread_state.dart';
import 'package:companion/ui/ui.dart' show MessageSender;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../projects/projects_support.dart' show mockApiClient;

/// Counts what is asked of the server, and hands the messages over in small pages.
class _Repo extends ChatsRepository {
  _Repo(super.api);
  int size = 50;
  AppError? refuses;

  @override
  Future<MessagesPage> messages(String id, {int limit = 50, String? before}) => super.messages(id, limit: size, before: before);

  @override
  Future<ChatSummary> mark(String id, {bool? unread, bool? archived, bool? pinned, bool? muted}) async {
    if (refuses case final e?) throw e;
    return super.mark(id, unread: unread, archived: archived, pinned: pinned, muted: muted);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Repo repo;

  /// The list over the offline server, as the member whose pins and mutes its data holds.
  Future<ProviderContainer> open() async {
    repo = _Repo(mockApiClient().api);
    final me = (await repo.list()).firstWhere((c) => c.pinnedBy.isNotEmpty).pinnedBy.single;
    final container = ProviderContainer(
      overrides: [apiClientProvider.overrideWithValue(mockApiClient()), chatsRepositoryProvider.overrideWithValue(repo), myStaffIdProvider.overrideWithValue(me), myNameProvider.overrideWithValue(null)],
    );
    addTearDown(container.dispose);
    container.listen(visibleChatsProvider, (_, _) {});
    await container.read(chatListProvider.future);
    return container;
  }

  List<String> shown(ProviderContainer c) => [for (final x in c.read(visibleChatsProvider)!) x.id];
  ChatSummary chat(ProviderContainer c, String id) => c.read(chatListProvider).value!.chats.firstWhere((x) => x.id == id);

  test('the pinned stand first, each time in the order of the list', () async {
    final c = await open(), list = c.read(chatListProvider.notifier);
    expect(shown(c).first, 'c5');
    final before = shown(c);
    expect(await list.mark('c7', pinned: true), isNull);
    final pins = shown(c).take(2).toSet();
    expect(pins, {'c5', 'c7'});
    expect(await list.mark('c5', pinned: false), isNull);
    expect(await list.mark('c7', pinned: false), isNull);
    expect(shown(c).toSet(), before.toSet());
    expect(shown(c).first, isNot('c5'));
  });

  test('a fourth pin is refused in the server\'s words, and the row goes back', () async {
    final c = await open(), list = c.read(chatListProvider.notifier);
    await list.mark('c1', pinned: true);
    await list.mark('c2', pinned: true);
    final words = await list.mark('c3', pinned: true);
    expect(words, contains('3'));
    expect(chat(c, 'c3').pinnedBy, isEmpty);
    expect(shown(c).take(3).toSet(), {'c5', 'c1', 'c2'});
  });

  test('put away, it leaves the lists and the count of what is unread, and waits in the archive', () async {
    final c = await open(), list = c.read(chatListProvider.notifier);
    final unread = c.read(unreadTotalProvider), of = chat(c, 'c1').unreadCount;
    expect(of, greaterThan(0));
    await list.mark('c1', archived: true);
    expect(shown(c), isNot(contains('c1')));
    expect(c.read(unreadTotalProvider), unread - of);
    c.read(chatFilterProvider.notifier).set(ChatFilter.archive);
    expect(shown(c), contains('c1'));
    await list.mark('c1', archived: false);
    expect(shown(c), isNot(contains('c1')));
    c.read(chatFilterProvider.notifier).set(ChatFilter.all);
    expect(shown(c), contains('c1'));
  });

  test('a search from "all" also finds what was put away', () async {
    final c = await open();
    final name = chat(c, 'c1').customerName;
    await c.read(chatListProvider.notifier).mark('c1', archived: true);
    c.read(chatQueryProvider.notifier).set(name);
    expect(shown(c), ['c1']);
  });

  test('marked as unread by hand it counts as one, and reading it takes the mark off', () async {
    final c = await open(), list = c.read(chatListProvider.notifier);
    final before = c.read(unreadTotalProvider);
    expect(chat(c, 'c9').unread, isFalse);
    await list.mark('c9', unread: true);
    expect(chat(c, 'c9').unread, isTrue);
    expect(c.read(unreadTotalProvider), before + 1);
    await list.seen('c9');
    expect(chat(c, 'c9').unread, isFalse);
    await list.refresh();
    expect(chat(c, 'c9').unread, isFalse, reason: 'the server knows it too');
  });

  test('when the server cannot be reached the row goes back to what it was', () async {
    final c = await open();
    repo.refuses = AppError.network;
    final sent = c.read(chatListProvider.notifier).mark('c1', archived: true);
    expect(shown(c), isNot(contains('c1')), reason: 'at once');
    expect(await sent, AppError.network.message);
    expect(shown(c), contains('c1'));
  });

  group('in a conversation', () {
    Future<(ProviderContainer, ThreadController)> thread(String id, {int size = 50}) async {
      final c = await open();
      repo.size = size;
      c.listen(threadProvider(id), (_, _) {});
      await c.read(threadProvider(id).future);
      return (c, c.read(threadProvider(id).notifier));
    }

    ThreadState state(ProviderContainer c, String id) => c.read(threadProvider(id)).value!;

    test('an answer carries what it quotes, on the page and on the server', () async {
      final (c, t) = await thread('c1');
      final asked = state(c, 'c1').messages.firstWhere((m) => m.sender == MessageSender.client);
      final answering = c.listen(answeringProvider('c1'), (_, _) {});
      c.read(answeringProvider('c1').notifier).to(asked);
      expect(answering.read()?.id, asked.id);
      final quoted = c.read(answeringProvider('c1').notifier).take();
      expect(answering.read(), isNull, reason: 'one answer, one quote');
      await t.send('יש, ממש מול', answers: quoted);
      expect(state(c, 'c1').messages.last.quoted?.id, asked.id);
      expect((await repo.messages('c1')).messages.last.quoted?.body, asked.body);
    });

    test('an emoji is put on a message, changed and taken off', () async {
      final (c, t) = await thread('c1');
      ChatMessage first() => state(c, 'c1').messages.first;
      expect(await t.react(first(), '🔥'), isNull);
      expect(first().studioReaction, '🔥');
      expect(await t.react(first(), '🙏'), isNull);
      expect((await repo.messages('c1')).messages.first.studioReaction, '🙏');
      expect(await t.react(first(), null), isNull);
      expect(first().studioReaction, isNull);
    });

    test('once WhatsApp\'s window closed the emoji goes back and the reason is told', () async {
      final (c, t) = await thread('c9');
      final m = state(c, 'c9').messages.first;
      expect(await t.react(m, '🔥'), isNotEmpty);
      expect(state(c, 'c9').messages.first.studioReaction, isNull);
    });

    test('a quoted message far up is loaded, page after page', () async {
      final all = (await _Repo(mockApiClient().api).messages('c3')).messages;
      expect(all.length, greaterThan(4), reason: 'needs a few pages');
      final (c, t) = await thread('c3', size: 2);
      expect(state(c, 'c3').messages.length, 2);
      expect(await t.reach(all.first.id), isTrue);
      expect([for (final m in state(c, 'c3').messages) m.id], [for (final m in all) m.id], reason: 'each once, in their order');
      expect(await t.reach('no-such-message'), isFalse);
    });
  });
}

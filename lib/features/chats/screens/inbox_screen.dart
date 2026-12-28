import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/session_controller.dart' show myStaffIdProvider;
import '../../../core/errors/app_error.dart';
import '../../../core/live/live_stream.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../bot_cards/widgets/decisions_strip.dart';
import '../../onboarding/widgets/setup_strip.dart';
import '../../past_chats/state/past_chats_state.dart' show pastCountProvider, pastMatchesProvider;
import '../../past_chats/widgets/history_in_inbox.dart';
import '../modals/chat_modals.dart';
import '../state/chats_state.dart';
import '../state/customer_rail_state.dart';
import '../widgets/inbox_row.dart';
import 'thread_screen.dart';

/// The conversations inbox: search, filter chips and the list, with loading, empty, error and offline states.
///
/// On a computer it is the conversations workspace: the list, the open conversation beside it ([selectedId], from the
/// address `/chats/<id>`), with the customer's projects and money inside the conversation's own card.
class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key, this.selectedId});

  /// The conversation open beside the list on a computer; null shows a prompt to pick one.
  final String? selectedId;
  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  /// Where the list was scrolled to. On a computer opening a conversation moves to another copy of this screen (the
  /// page of `/chats/<id>`), which starts where the last one was, so the list does not jump to the top under the click.
  static double _lastOffset = 0;

  final _search = TextEditingController();
  late final _scroll = ScrollController(initialScrollOffset: _lastOffset)..addListener(_remember);

  void _remember() => _lastOffset = _scroll.offset;

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  bool get _desktop => MediaQuery.sizeOf(context).width >= Breakpoints.desktop;

  /// A phone opens the conversation as a page; a computer opens it beside the list, in place of the one open now.
  void _open(String id) => _desktop ? context.go('/chats/$id') : context.push('/chats/$id');

  Future<void> _newConversation() async {
    final id = await showNewConversationSheet(context);
    if (id != null && mounted) context.go('/chats/$id');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final chats = ref.watch(chatListProvider);
    final visible = ref.watch(visibleChatsProvider);
    final filter = ref.watch(chatFilterProvider);
    final query = ref.watch(chatQueryProvider);
    final withCards = ref.watch(chatsWithCardsProvider);
    final offline = chats.value?.offline ?? false;
    // The live stream is down for a few seconds: what is shown may be behind.
    final reconnecting = ref.watch(liveDownProvider);
    // The history is searched too, from the list of everyone and from the archive.
    final past = (filter == ChatFilter.all || filter == ChatFilter.archive) && query.trim().isNotEmpty ? ref.watch(pastMatchesProvider).value : null;
    final found = past != null && past.chats.isNotEmpty ? past : null;
    // What stands above the conversations: decisions that wait, and in the archive the way to the history.
    final top = Column(children: [const DecisionsStrip(), if (filter == ChatFilter.archive && query.trim().isEmpty) const HistoryEntryRow()]);
    final noticeText = offline ? 'אין חיבור. מציגים שיחות שמורות.' : null;
    final now = DateTime.now();

    // A failed load is tried again by itself for about a minute. A computer says so meanwhile, with the button; the list
    // takes its place as soon as one try succeeds.
    final failed = _desktop && chats.hasError;
    Widget body;
    if (chats.isLoading && chats.value == null && !failed) {
      body = const AppLoading();
    } else if (chats.hasError && chats.value == null) {
      final network =
          chats.error is AppError &&
          (chats.error as AppError).code == AppError.network.code;
      body = Center(
        child: AppEmptyState(
          icon: AppIcons.alertCircle,
          title: 'לא הצלחנו לטעון את השיחות',
          description: network
              ? 'אין חיבור לשרת. בדקו את החיבור ונסו שוב.'
              : 'יש בעיה בחיבור לשרת. נסו שוב.',
          tells: network,
          actionLabel: 'ניסיון חוזר',
          onAction: ref.read(chatListProvider.notifier).retry,
        ),
      );
    } else if (visible!.isEmpty && found != null) {
      body = ListView(children: [PastMatches(page: found)]);
    } else if (visible.isEmpty) {
      final searching = query.trim().isNotEmpty;
      // The decisions strip stays above an empty list: nothing to read can still mean something to decide.
      body = Column(
        children: [
          top,
          Expanded(
            child: Center(
              child: searching
                  ? const AppEmptyState(
                      icon: AppIcons.search,
                      title: 'לא נמצאו תוצאות',
                      description: 'נסו חיפוש אחר או בדקו את האיות.',
                    )
                  : AppEmptyState(
                      icon: AppIcons.chat,
                      title: switch (filter) {
                        ChatFilter.all => 'אין שיחות כאן',
                        ChatFilter.archive => (ref.watch(pastCountProvider).value ?? 0) > 0 ? 'אין שיחות אחרות בארכיון' : 'הארכיון ריק',
                        _ => 'אין שיחות במסנן הזה',
                      },
                      description: switch (filter) {
                        ChatFilter.all => 'כשלקוחות יכתבו בוואטסאפ, השיחות יופיעו כאן.',
                        ChatFilter.archive => 'העבירו לכאן שיחות שסיימתם איתן. הודעה חדשה מחזירה שיחה לרשימה.',
                        _ => 'נסו מסנן אחר.',
                      },
                      actionLabel: filter == ChatFilter.all ? null : 'הצגת הכל',
                      onAction: filter == ChatFilter.all
                          ? null
                          : () => ref
                                .read(chatFilterProvider.notifier)
                                .set(ChatFilter.all),
                    ),
            ),
          ),
        ],
      );
    } else {
      final me = ref.watch(myStaffIdProvider);
      final pinned = visible.where((c) => c.pinnedFor(me) && !c.putAway).length;
      body = AppRefresh(
        onRefresh: ref.read(chatListProvider.notifier).refresh,
        child: PullGroup(
          child: ListView.builder(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            // The decisions strip is the first item, so it scrolls away with the conversations.
            itemCount: visible.length + (found == null ? 1 : 2),
            // A row keeps what it is in the middle of when its place in the list changes.
            findChildIndexCallback: (key) {
              final i = visible.indexWhere((c) => key == ValueKey(c.id));
              return i < 0 ? null : i + 1;
            },
            itemBuilder: (_, i) {
              if (i == 0) return top;
              if (i > visible.length) return PastMatches(page: found!);
              final chat = visible[i - 1];
              return ListGlide(
                key: ValueKey(chat.id),
                index: i,
                list: (filter, query, Object.hashAllUnordered([for (final c in visible) c.id])),
                child: InboxRow(
                  chat: chat,
                  now: now,
                  cardWaiting: hasCard(withCards, chat),
                  selected: chat.id == widget.selectedId,
                  closesGroup: i == pinned && i < visible.length,
                  searching: query.trim().isNotEmpty,
                  onOpen: () => _open(chat.id),
                ),
              );
            },
          ),
        ),
      );
    }

    final sync = AppSyncStrip(
                    syncing: reconnecting,
                    label: 'מתחבר… שיחות חדשות יופיעו כשהחיבור יחזור.',
                    doneLabel: 'מחובר, השיחות מעודכנות',
                  );
    final notice = noticeText != null
                ? Container(
                    width: double.infinity,
                    color: c.bgWarningSubtle,
                    padding: const EdgeInsets.symmetric(
                      horizontal: Space.lg,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        AppGlyphIcon(
                          AppIcons.alertCircle,
                          size: 18,
                          color: c.textWarning,
                        ),
                        const SizedBox(width: Space.md),
                        Text(
                          noticeText,
                          style: AppText.labelMedium.copyWith(
                            color: c.textWarning,
                          ),
                        ),
                      ],
                    ),
                  )
                : sync;

    Widget list(BuildContext context) => Scaffold(
      backgroundColor: context.ground,
      body: Column(
        children: [
          AppTopBar(
            title: 'שיחות',
            notice: context.onDesk ? null : notice,
            below: context.onDesk && noticeText != null ? AppBanner(message: noticeText, tone: FeedbackTone.warning) : null,
            index: filter.index,
            onChanged: (i) =>
                ref.read(chatFilterProvider.notifier).set(ChatFilter.values[i]),
            tabs: [for (final f in ChatFilter.values) AppTabData(f.label)],
            search: TopBarSearch(
              hint: 'חיפוש לקוחות',
              controller: _search,
              onChanged: ref.read(chatQueryProvider.notifier).set,
            ),
            actions: [
              AppIconButton(
                icon: AppIcons.plus,
                onPressed: _newConversation,
                semanticLabel: 'שיחה חדשה',
              ),
            ],
          ),
          if (context.onDesk && noticeText == null) sync,
          // Under the bar, not in it: the setup is about the studio, not this page.
          StudioSetupStrip(padding: context.onDesk ? const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.sm) : EdgeInsets.zero),
          Expanded(child: UnderTopBar(child: body)),
        ],
      ),
    );
    if (!_desktop) return list(context);
    final id = widget.selectedId;
    final rail = RailPlace.of(context, openIn: ref.watch(customerRailProvider), chatId: id);
    return Scaffold(
      backgroundColor: context.ground,
      body: DeskPage(
        child: DeskPair(
          // With the projects standing beside the conversation, the list gives it room.
          listWidth: rail == RailPlace.beside ? 340 : null,
          list: Builder(builder: list),
          detail: id == null
              ? const DeskNothingOpen(icon: AppIcons.chat, text: 'בחרו שיחה', description: 'השיחה תיפתח כאן, ולידה הפרויקטים והכסף של הלקוח.')
              : ThreadScreen(key: ValueKey(id), chatId: id, embedded: true),
        ),
      ),
    );
  }
}

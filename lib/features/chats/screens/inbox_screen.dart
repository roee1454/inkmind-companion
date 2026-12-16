import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/live/live_stream.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../bot_cards/widgets/decisions_strip.dart';
import '../../onboarding/widgets/setup_banner.dart';
import '../modals/chat_modals.dart';
import '../state/chats_state.dart';
import '../widgets/chat_widgets.dart';

/// The conversations inbox: search, filter chips and the list, with loading, empty, error and offline states.
class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});
  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _newConversation() async {
    final id = await showNewConversationSheet(context);
    if (id != null && mounted) context.go('/chats/$id');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final list = ref.watch(chatListProvider);
    final visible = ref.watch(visibleChatsProvider);
    final filter = ref.watch(chatFilterProvider);
    final query = ref.watch(chatQueryProvider);
    final withCards = ref.watch(chatsWithCardsProvider);
    final offline = list.value?.offline ?? false;
    // The live stream is down for a few seconds: what is shown may be behind.
    final reconnecting = ref.watch(liveDownProvider);
    final noticeText = offline
        ? 'אין חיבור. מציגים שיחות שמורות.'
        : reconnecting
        ? 'מתחבר… שיחות חדשות יופיעו כשהחיבור יחזור.'
        : null;
    final now = DateTime.now();

    Widget body;
    if (list.isLoading && list.value == null) {
      body = ListView(
        physics: const NeverScrollableScrollPhysics(),
        children: [for (var i = 0; i < 7; i++) const ListRowSkeleton()],
      );
    } else if (list.hasError && list.value == null) {
      final network =
          list.error is AppError &&
          (list.error as AppError).code == AppError.network.code;
      body = Center(
        child: AppEmptyState(
          icon: AppIcons.alertCircle,
          title: 'לא הצלחנו לטעון את השיחות',
          description: network
              ? 'אין חיבור לשרת. בדקו את החיבור ונסו שוב.'
              : 'יש בעיה בחיבור לשרת. נסו שוב.',
          actionLabel: 'ניסיון חוזר',
          onAction: ref.read(chatListProvider.notifier).retry,
        ),
      );
    } else if (visible!.isEmpty) {
      final searching = query.trim().isNotEmpty;
      // The decisions strip stays above an empty list: nothing to read can still mean something to decide.
      body = Column(
        children: [
          const DecisionsStrip(),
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
                      title: filter == ChatFilter.all
                          ? 'אין שיחות כאן'
                          : 'אין שיחות במסנן הזה',
                      description: filter == ChatFilter.all
                          ? 'כשלקוחות יכתבו בוואטסאפ, השיחות יופיעו כאן.'
                          : 'נסו מסנן אחר.',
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
      body = RefreshIndicator(
        onRefresh: ref.read(chatListProvider.notifier).refresh,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          // The decisions strip is the first item, so it scrolls away with the conversations.
          itemCount: visible.length + 1,
          itemBuilder: (_, i) => i == 0
              ? const DecisionsStrip()
              : ChatRow(
                  chat: visible[i - 1],
                  now: now,
                  cardWaiting: hasCard(withCards, visible[i - 1]),
                  onTap: () => context.push('/chats/${visible[i - 1].id}'),
                ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: c.bgCanvas,
      body: Column(
        children: [
          AppTopBar(
            title: 'שיחות',
            notice: noticeText != null
                ? Container(
                    width: double.infinity,
                    color: c.bgWarningSubtle,
                    padding: const EdgeInsets.symmetric(
                      horizontal: Space.lg,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Icon(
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
                : null,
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
              const SetupChip(),
              AppIconButton(
                icon: AppIcons.plus,
                onPressed: _newConversation,
                semanticLabel: 'שיחה חדשה',
              ),
            ],
          ),
          Expanded(child: UnderTopBar(child: body)),
        ],
      ),
    );
  }
}

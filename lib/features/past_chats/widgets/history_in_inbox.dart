import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/route_guard.dart' show Paths;
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../chats/state/chats_state.dart' show chatQueryProvider;
import '../data/past_chat_models.dart';
import '../logic/past_words.dart';
import '../state/past_chats_state.dart';
import 'past_chat_row.dart';

// What the inbox shows of the history archive: the way in, at the top of its own archive, and what a search finds there.

void _go(BuildContext context, String path) => AppMotion.isWide(context) ? context.go(path) : context.push(path);

/// Opens the history, above what staff put away by themselves. Not there while there is no history.
class HistoryEntryRow extends ConsumerWidget {
  const HistoryEntryRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(pastCountProvider).value ?? 0;
    if (count == 0) return const SizedBox.shrink();
    final c = context.colors;
    return AppListRow(
      leading: Container(
        width: AvatarSize.medium.dimension,
        height: AvatarSize.medium.dimension,
        decoration: BoxDecoration(color: c.bgAccentSubtle, shape: BoxShape.circle),
        child: AppGlyphIcon(AppIcons.archive, size: 24, color: c.textBrand),
      ),
      title: 'היסטוריה',
      subtitle: '${chatsCount(count)} מוואטסאפ, מלפני INKMIND',
      showChevron: true,
      closesGroup: true,
      onTap: () => _go(context, Paths.history),
    );
  }
}

/// Under what a search of the inbox found: the first few it finds in the history, and the way to all of them.
class PastMatches extends ConsumerWidget {
  const PastMatches({super.key, required this.page});

  final PastChatsPage page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final more = page.total > page.chats.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, Space.xs),
          child: SectionHeader(
            title: 'בהיסטוריה',
            actionLabel: more ? 'כל ה־${formatAmount(page.total)}' : null,
            onAction: !more
                ? null
                : () {
                    ref.read(pastQueryProvider.notifier).set(ref.read(chatQueryProvider));
                    _go(context, Paths.history);
                  },
          ),
        ),
        for (final chat in page.chats)
          PastChatRow(chat: chat, now: now, showDivider: chat != page.chats.last, onTap: () => _go(context, '${Paths.history}/${chat.id}')),
      ],
    );
  }
}

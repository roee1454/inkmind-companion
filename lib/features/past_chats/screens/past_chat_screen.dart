import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/platform/url_opener.dart';
import '../../../core/routing/back_navigation.dart';
import '../../../core/routing/route_guard.dart' show Paths;
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../customers/logic/customer_format.dart' show phoneDisplay;
import '../../settings/state/settings_state.dart' show settingsViewerProvider;
import '../data/past_chat_models.dart';
import '../data/past_chats_repository.dart';
import '../logic/past_words.dart';
import '../modals/resume_sheet.dart';
import '../state/past_chats_state.dart';
import '../widgets/action_foot.dart';
import '../widgets/past_bubbles.dart';

/// A chat of the history: what was written, to read, and the one thing to do with it, which is to write to them again.
class PastChatScreen extends ConsumerWidget {
  const PastChatScreen({super.key, required this.id, this.embedded = false});

  final String id;

  /// Beside the list on a computer, which is the way back.
  final bool embedded;

  Future<void> _resume(BuildContext context, PastChat chat) async {
    final conversation = await showResumeSheet(context, chat);
    if (conversation != null && context.mounted) context.go('${Paths.chats}/$conversation');
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, PastChat chat) async {
    final sure = await showAppDialog(
      context,
      title: 'למחוק את השיחה מההיסטוריה?',
      body: 'השיחה עם ${chat.title} תימחק מהאפליקציה לכל הצוות. בוואטסאפ היא נשארת כמו שהיא.',
      confirmLabel: 'מחיקת השיחה',
      cancelLabel: 'ביטול',
      destructive: true,
    );
    if (sure != true || !context.mounted) return;
    final app = ProviderScope.containerOf(context, listen: false);
    try {
      await app.read(pastChatsRepositoryProvider).remove(id);
    } on AppError catch (e) {
      if (context.mounted) AppToast.show(context, e.message, tone: FeedbackTone.danger);
      return;
    }
    app
      ..invalidate(pastChatsProvider)
      ..invalidate(pastCountProvider);
    if (!context.mounted) return;
    AppToast.show(context, 'השיחה נמחקה מההיסטוריה');
    embedded ? context.go(Paths.history) : goBack(context, fallback: Paths.history);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final thread = ref.watch(pastThreadProvider(id));
    final t = thread.value;
    // The customer may write while this is open.
    final conversation = ref.watch(joinedPastChatsProvider.select((m) => m[id])) ?? t?.chat.conversationId;
    final error = thread.error;
    return Scaffold(
      backgroundColor: context.ground,
      body: Column(
        children: [
          AppTopBar(
            tabs: [AppTabData(t?.chat.title ?? '')],
            index: 0,
            onChanged: (_) {},
            subtitle: t == null || t.chat.anyName == null ? null : phoneDisplay(t.chat.phone),
            onBack: embedded ? null : () => goBack(context, fallback: Paths.history),
            actions: [if (t != null) _menu(context, ref, t.chat)],
          ),
          Expanded(
            child: UnderTopBar(
              child: t != null
                  ? _Messages(thread: t, onTop: ref.read(pastThreadProvider(id).notifier).loadOlder)
                  : error == null
                  ? const AppLoading()
                  : Center(
                      child: AppEmptyState(
                        icon: AppIcons.alertCircle,
                        title: 'לא הצלחנו לפתוח את השיחה',
                        description: error is AppError ? error.message : 'נסו שוב.',
                        tells: true,
                        actionLabel: 'ניסיון חוזר',
                        onAction: () => ref.invalidate(pastThreadProvider(id)),
                      ),
                    ),
            ),
          ),
          if (t != null)
            conversation == null
                ? ActionFoot(
                    note: 'שולחים תבנית, והשיחה עוברת למסך השיחות.',
                    label: 'חידוש השיחה',
                    onPressed: (_) => _resume(context, t.chat),
                  )
                : ActionFoot(
                    note: 'השיחה הזאת כבר במסך השיחות.',
                    label: 'פתיחת השיחה',
                    onPressed: (_) => context.go('${Paths.chats}/$conversation'),
                  ),
        ],
      ),
    );
  }

  Widget _menu(BuildContext context, WidgetRef ref, PastChat chat) => AppMenuButton(
    entries: [
      AppMenuEntry(
        label: 'פתיחה בוואטסאפ',
        icon: AppIcons.link,
        onSelected: () => ref.read(urlOpenerProvider).open(Uri.parse('https://wa.me/${chat.phone.replaceAll(RegExp(r'\D'), '')}')),
      ),
      AppMenuEntry(label: 'העתקת הטלפון', icon: AppIcons.copy, onSelected: () => copyText(context, phoneDisplay(chat.phone), done: 'הטלפון הועתק')),
      if (ref.watch(settingsViewerProvider).isAdmin)
        AppMenuEntry(label: 'מחיקה מההיסטוריה', icon: AppIcons.trash, danger: true, onSelected: () => _remove(context, ref, chat)),
    ],
    builder: (_, toggle) => AppIconButton(icon: AppIcons.moreVertical, onPressed: toggle, semanticLabel: 'עוד פעולות'),
  );
}

/// The newest at the bottom, and older ones as one reads up.
class _Messages extends StatelessWidget {
  const _Messages({required this.thread, required this.onTop});

  final PastThread thread;
  final VoidCallback onTop;

  @override
  Widget build(BuildContext context) {
    final entries = [
      if (thread.loadingOlder)
        const Padding(
          key: ValueKey('loading-older'),
          padding: EdgeInsets.all(Space.md),
          child: Center(child: AppSpinner(size: SpinnerSize.small)),
        ),
      if (!thread.hasMore) MessagesStart(count: thread.chat.messageCount),
      ...pastBubbles(thread.messages, DateTime.now()),
    ];
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.pixels >= n.metrics.maxScrollExtent - 80 && thread.hasMore) onTop();
        return false;
      },
      child: ListView(
        reverse: true,
        padding: EdgeInsets.symmetric(horizontal: context.onDesk ? 24 : Space.lg, vertical: context.onDesk ? Space.lg : Space.md),
        children: entries.reversed.toList(),
      ),
    );
  }
}

/// Above the first message: where all of this came from.
class MessagesStart extends StatelessWidget {
  const MessagesStart({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Space.md),
    child: Text(
      'השיחה מוואטסאפ, ${messagesCount(count)}',
      textAlign: TextAlign.center,
      style: context.under.copyWith(color: context.colors.textSecondary),
    ),
  );
}

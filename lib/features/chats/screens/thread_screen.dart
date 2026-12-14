import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/session.dart';
import '../../../core/auth/session_controller.dart';
import '../../../core/routing/back_navigation.dart';
import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/chat_models.dart';
import '../logic/chat_format.dart';
import '../logic/thread_view.dart';
import '../modals/chat_modals.dart';
import '../state/bot_draft_state.dart';
import '../state/thread_state.dart';
import '../widgets/bot_draft_bar.dart';
import '../widgets/chat_widgets.dart';

/// One conversation: header, messages, the "what needs you" card and the composer.
class ThreadScreen extends ConsumerWidget {
  const ThreadScreen({super.key, required this.chatId});
  final String chatId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final async = ref.watch(threadProvider(chatId));
    ref.listen(threadProvider(chatId), (prev, next) {
      final before = prev?.value?.messages.where((m) => m.failed).length ?? 0;
      final after = next.value?.messages.where((m) => m.failed).length ?? 0;
      if (after > before) {
        final failed = next.value!.messages.lastWhere((m) => m.failed);
        AppToast.show(
          context,
          'ההודעה לא נשלחה',
          tone: FeedbackTone.danger,
          actionLabel: 'נסו שוב',
          onAction: () =>
              ref.read(threadProvider(chatId).notifier).retry(failed),
        );
      }
    });

    return Scaffold(
      backgroundColor: c.bgCanvas,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: async.when(
              loading: () => const Center(child: AppSpinner()),
              error: (e, _) => Column(
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Padding(
                      padding: const EdgeInsets.all(Space.sm),
                      child: AppIconButton(
                        icon: AppIcons.forward(context),
                        onPressed: () => goBack(context, fallback: Paths.chats),
                        semanticLabel: 'חזרה',
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: AppEmptyState(
                        icon: AppIcons.alertCircle,
                        title: 'לא הצלחנו לפתוח את השיחה',
                        description: 'בדקו את החיבור ונסו שוב.',
                        actionLabel: 'ניסיון חוזר',
                        onAction: () => ref.invalidate(threadProvider(chatId)),
                      ),
                    ),
                  ),
                ],
              ),
              data: (s) => _Body(chatId: chatId, state: s),
            ),
          ),
        ),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.chatId, required this.state});
  final String chatId;
  final ThreadState state;

  Future<void> _onAction(
    BuildContext context,
    WidgetRef ref,
    PanelAction a,
  ) async {
    final t = ref.read(threadProvider(chatId).notifier);
    final appt = state.appointment;
    void toast(String m, {FeedbackTone tone = FeedbackTone.neutral}) =>
        AppToast.show(context, m, tone: tone);
    Future<void> runWith(Future<void> Function(dynamic) f, String ok) async {
      final err = await t.run((r) => f(r));
      if (context.mounted)
        toast(
          err ?? ok,
          tone: err == null ? FeedbackTone.success : FeedbackTone.danger,
        );
    }

    switch (a) {
      case PanelAction.sendPriceQuote:
      case PanelAction.sendSketchApproval:
        if (appt == null)
          return toast('אין תור פעיל לשיחה הזאת', tone: FeedbackTone.warning);
        await showPriceQuoteSheet(
          context,
          chatId: chatId,
          appointment: appt,
          sketch: a == PanelAction.sendSketchApproval,
        );
      case PanelAction.reviewReceipt:
        if (appt == null) return;
        await showReceiptSheet(context, chatId: chatId, appointment: appt);
      case PanelAction.confirmDeposit:
        await confirmDepositWithoutReceipt(context, ref, chatId: chatId);
      case PanelAction.requestClearReceipt:
        await runWith(
          (r) => r.rejectReceipt(chatId),
          'נשלחה ללקוח בקשה לצילום ברור',
        );
      case PanelAction.confirmCancellation:
        await confirmCancelAppointment(
          context,
          ref,
          chatId: chatId,
          appointmentId: appt?.id,
        );
      case PanelAction.chooseOtherSlot:
        await resolveSlotConflict(
          context,
          ref,
          chatId: chatId,
          appointmentId: appt?.id,
        );
      case PanelAction.chooseOtherTemplate:
        await showSendTemplateSheet(
          context,
          chatId: chatId,
          customerName: state.chat.customerName,
        );
      case PanelAction.takeOver:
      case PanelAction.talkToCustomer:
      case PanelAction.reviewChat:
        final err = await t.takeOver();
        if (context.mounted && err != null)
          toast(err, tone: FeedbackTone.danger);
      case PanelAction.retryBot:
        await runWith(
          (r) => r.resume(chatId, answerNow: true),
          'הבוט מנסה שוב',
        );
      case PanelAction.openSettings:
        context.push('/settings');
      case PanelAction.checkConnection:
        await t.refresh();
        if (context.mounted) toast('החיבור נבדק');
      case PanelAction.scheduleTattoo:
        context.push('/calendar');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final session = ref.watch(sessionProvider);
    final admin = session is SignedIn && session.staff.isAdmin;
    final view = deriveThreadView(
      chat: state.chat,
      appointment: state.appointment,
      messages: state.messages,
      now: now,
      problems: state.problems,
    );
    final t = ref.read(threadProvider(chatId).notifier);
    final draft = ref.watch(botDraftProvider(chatId)).value;

    return Column(
      children: [
        ThreadHeader(
          chat: state.chat,
          statusLabel: view.statusLabel,
          tone: view.tone,
          onBack: () => goBack(context, fallback: Paths.chats),
          onMore: () =>
              showThreadOverflow(context, ref, thread: state, admin: admin),
        ),
        if (view.banner != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, 0),
            child: AppBanner(message: view.banner!, tone: view.bannerTone),
          ),
        Expanded(
          child: _Messages(
            state: state,
            now: now,
            typing: view.typing,
            onRetry: t.retry,
            onTop: t.loadOlder,
          ),
        ),
        if (draft != null)
          BotDraftBar(
            key: ValueKey(draft.turnId),
            chatId: chatId,
            draft: draft,
            notify: (m, tone) => AppToast.show(context, m, tone: tone),
          ),
        if (view.panel != null)
          ActionPanel(
            panel: view.panel!,
            danger: state.chat.needsStaff || state.problems.whatsappDown,
            busy: state.busy,
            onAction: (a) => _onAction(context, ref, a),
            onShowReason: (r) => showStaffReasonSheet(context, r),
          ),
        switch (view.footer) {
          ThreadFooter.botActive => TakeoverBar.botActive(
            onTakeover: () async {
              final err = await t.takeOver();
              if (context.mounted && err != null)
                AppToast.show(context, err, tone: FeedbackTone.danger);
            },
          ),
          ThreadFooter.composer => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TakeoverBar.youReply(
                onReturnToBot: () =>
                    showResumeBotSheet(context, chat: state.chat),
              ),
              ComposerBar(
                onSend: t.send,
                hint: view.footerHint,
                onAttach: () => AppToast.show(
                  context,
                  'שליחת קבצים תתווסף בהמשך',
                  tone: FeedbackTone.neutral,
                ),
              ),
            ],
          ),
          ThreadFooter.disabled => ComposerBar(
            onSend: (_) {},
            hint: view.footerHint,
            enabled: false,
          ),
        },
      ],
    );
  }
}

/// The messages with a date separator per day, newest at the bottom; scrolling up loads older ones.
class _Messages extends StatelessWidget {
  const _Messages({
    required this.state,
    required this.now,
    required this.typing,
    required this.onRetry,
    required this.onTop,
  });
  final ThreadState state;
  final DateTime now;
  final MessageSender? typing;
  final ValueChanged<ChatMessage> onRetry;
  final VoidCallback onTop;

  @override
  Widget build(BuildContext context) {
    final entries = <Widget>[];
    DateTime? lastDay;
    for (final m in state.messages) {
      final local = m.timestamp.toLocal();
      final day = DateTime(local.year, local.month, local.day);
      if (lastDay != day) {
        entries.add(
          Padding(
            padding: const EdgeInsets.only(top: Space.md, bottom: Space.xs),
            child: DaySeparator(dayLabel(m.timestamp, now)),
          ),
        );
        lastDay = day;
      }
      entries.add(
        Padding(
          padding: const EdgeInsets.only(top: Space.sm),
          child: ChatBubble(message: m, onRetry: () => onRetry(m)),
        ),
      );
    }
    if (typing != null)
      entries.add(
        Padding(
          padding: const EdgeInsets.only(top: Space.sm),
          child: TypingIndicator(sender: typing!),
        ),
      );
    if (state.loadingOlder)
      entries.add(
        const Padding(
          padding: EdgeInsets.all(Space.md),
          child: Center(child: AppSpinner(size: SpinnerSize.small)),
        ),
      );

    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.pixels >= n.metrics.maxScrollExtent - 80 && state.hasMore)
          onTop();
        return false;
      },
      child: ListView(
        reverse: true,
        padding: const EdgeInsets.symmetric(
          horizontal: Space.lg,
          vertical: Space.md,
        ),
        children: entries.reversed.toList(),
      ),
    );
  }
}

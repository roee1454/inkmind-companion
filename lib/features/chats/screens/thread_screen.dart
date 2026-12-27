import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/back_navigation.dart';
import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../bot_cards/widgets/thread_bot_cards.dart';
import '../../customers/widgets/blacklist_widgets.dart';
import '../../parked_questions/data/parked_question_models.dart';
import '../../parked_questions/state/parked_questions_state.dart';
import '../../parked_questions/widgets/parked_questions_bar.dart';
import '../data/chat_models.dart';
import '../logic/chat_format.dart';
import '../logic/album_groups.dart';
import '../logic/thread_view.dart';
import '../modals/chat_modals.dart';
import '../state/bot_draft_state.dart';
import '../state/chats_state.dart';
import '../state/thread_state.dart';
import '../widgets/bot_draft_bar.dart';
import '../widgets/chat_widgets.dart';
import '../widgets/media_viewer.dart';
import '../widgets/thread_composer.dart';
import '../widgets/thread_desk.dart';
import '../widgets/thread_message.dart';

/// One conversation: header, messages, the "what needs you" card and the composer.
class ThreadScreen extends ConsumerWidget {
  const ThreadScreen({super.key, required this.chatId, this.embedded = false});
  final String chatId;

  /// Beside the inbox on a computer: fills its column and has no back.
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(threadProvider(chatId));
    // A conversation opens from the list, so when the list does not load it never gets to fail by itself.
    final listFailed = context.onDesk && ref.watch(chatListProvider.select((l) => l.hasError && !l.hasValue));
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

    final failed = Column(
      children: [
        if (!embedded) Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsets.all(Space.sm),
            child: AppBackButton(onPressed: () => goBack(context, fallback: Paths.chats)),
          ),
        ),
        Expanded(
          child: Center(
            child: AppEmptyState(
              icon: AppIcons.alertCircle,
              title: 'לא הצלחנו לפתוח את השיחה',
              description: 'בדקו את החיבור ונסו שוב.',
              actionLabel: 'ניסיון חוזר',
              onAction: () {
                if (listFailed) ref.invalidate(chatListProvider);
                ref.invalidate(threadProvider(chatId));
              },
            ),
          ),
        ),
      ],
    );
    return Scaffold(
      backgroundColor: context.ground,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: embedded ? double.infinity : 760),
            child: async.when(
              // A failed load is tried again by itself for about a minute; a computer says so meanwhile.
              loading: () => switch (context.onDesk) {
                true when async.hasError || listFailed => failed,
                true => const AppLoading(),
                // The way back is there from the start.
                _ => Column(
                  children: [
                    if (!embedded)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: 10),
                          child: AppBackButton(onPressed: () => goBack(context, fallback: Paths.chats)),
                        ),
                      ),
                    const Expanded(child: HeaderShadow(child: AppLoading())),
                  ],
                ),
              },
              error: (_, _) => failed,
              data: (s) => _Body(chatId: chatId, state: s, embedded: embedded),
            ),
          ),
        ),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.chatId, required this.state, required this.embedded});
  final String chatId;
  final ThreadState state;
  final bool embedded;

  Future<void> _onAction(
    BuildContext context,
    WidgetRef ref,
    PanelAction a,
  ) async {
    final t = ref.read(threadProvider(chatId).notifier);
    void toast(String m, {FeedbackTone tone = FeedbackTone.neutral}) =>
        AppToast.show(context, m, tone: tone);
    Future<void> runWith(Future<String?> Function() f, String ok) async {
      final err = await f();
      if (context.mounted) {
        toast(
          err ?? ok,
          tone: err == null ? FeedbackTone.success : FeedbackTone.danger,
        );
      }
    }

    switch (a) {
      case PanelAction.endPause:
        await runWith(() => t.resume(answerNow: true), 'השיחה חזרה לבוט');
      case PanelAction.block:
        await confirmBlockCustomer(context, chatId: chatId);
      case PanelAction.unblock:
        await unblockCustomer(context, chatId: chatId);
      case PanelAction.chooseOtherTemplate:
        await showSendTemplateSheet(
          context,
          chatId: chatId,
          customerName: state.chat.customerName,
          language: state.chat.language,
        );
      case PanelAction.takeOver:
      case PanelAction.talkToCustomer:
      case PanelAction.reviewChat:
        final err = await t.takeOver();
        if (context.mounted && err != null) {
          toast(err, tone: FeedbackTone.danger);
        }
      case PanelAction.retryBot:
        await runWith(() => t.resume(answerNow: true), 'הבוט מנסה שוב');
      case PanelAction.openSettings:
        context.push('/settings');
      case PanelAction.checkConnection:
        await t.refresh();
        if (context.mounted) toast('החיבור נבדק');
      case PanelAction.scheduleTattoo:
        context.push('/calendar');
    }
  }

  Widget _draft(BuildContext context, BotDraft draft) => BotDraftBar(
    key: ValueKey(draft.turnId),
    chatId: chatId,
    draft: draft,
    notify: (m, tone) => AppToast.show(context, m, tone: tone),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final view = deriveThreadView(
      chat: state.chat,
      messages: state.messages,
      now: now,
      problems: state.problems,
    );
    final t = ref.read(threadProvider(chatId).notifier);
    final draft = ref.watch(botDraftProvider(chatId)).value;
    final questions = ref.watch(conversationQuestionsProvider(chatId)).value ?? const <ParkedQuestion>[];
    final waiting = ref.watch(openQuestionsOfProvider(chatId));
    // Kept while the thread is open: the composer that shows it may only be on its way.
    ref.listen(answeringProvider(chatId), (_, _) {});
    final messages = _Messages(
      state: state,
      now: now,
      typing: view.typing,
      footer: view.footer,
      questions: questions,
      onRetry: t.retry,
      onTop: t.loadOlder,
      onReach: t.reach,
      onOpenImage: (m) => openThreadPictures(context, ref, messages: state.messages, message: m),
      onOpenLink: (url) => openMediaLink(ref, url),
      draft: context.onDesk && draft != null ? _draft(context, draft) : null,
    );
    if (context.onDesk) {
      return ThreadDesk(state: state, view: view, messages: messages, hasDraft: draft != null, onAction: (a) => _onAction(context, ref, a));
    }

    // What falls from a message lands on the composer.
    return InkStage(
      child: Column(
        children: [
          ThreadHeader(
            chat: state.chat,
            statusLabel: view.statusLabel,
            tone: view.tone,
            onBack: embedded ? null : () => goBack(context, fallback: Paths.chats),
            onMore: () =>
                showThreadOverflow(context, ref, thread: state),
          ),
          Expanded(
            child: HeaderShadow(
              child: Column(
                children: [
                  if (view.banner != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, 0),
                      child: AppBanner(message: view.banner!, tone: view.bannerTone),
                    ),
                  // Before the first line is read: who is writing.
                  BlacklistNotice(
                    customerId: state.chat.customerId,
                    customerName: state.chat.customerName,
                    flagged: state.chat.customerBlacklisted,
                    padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, 0),
                  ),
                  Expanded(child: messages),
                ],
              ),
            ),
          ),
          ParkedQuestionsBar(conversationId: chatId, onSent: t.received),
          ThreadBotCards(conversationId: chatId, customerId: state.chat.customerId),
          if (draft != null) _draft(context, draft),
          // On a phone the header says until when the bot is paused, and the line over the field gives the way back to it.
          if (view.panel != null && !(context.onPhone && state.chat.control == ChatControl.paused && view.footer == ThreadFooter.composer))
            ActionPanel(
              panel: view.panel!,
              danger: state.chat.needsStaff || state.problems.whatsappDown,
              busy: state.busy,
              onAction: (a) => _onAction(context, ref, a),
              onShowReason: (r) => showStaffReasonSheet(context, r),
            ),
          InkFloor(
            child: switch (view.footer) {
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
                  ThreadComposer(chatId: chatId, hint: view.footerHint, question: waiting.firstOrNull),
                ],
              ),
              ThreadFooter.composerOnly => ThreadComposer(chatId: chatId, hint: view.footerHint, question: waiting.firstOrNull),
              ThreadFooter.disabled => ComposerBar(
                onSend: (_) {},
                hint: view.footerHint,
                enabled: false,
              ),
            },
          ),
        ],
      ),
    );
  }
}

/// The messages with a date separator per day, newest at the bottom; scrolling up loads older ones.
/// While someone reads further up, a new message neither moves what they read nor goes unnoticed: the list
/// keeps its place and a "new messages" button takes them down.
class _Messages extends StatefulWidget {
  const _Messages({
    required this.state,
    required this.now,
    required this.typing,
    required this.footer,
    this.questions = const [],
    required this.onRetry,
    required this.onTop,
    required this.onReach,
    required this.onOpenImage,
    required this.onOpenLink,
    this.draft,
  });
  final ThreadState state;
  final DateTime now;
  final MessageSender? typing;
  final ThreadFooter footer;

  /// The conversation's parked questions: the message that asked one and the staff message that answered it say so.
  final List<ParkedQuestion> questions;
  final ValueChanged<ChatMessage> onRetry;
  final VoidCallback onTop;

  /// Loads back to a message; false when it is not there any more.
  final Future<bool> Function(String messageId) onReach;
  final ValueChanged<ChatMessage> onOpenImage;
  final ValueChanged<String> onOpenLink;

  /// On a computer: the bot's draft, after the last message.
  final Widget? draft;

  @override
  State<_Messages> createState() => _MessagesState();
}

class _MessagesState extends State<_Messages> {
  /// Further up than this from the newest message counts as reading back.
  static const _awayFromBottom = 120.0;

  final _scroll = ScrollController();
  bool _unseen = false;

  /// Where each message stands, to go to the one that a quote came from, and the one that is lit after going there.
  final Map<String, GlobalKey> _places = {};
  String? _lit;
  Timer? _dim;

  bool get _away => _scroll.hasClients && _scroll.position.pixels > _awayFromBottom;

  @override
  void didUpdateWidget(_Messages old) {
    super.didUpdateWidget(old);
    final before = old.state.messages.lastOrNull?.id;
    final after = widget.state.messages.lastOrNull;
    if (after == null || after.id == before || !_away) return;
    // The list is reversed: a new message grows it at the bottom, under what is being read. Move by as much
    // as it grew, after it is laid out, so the same lines stay in view.
    final extent = _scroll.position.maxScrollExtent;
    final pixels = _scroll.position.pixels;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.jumpTo(pixels + _scroll.position.maxScrollExtent - extent);
    });
    if (after.sender != MessageSender.staff && !_unseen) setState(() => _unseen = true);
  }

  @override
  void dispose() {
    _dim?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  /// Goes back to the message a quote came from, and lights it for a moment.
  Future<void> _jump(String id) async {
    final there = await widget.onReach(id);
    if (!mounted) return;
    if (!there) return AppToast.show(context, 'ההודעה המקורית לא נמצאה בשיחה', tone: FeedbackTone.neutral);
    // Only what is near the screen is built, so it walks up until the message is.
    while (mounted && _scroll.hasClients && _places[id]?.currentContext == null) {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || _places[id]?.currentContext != null) break;
      final p = _scroll.position;
      if (p.pixels >= p.maxScrollExtent) return;
      _scroll.jumpTo(math.min(p.pixels + p.viewportDimension * 0.8, p.maxScrollExtent));
    }
    final at = _places[id]?.currentContext;
    if (at == null || !at.mounted) return;
    final calm = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    await Scrollable.ensureVisible(at, alignment: 0.35, duration: calm ? Duration.zero : AppMotion.pageIn, curve: AppMotion.curve);
    if (!mounted) return;
    setState(() => _lit = id);
    _dim?.cancel();
    _dim = Timer(const Duration(milliseconds: 1100), () => setState(() => _lit = null));
  }

  void _toBottom() {
    setState(() => _unseen = false);
    _scroll.animateTo(0, duration: AppMotion.pageIn, curve: AppMotion.curve);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final entries = <Widget>[];
    final placed = <GlobalKey>{};
    final desk = context.onDesk;
    ChatMessage? previous;
    final asked = {for (final q in widget.questions) ?q.messageId};
    DateTime? lastDay;
    for (final item in groupAlbums(state.messages)) {
      final m = item.first;
      final local = m.timestamp.toLocal();
      final day = DateTime(local.year, local.month, local.day);
      if (lastDay != day) {
        entries.add(
          Padding(
            key: ValueKey('day-$day'),
            padding: const EdgeInsets.only(top: Space.md, bottom: Space.xs),
            child: DaySeparator(dayLabel(m.timestamp, widget.now)),
          ),
        );
        lastDay = day;
      }
      // Pictures that were one album and are not any more each need a place of their own.
      var place = _places[m.id] ?? GlobalKey();
      if (!placed.add(place)) placed.add(place = GlobalKey());
      for (final x in item.messages) {
        _places[x.id] = place;
      }
      entries.add(
        Padding(
          // Keyed by message, so a reload keeps each bubble (and its loaded picture) instead of rebuilding it.
          key: ValueKey(m.id),
          // On a computer the two sides stand a little further apart than one side's own messages.
          padding: EdgeInsets.only(top: desk && previous != null && previous.sender != m.sender ? 14 : Space.sm),
          child: _noted(
            ThreadMessage(
              key: place,
              chat: state.chat,
              messages: item.messages,
              footer: widget.footer,
              lit: item.messages.any((x) => x.id == _lit),
              onJump: _jump,
              child: item.isAlbum
                  ? AlbumBubble(messages: item.messages, onOpenImage: widget.onOpenImage)
                  : ChatBubble(
                      message: m,
                      onRetry: () => widget.onRetry(m),
                      onOpenImage: () => widget.onOpenImage(m),
                      onOpenLink: widget.onOpenLink,
                    ),
            ),
            asked: item.messages.any((x) => asked.contains(x.id)),
            answered: m.answersParkedQuestion == null ? null : questionById(widget.questions, m.answersParkedQuestion),
            answers: m.answersParkedQuestion != null,
          ),
        ),
      );
      previous = item.messages.last;
    }
    if (widget.typing != null)
      entries.add(
        Padding(
          key: const ValueKey('typing'),
          padding: const EdgeInsets.only(top: Space.sm),
          child: TypingIndicator(sender: widget.typing!),
        ),
      );
    if (widget.draft != null) {
      entries.add(
        Padding(
          key: const ValueKey('draft'),
          padding: const EdgeInsets.only(top: Space.md),
          child: widget.draft,
        ),
      );
    }
    if (state.loadingOlder)
      entries.add(
        const Padding(
          key: ValueKey('loading-older'),
          padding: EdgeInsets.all(Space.md),
          child: Center(child: AppSpinner(size: SpinnerSize.small)),
        ),
      );

    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n.metrics.pixels >= n.metrics.maxScrollExtent - 80 && state.hasMore)
              widget.onTop();
            if (_unseen && n.metrics.pixels <= _awayFromBottom) setState(() => _unseen = false);
            return false;
          },
          child: ListView(
            controller: _scroll,
            reverse: true,
            padding: EdgeInsets.symmetric(
              horizontal: !desk
                  ? Space.lg
                  : MediaQuery.sizeOf(context).width < Breakpoints.wide
                  ? 18
                  : 24,
              vertical: desk ? Space.lg : Space.md,
            ),
            children: entries.reversed.toList(),
          ),
        ),
        if (_unseen)
          PositionedDirectional(
            bottom: Space.md,
            end: Space.lg,
            child: _NewMessagesButton(onTap: _toBottom),
          ),
      ],
    );
  }
}

/// A bubble with the note of a parked question: "השאלה הועברה לצוות" under the customer's message that asked it, and
/// "תשובה לשאלה: …" above the staff message that answered it.
Widget _noted(Widget bubble, {required bool asked, required bool answers, ParkedQuestion? answered}) {
  if (!asked && !answers) return bubble;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      if (answers)
        MessageNote(
          text: answered == null ? 'תשובה לשאלה של הלקוח' : 'תשובה לשאלה: ${answered.question}',
          side: MessageSender.staff,
          icon: AppIcons.checkCircle,
        ),
      bubble,
      if (asked) const MessageNote(text: 'השאלה הועברה לצוות', side: MessageSender.client),
    ],
  );
}

/// "New messages" over the bottom of the thread, while reading further up.
class _NewMessagesButton extends StatelessWidget {
  const _NewMessagesButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final desk = context.onDesk;
    return Pressable(
      onTap: onTap,
      borderRadius: Radii.full,
      semanticLabel: 'מעבר להודעות החדשות',
      builder: (_, _) => Container(
        padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm),
        decoration: BoxDecoration(
          color: c.actionPrimary,
          borderRadius: Radii.circular(Radii.full),
          boxShadow: desk ? DeskShadows.float(context) : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('הודעות חדשות', style: (desk ? AppText.bodySmall : AppText.caption).copyWith(color: c.textOnPrimary, fontWeight: FontWeight.w600)),
            const SizedBox(width: Space.xs),
            AppGlyphIcon(AppIcons.chevronDown, size: 16, color: c.textOnPrimary),
          ],
        ),
      ),
    );
  }
}

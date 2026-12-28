import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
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
import '../../past_chats/data/past_chat_models.dart' show PastMessage;
import '../../past_chats/widgets/past_bubbles.dart';
import '../data/chat_models.dart';
import '../logic/chat_format.dart';
import '../logic/album_groups.dart';
import '../logic/thread_arrivals.dart';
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

    // What falls from a message lands on the composer; what only drips off one, on what waits above it.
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
          InkLedge(
            inset: Space.sm,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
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
              ],
            ),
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
/// keeps its place and a "new messages" button takes them down. At the bottom, one that arrives comes in ([MessageRoom]).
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

  /// Messages that came together arrive this many seconds apart.
  static const _apart = 0.11;

  final _scroll = ScrollController();

  /// How many messages wait under what is being read.
  int _unseen = 0;

  /// The message whose place in the view is kept through the next layout, and where it stood.
  (String, double)? _held;
  late final _physics = _KeepPlace(_moved);

  /// What arrived since the last build, by [ChatMessage.key].
  Map<String, MessageArrival> _fresh = const {};

  /// Who the typing bubble on the screen belongs to; null when there is none. It outlives the typing by a moment, since
  /// the message it becomes may come just after.
  late MessageSender? _typist = widget.typing;
  bool _typistNew = false;
  bool _typistLeaves = false;

  /// The message came, and the server did not say yet that the typing is over.
  bool _answered = false;
  Timer? _typistWaits;

  /// Where each message stands, to go to the one that a quote came from, and the one that is lit after going there.
  final Map<String, GlobalKey> _places = {};
  String? _lit;
  Timer? _dim;

  bool get _away => _scroll.hasClients && _scroll.position.pixels > _awayFromBottom;

  @override
  void didUpdateWidget(_Messages old) {
    super.didUpdateWidget(old);
    final arrived = arrivalsIn(old.state.messages, widget.state.messages), away = _away, typist = _typist;
    _followTyping(old, arrived);
    if (!away) {
      _arrive(arrived, typist);
      return;
    }
    if (arrived.isEmpty && typist == _typist) return;
    if (arrived.any((m) => m.local)) {
      // What was just written here has to be seen.
      _arrive(const [], null);
      WidgetsBinding.instance.addPostFrameCallback((_) => _scroll.hasClients ? _toBottom() : null);
      return;
    }
    _holdPlace();
    _unseen += arrived.where((m) => m.sender != MessageSender.staff).length;
  }

  /// The list is reversed: what changes under a message that is being read moves it. Remembers where the lowest one that
  /// is all in view stands, so the next layout can follow it ([_moved]) and the same lines stay in view.
  void _holdPlace() {
    final from = _scroll.position.pixels;
    _held = null;
    for (final m in widget.state.messages.reversed) {
      final row = _rowOf(m.key), at = row?.layoutOffset;
      if (at == null || at < from) continue;
      _held = (m.key, at);
      break;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _held = null);
  }

  /// How far the message of [_holdPlace] moved since it was last asked.
  double _moved() {
    final held = _held, now = held == null ? null : _rowOf(held.$1)?.layoutOffset;
    if (held == null || now == null) return 0;
    _held = (held.$1, now);
    return now - held.$2;
  }

  /// Where the list keeps the message [key], while it is laid out.
  SliverMultiBoxAdaptorParentData? _rowOf(String key) {
    RenderObject? at = _places[key]?.currentContext?.findRenderObject();
    while (at != null && at.parentData is! SliverMultiBoxAdaptorParentData) {
      at = at.parent;
    }
    return at?.parentData as SliverMultiBoxAdaptorParentData?;
  }

  /// Lets [arrived] come in with this build, one after the other; the bot's first one out of the bubble of its typing.
  void _arrive(List<ChatMessage> arrived, MessageSender? typist) {
    final answer = typist == null || _typist != null ? null : arrived.where((m) => m.sender == typist).firstOrNull;
    final typed = answer == null ? null : TypingIndicator.sizeOf(context, answer.sender);
    _fresh = {
      for (final (i, m) in arrived.indexed)
        m.key: m == answer ? MessageArrival(from: typed, room: typed!.height + Space.sm) : MessageArrival(after: i * _apart),
    };
    // Once is enough: a bubble that is built again later was there already.
    if (_fresh.isEmpty && !_typistNew) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fresh = const {};
      _typistNew = false;
    });
  }

  void _followTyping(_Messages old, List<ChatMessage> arrived) {
    final now = widget.typing;
    if (now == null) _answered = false;
    if (_typist != null && arrived.any((m) => m.sender == _typist)) {
      _typistWaits?.cancel();
      _typist = null;
      _typistLeaves = false;
      if (now == null) return;
      _answered = true;
      // Still typing after its message: there is another one coming.
      _typistWaits = Timer(const Duration(milliseconds: 1600), () {
        if (!mounted || widget.typing == null) return;
        if (_away) _holdPlace();
        setState(() {
          _answered = false;
          _typist = widget.typing;
          _typistNew = !_away;
          _arrive(const [], null);
        });
      });
      return;
    }
    if (now != null && !_answered && (now != _typist || _typistLeaves)) {
      _typistWaits?.cancel();
      _typistNew = _typist == null && !_away;
      _typist = now;
      _typistLeaves = false;
    } else if (now == null && old.typing != null && _typist != null) {
      _typistWaits?.cancel();
      _typistWaits = Timer(const Duration(milliseconds: 350), () {
        if (!mounted) return;
        if (_away) _holdPlace();
        setState(() => _away ? _typist = null : _typistLeaves = true);
      });
    }
  }

  @override
  void dispose() {
    _dim?.cancel();
    _typistWaits?.cancel();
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
    setState(() => _unseen = 0);
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return _scroll.jumpTo(0);
    _scroll.animateTo(0, duration: AppMotion.pageIn, curve: AppMotion.curve);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    // What was written in WhatsApp before the studio worked here, and where that ends.
    final past = state.past?.messages ?? const <PastMessage>[];
    final entries = <Widget>[
      if (past.isNotEmpty) ...[
        ...pastBubbles(past, widget.now),
        const Padding(
          key: ValueKey('past-ends'),
          padding: EdgeInsets.only(top: Space.xl, bottom: Space.sm),
          child: DaySeparator('עד כאן מוואטסאפ, מכאן ב־INKMIND'),
        ),
      ],
    ];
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
          MessageRoom(
            key: ValueKey('day-$day'),
            arrival: _fresh.containsKey(m.key) ? const MessageArrival() : null,
            child: Padding(
              padding: const EdgeInsets.only(top: Space.md, bottom: Space.xs),
              child: DaySeparator(dayLabel(m.timestamp, widget.now)),
            ),
          ),
        );
        lastDay = day;
      }
      // Pictures that were one album and are not any more each need a place of their own.
      var place = _places[m.key] ?? GlobalKey();
      if (!placed.add(place)) placed.add(place = GlobalKey());
      for (final x in item.messages) {
        _places[x.id] = _places[x.key] = place;
      }
      entries.add(
        MessageRoom(
          // Keyed by message, so a reload, or the server's copy of a send, keeps each bubble (and its loaded picture)
          // instead of rebuilding it.
          key: ValueKey(m.key),
          arrival: _fresh[m.key],
          child: Padding(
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
        ),
      );
      previous = item.messages.last;
    }
    if (_typist != null) {
      entries.add(
        MessageRoom(
          key: const ValueKey('typing'),
          arrival: _typistNew ? const MessageArrival() : null,
          leaves: _typistLeaves,
          onLeft: () => setState(() {
            _typist = null;
            _typistLeaves = false;
          }),
          child: Padding(
            padding: const EdgeInsets.only(top: Space.sm),
            child: TypingIndicator(sender: _typist!),
          ),
        ),
      );
    }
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
            if (n.metrics.pixels >= n.metrics.maxScrollExtent - 80 && state.goesBack)
              widget.onTop();
            if (_unseen > 0 && n.metrics.pixels <= _awayFromBottom) setState(() => _unseen = 0);
            return false;
          },
          child: ListView(
            controller: _scroll,
            physics: _physics,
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
        if (_unseen > 0)
          PositionedDirectional(
            bottom: Space.md,
            end: Space.lg,
            child: _NewMessagesButton(count: _unseen, onTap: _toBottom),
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

/// Moves the view with what is being read, in the same frame that something under it grows.
class _KeepPlace extends ScrollPhysics {
  const _KeepPlace(this.moved, {super.parent});

  final double Function() moved;

  @override
  _KeepPlace applyTo(ScrollPhysics? ancestor) => _KeepPlace(moved, parent: buildParent(ancestor));

  @override
  double adjustPositionForNewDimensions({required ScrollMetrics oldPosition, required ScrollMetrics newPosition, required bool isScrolling, required double velocity}) =>
      super.adjustPositionForNewDimensions(oldPosition: oldPosition, newPosition: newPosition, isScrolling: isScrolling, velocity: velocity) + moved();
}

/// "New messages" over the bottom of the thread, while reading further up. It comes up when the first one waits, and
/// gives a start with each one after it.
class _NewMessagesButton extends StatefulWidget {
  const _NewMessagesButton({required this.count, required this.onTap});
  final int count;
  final VoidCallback onTap;

  @override
  State<_NewMessagesButton> createState() => _NewMessagesButtonState();
}

class _NewMessagesButtonState extends State<_NewMessagesButton> with SingleTickerProviderStateMixin {
  late final _clock = InkClock(this, _step);
  final _up = InkSpring(1, stiffness: 300, damping: 0.42);

  bool _begun = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_begun) return;
    _begun = true;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return;
    _up
      ..jump(0)
      ..to = 1;
    _clock.wake();
  }

  @override
  void didUpdateWidget(_NewMessagesButton old) {
    super.didUpdateWidget(old);
    if (widget.count <= old.count || (MediaQuery.maybeDisableAnimationsOf(context) ?? false)) return;
    _up.velocity = 5;
    _clock.wake();
  }

  bool _step(double dt) {
    _up.step(dt);
    if (!_up.still) return true;
    _up.jump(1);
    return false;
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final desk = context.onDesk;
    final button = Pressable(
      onTap: widget.onTap,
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
            Text(
              widget.count == 1 ? 'הודעה חדשה' : '${widget.count} הודעות חדשות',
              style: (desk ? AppText.bodySmall : AppText.caption).copyWith(color: c.textOnPrimary, fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: Space.xs),
            AppGlyphIcon(AppIcons.chevronDown, size: 16, color: c.textOnPrimary),
          ],
        ),
      ),
    );
    return AnimatedBuilder(
      animation: _clock,
      child: button,
      builder: (_, child) => Opacity(
        opacity: (_up.x * 3).clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, 26 * (1 - _up.x)),
          child: Transform.scale(scale: 1 + (_up.x - 1) * 0.25, child: child),
        ),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../bot_cards/data/bot_card_models.dart';
import '../../bot_cards/logic/decisions.dart';
import '../../bot_cards/modals/decision_sheet.dart';
import '../../bot_cards/state/bot_cards_state.dart';
import '../../bot_cards/widgets/decision_mark.dart';
import '../../bot_cards/widgets/thread_bot_cards.dart';
import '../../customers/modals/blacklist_modals.dart';
import '../../customers/state/customers_state.dart' show blacklistOfProvider;
import '../../customers/widgets/blacklist_widgets.dart';
import '../../parked_questions/data/parked_question_models.dart';
import '../../parked_questions/logic/parked_format.dart';
import '../../parked_questions/modals/answer_sheet.dart';
import '../../parked_questions/state/parked_questions_state.dart';
import '../data/chat_models.dart';
import '../logic/chat_format.dart';
import '../logic/thread_view.dart';
import '../modals/chat_modals.dart';
import '../state/customer_rail_state.dart';
import '../state/thread_state.dart';
import 'customer_rail.dart';
import 'thread_composer.dart';
import 'thread_waiting.dart';

/// A conversation on a computer's card: who and what they have with the studio, the messages, and at the foot
/// everything that waits, who answers now and the composer. The customer's projects and money open beside it.
class ThreadDesk extends ConsumerStatefulWidget {
  const ThreadDesk({super.key, required this.state, required this.view, required this.messages, required this.hasDraft, required this.onAction});

  final ThreadState state;
  final ThreadView view;
  final Widget messages;

  /// The bot's draft stands among the messages, with a filled button of its own.
  final bool hasDraft;
  final ValueChanged<PanelAction> onAction;

  @override
  ConsumerState<ThreadDesk> createState() => _ThreadDeskState();
}

class _ThreadDeskState extends ConsumerState<ThreadDesk> {
  /// The composer holds something to send: its round button leads now.
  bool _ready = false;

  ChatSummary get chat => widget.state.chat;
  ThreadView get view => widget.view;

  void _toast(String message, FeedbackTone tone) => AppToast.show(context, message, tone: tone);

  /// The 24 hours passed: only a template can go out.
  bool get _onlyTemplate => view.footer == ThreadFooter.disabled && chat.status != ChatStatus.closed && !widget.state.problems.whatsappDown;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final place = RailPlace.of(context, openIn: ref.watch(customerRailProvider), chatId: chat.id);
    final questions = ref.watch(openQuestionsOfProvider(chat.id));
    final waiting = _waiting(questions);
    final uploadError = widget.state.problems.uploadError;
    // A phone's notes about a failed message and a closed window are said here where they belong: on the message, and in
    // place of the composer.
    final main = Column(
      children: [
        _head(context, place),
        if (uploadError != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(DeskSizes.edge, Space.md, DeskSizes.edge, 0),
            child: AppBanner(message: uploadError, tone: FeedbackTone.danger),
          ),
        Expanded(child: widget.messages),
        Container(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, 14),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: c.borderHair)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              if (waiting.isNotEmpty) WaitingList(items: waiting, soft: _ready || widget.hasDraft || (_onlyTemplate && !widget.state.problems.templateRejected)),
              ..._foot(context, questions.firstOrNull),
            ],
          ),
        ),
      ],
    );
    final close = place == RailPlace.always ? null : ref.read(customerRailProvider.notifier).close;
    return Stack(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: main),
            if (place.stands) DeskRail(customerId: chat.customerId, onClose: close),
          ],
        ),
        if (place == RailPlace.over) Positioned.fill(child: CustomerRail(customerId: chat.customerId, onClose: close)),
      ],
    );
  }

  Widget _head(BuildContext context, RailPlace place) {
    final c = context.colors;
    final blacklisted = chat.customerBlacklisted || ref.watch(blacklistOfProvider(chat.customerId)) != null;
    // The foot says who answers; where it only says why nothing can be written, the head does.
    final unsaid = view.footer == ThreadFooter.disabled && chat.status != ChatStatus.closed && controlPanel(chat) == null && view.panel == null;
    return Container(
      padding: const EdgeInsets.fromLTRB(DeskSizes.edge, Space.lg, DeskSizes.edge, Space.md),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.borderHair)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Row(
            children: [
              CustomerAvatar(customerId: chat.customerId, initials: initialsOf(chat.customerName), blacklisted: chat.customerBlacklisted),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      spacing: 10,
                      children: [
                        Flexible(
                          child: Semantics(
                            header: true,
                            child: Text(
                              chat.customerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textDirection: wordsDirection(chat.customerName),
                              style: AppText.titleMedium.copyWith(color: c.textPrimary),
                            ),
                          ),
                        ),
                        if (blacklisted) const BlacklistBadge(),
                      ],
                    ),
                    Text(chat.customerPhone, textDirection: TextDirection.ltr, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
              if (unsaid) ...[const SizedBox(width: Space.md), StatusBadge(label: view.statusLabel, tone: view.tone, dot: false)],
              const SizedBox(width: Space.sm),
              AppMenuButton(
                entries: threadMenu(context, ref, thread: widget.state),
                builder: (_, toggle) => AppIconButton(icon: AppIcons.more, onPressed: toggle, semanticLabel: 'עוד פעולות'),
              ),
            ],
          ),
          if (blacklisted) _BlacklistLine(chat: chat),
          if (!place.stands) CustomerGlance(customerId: chat.customerId, onOpen: () => ref.read(customerRailProvider.notifier).open(chat.id)),
        ],
      ),
    );
  }

  /// The bot's call first, then the customer's questions, then the decision cards.
  List<WaitingItem> _waiting(List<ParkedQuestion> questions) {
    final now = DateTime.now();
    final panel = view.panel;
    final thread = ref.read(threadProvider(chat.id).notifier);
    final cards = ThreadBotCards.of(ref.watch(botCardsProvider).value ?? const <BotCard>[], conversationId: chat.id, customerId: chat.customerId);
    (String, VoidCallback)? button(PanelButton? b) => b == null ? null : (b.label, () => widget.onAction(b.action));
    return [
      // A pause and a block are said by the line of who answers.
      if (panel != null && panel.title != controlPanel(chat)?.title)
        WaitingItem(
          id: 'call',
          icon: panel.reason != null ? AppIcons.bot : AppIcons.alertCircle,
          tone: MarkTone.danger,
          // The reasons without a card of their own are still named, as the inbox names them.
          title: panel.title == staffReasonLabel(null) ? panel.reason?.label ?? panel.title : panel.title,
          text: panel.description,
          onWhy: panel.reason == null ? null : () => showStaffReasonSheet(context, panel.reason!),
          action: button(panel.primary),
          second: button(panel.secondary),
          busy: widget.state.busy,
        ),
      for (final q in questions)
        WaitingItem(
          id: q.id,
          icon: AppIcons.helpCircle,
          tone: q.urgent ? MarkTone.warning : MarkTone.neutral,
          title: q.question,
          text: questionMeta(q, now, botGoesOn: chat.botActive),
          action: ('לענות', () => answerParkedQuestion(context, ref, q, onSent: thread.received)),
          onOpen: () => showParkedQuestionActions(context, ref, q, inThread: true, onSent: thread.received),
        ),
      for (final card in cards)
        if (Decision.card(card) case final d)
          WaitingItem(
            id: card.id,
            icon: decisionIcon(d.type),
            tone: d.type == DecisionType.healthForm ? MarkTone.warning : MarkTone.neutral,
            title: d.question,
            text: d.facts,
            action: threadCardAction(context, ref, card, notify: _toast),
            onOpen: () => openDecision(context, ref, d, notify: _toast, inConversation: true),
          ),
    ];
  }

  /// Who answers now, and the composer or why there is none.
  List<Widget> _foot(BuildContext context, ParkedQuestion? question) {
    final c = context.colors;
    final held = controlPanel(chat);
    final composer = ThreadComposer(chatId: chat.id, hint: view.footerHint, question: question, onReady: (ready) => setState(() => _ready = ready));
    AppButton small(String label, VoidCallback onPressed, {AppButtonStyle style = AppButtonStyle.secondary}) =>
        AppButton(label: label, size: AppButtonSize.small, style: style, loading: widget.state.busy, onPressed: widget.state.busy ? null : onPressed);
    final holds = held == null
        ? null
        : _WhoAnswers(
            icon: chat.blocked ? AppIcons.userBlock : AppIcons.pause,
            title: held.title,
            text: held.description,
            button: small(held.primary!.label, () => widget.onAction(held.primary!.action)),
          );
    return switch (view.footer) {
      ThreadFooter.botActive => [
        _WhoAnswers(icon: AppIcons.bot, title: 'הבוט מנהל את השיחה', text: 'אפשר להשתלט בכל רגע', button: small('קחו את השיחה', () => widget.onAction(PanelAction.takeOver))),
      ],
      ThreadFooter.composer || ThreadFooter.composerOnly => [
        holds ??
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.xs),
              child: Row(
                spacing: Space.sm,
                children: [
                  AppGlyphIcon(AppIcons.user, size: 18, color: c.iconSecondary),
                  Expanded(
                    child: Text('אתם עונים ללקוח. הבוט מושהה.', style: AppText.bodySmall.copyWith(color: c.textSecondary)),
                  ),
                  AppLinkText('החזרה לבוט', onTap: () => showResumeBotSheet(context, chat: chat)),
                ],
              ),
            ),
        composer,
      ],
      ThreadFooter.disabled => [
        ?holds,
        Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: Space.xs),
          child: Row(
            spacing: Space.md,
            children: [
              AppGlyphIcon(_onlyTemplate ? AppIcons.clock : AppIcons.lock, size: 20, color: c.iconSecondary),
              Expanded(
                child: Text(
                  _onlyTemplate ? 'חלון 24 השעות נסגר. אפשר לשלוח רק תבנית.' : view.footerHint,
                  style: AppText.bodyMedium.copyWith(color: c.textSecondary),
                ),
              ),
              if (_onlyTemplate && !widget.state.problems.templateRejected)
                small(
                  'שליחת תבנית מאושרת',
                  () => showSendTemplateSheet(context, chatId: chat.id, customerName: chat.customerName, language: chat.language),
                  style: AppButtonStyle.primary,
                ),
            ],
          ),
        ),
      ],
    };
  }
}

/// The [CustomerRail] standing at a conversation's side.
class DeskRail extends StatelessWidget {
  const DeskRail({super.key, required this.customerId, this.onClose});

  final String? customerId;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) => Container(
    width: CustomerRail.width(context),
    decoration: BoxDecoration(
      border: BorderDirectional(start: BorderSide(color: context.colors.borderHair)),
    ),
    child: CustomerRail(customerId: customerId, onClose: onClose),
  );
}

/// Before the first line is read: who is writing.
class _BlacklistLine extends ConsumerWidget {
  const _BlacklistLine({required this.chat});

  final ChatSummary chat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final mark = ref.watch(blacklistOfProvider(chat.customerId));
    final ink = AppText.bodySmall.copyWith(color: c.textDanger);
    return Container(
      constraints: const BoxConstraints(minHeight: 40),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(color: c.bgDangerSubtle, borderRadius: Radii.circular(Radii.inner)),
      child: Row(
        spacing: 10,
        children: [
          AppGlyphIcon(AppIcons.warning, size: 18, color: c.textDanger),
          Expanded(
            child: Text.rich(
              TextSpan(
                text: 'לקוח מושחר',
                style: const TextStyle(fontWeight: FontWeight.w600),
                children: [
                  TextSpan(
                    text: ' · ${mark?.brief ?? 'הסיבה בפרטי הסימון'}',
                    style: const TextStyle(fontWeight: FontWeight.w400),
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ink,
            ),
          ),
          AppLinkText('פרטים', onTap: () => showBlacklistDetails(context, ref, customerId: chat.customerId, customerName: chat.customerName, known: mark)),
        ],
      ),
    );
  }
}

class _WhoAnswers extends StatelessWidget {
  const _WhoAnswers({required this.icon, required this.title, required this.text, required this.button});

  final AppGlyph icon;
  final String title;
  final String text;
  final Widget button;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: Space.xs),
      child: Row(
        spacing: Space.md,
        children: [
          AppGlyphIcon(icon, size: 24, color: c.iconPrimary),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.labelLarge.copyWith(color: c.textPrimary)),
                Text(text, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
          button,
        ],
      ),
    );
  }
}

/// The conversation's shape while it loads.
class ThreadDeskSkeleton extends ConsumerWidget {
  const ThreadDeskSkeleton({super.key, required this.chatId});

  final String chatId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final place = RailPlace.of(context, openIn: ref.watch(customerRailProvider), chatId: chatId);
    Widget bubble(double width, {bool theirs = false}) => Align(
      alignment: theirs ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
      child: AppSkeleton(width: width, height: 44, radius: DeskBubble.radius),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(DeskSizes.edge, Space.lg, DeskSizes.edge, Space.md),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: c.borderHair)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 10,
                  children: [
                    const Row(
                      spacing: Space.md,
                      children: [
                        AppSkeleton.circle(),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: Space.sm,
                          children: [AppSkeleton(width: 150, height: 18), AppSkeleton(width: 96, height: 11)],
                        ),
                      ],
                    ),
                    if (!place.stands) const AppSkeleton(height: 44, radius: Radii.inner),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  reverse: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: Space.lg),
                  children: [
                    for (final (width, theirs) in const [(240.0, true), (270.0, false), (170.0, true), (300.0, false), (210.0, true)])
                      Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: bubble(width, theirs: theirs),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(DeskSizes.edge, Space.md, DeskSizes.edge, 14),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: c.borderHair)),
                ),
                child: const Row(
                  spacing: Space.md,
                  children: [
                    AppSkeleton.circle(size: 24),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: Space.sm,
                        children: [AppSkeleton.line(width: 150), AppSkeleton(width: 120, height: 11)],
                      ),
                    ),
                    AppSkeleton(width: 130, height: 36, radius: 18),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (place.stands) DeskRail(customerId: null, onClose: place == RailPlace.always ? null : ref.read(customerRailProvider.notifier).close),
      ],
    );
  }
}

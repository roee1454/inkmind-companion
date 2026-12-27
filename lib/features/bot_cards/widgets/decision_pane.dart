import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_links.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../chats/logic/thread_view.dart' show staffReasonExplanation, staffReasonLabel;
import '../../customers/widgets/blacklist_widgets.dart' show BlacklistLine;
import '../../parked_questions/data/parked_question_models.dart';
import '../../parked_questions/modals/answer_sheet.dart';
import '../data/bot_card_models.dart';
import '../logic/bot_card_format.dart';
import '../logic/decisions.dart';
import '../modals/bot_card_modals.dart';
import '../modals/card_actions.dart';
import '../modals/decision_forms.dart';
import '../state/decisions_state.dart';
import 'decision_details.dart';

/// The open decision beside the list, on a computer: who waits, everything there is to know, and the answer itself. The
/// forms and the question before a message goes out open in place, not in a dialog. Answering takes the decision off the list
/// and this pane with it, so what happened is said through [notify], by the page.
class DecisionPane extends ConsumerStatefulWidget {
  const DecisionPane({super.key, required this.decision, required this.notify});

  final Decision decision;
  final BotCardNotify notify;

  @override
  ConsumerState<DecisionPane> createState() => _DecisionPaneState();
}

class _DecisionPaneState extends ConsumerState<DecisionPane> {
  /// The answer whose form is open in place of the card's buttons ([BotCardAction.proposeSlot], [BotCardAction.reject]).
  BotCardAction? _form;

  /// The answer that waits for a yes, because the customer hears about it.
  BotCardAction? _asked;

  /// An answer without a form is on its way.
  bool _busy = false;

  Decision get d => widget.decision;

  void _failed(String message) => widget.notify(message, FeedbackTone.danger);
  void _went(String message) => widget.notify(message, FeedbackTone.success);

  void _back() => setState(() {
    _form = null;
    _asked = null;
  });

  void _pick(BotCard card, BotCardAction a) => setState(() {
    final form = a == BotCardAction.proposeSlot || (a == BotCardAction.reject && card.kind == BotCardKind.approval);
    form ? _form = a : _asked = a;
  });

  Future<void> _decide(BotCard card, BotCardAction a) async {
    setState(() => _busy = true);
    final notify = widget.notify;
    final err = await decideCard(ref, card, (r) => r.simple(card, a));
    notify(err?.message ?? decisionSent, err == null ? FeedbackTone.success : FeedbackTone.danger);
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _close(ParkedQuestion q, ParkedResolution how) async {
    setState(() => _busy = true);
    await resolveParkedQuestion(context, ref, q, how, notify: widget.notify);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {if ((_form != null || _asked != null) && !_busy) const SingleActivator(LogicalKeyboardKey.escape): _back},
    child: _content(context),
  );

  Widget _content(BuildContext context) {
    if (d.parked case final q?) return _question(q);
    final card = d.card;
    if (card == null) return d.type == DecisionType.call ? _call(context) : _draft(context);
    return switch (_form) {
      BotCardAction.proposeSlot => ProposeSlotForm(
        card: card,
        columns: true,
        onSent: () => _went(slotSent),
        onGone: _failed,
        layout: (_, form) => _step(card, 'הצעת מועד אחר', form, sendSlot),
      ),
      BotCardAction.reject => RejectForm(
        card: card,
        onSent: () => _went(decisionSent),
        onGone: _failed,
        layout: (_, form) => _step(card, 'לדחות את המועד', form, sendReject, danger: true),
      ),
      _ when card.actions.contains(BotCardAction.estimate) => EstimateForm(
        onSend: (terms) => decideCard(ref, card, (r) => r.estimate(card, terms)),
        columns: true,
        onSent: () => _went(estimateSent),
        onGone: _failed,
        layout: (_, form) => _Open(
          decision: d,
          know: CardKnowledge(decision: d),
          reply: [_error(form), DecisionPart(title: 'ההערכה שלך', child: form.fields)],
          foot: _answers(card, estimate: form),
        ),
      ),
      _ => _Open(decision: d, know: CardKnowledge(decision: d), foot: card.actions.isEmpty ? null : _answers(card)),
    };
  }

  Widget? _error(DecisionFormParts form) => form.error == null ? null : AppBanner(message: form.error!, tone: FeedbackTone.danger);

  /// A form that took the place of the card's buttons.
  Widget _step(BotCard card, String title, DecisionFormParts form, String label, {bool danger = false}) => _Open(
    decision: d,
    know: CardKnowledge(decision: d),
    reply: [_error(form), _InSight(child: DecisionPart(title: title, child: form.fields))],
    foot: _Taking(
      child: Wrap(
        spacing: Space.sm,
        runSpacing: Space.sm,
        children: [
          AppButton(label: label, style: danger ? AppButtonStyle.danger : AppButtonStyle.primary, loading: form.busy, onPressed: form.send),
          AppButton(label: 'ביטול', style: AppButtonStyle.tertiary, onPressed: form.busy ? null : _back),
        ],
      ),
    ),
  );

  Widget _answers(BotCard card, {DecisionFormParts? estimate}) {
    final sending = _busy || (estimate?.busy ?? false);
    if (_asked case final a?) {
      return _Ask(
        title: botCardActionLabel(a, card.kind),
        body: confirmBody(a, card.kind, desk: true) ?? '',
        danger: isDestructive(a),
        busy: _busy,
        onYes: () => _decide(card, a),
        onNo: _back,
      );
    }
    AppButton button(BotCardAction a) {
      final form = a == BotCardAction.estimate ? estimate : null;
      return AppButton(
        label: form == null ? botCardActionLabel(a, card.kind) : sendEstimate,
        style: deskActionStyle(card, a),
        loading: form?.busy ?? false,
        onPressed: sending
            ? null
            : form != null
            ? form.send
            : () => _pick(card, a),
      );
    }

    return cardButtons(card, button);
  }

  Widget _question(ParkedQuestion q) => AnswerForm(
    question: q,
    onDone: () => _went(answerSent),
    onGone: _failed,
    layout: (context, form) {
      final idle = !_busy && !form.busy;
      AppButton close(String label, ParkedResolution how) => AppButton(label: label, style: AppButtonStyle.secondary, onPressed: idle ? () => _close(q, how) : null);
      return _Open(
        decision: d,
        know: AskedQuestion(question: q, strong: true),
        reply: form.fields,
        foot: AnswerButtons(
          lead: form.windowClosed
              ? AppButton(label: sendTemplate, onPressed: idle ? () => templateForQuestion(context, ref, q, notify: widget.notify) : null)
              : AppButton(label: sendAnswer, loading: form.busy, onPressed: _busy ? null : form.send),
          quiet: [close('כבר ענינו', ParkedResolution.answeredInChat), close('לא צריך תשובה', ParkedResolution.notNeeded)],
        ),
      );
    },
  );

  /// The bot's call is answered in the conversation: here is why it called.
  Widget _call(BuildContext context) {
    final chat = d.chat!;
    final note = chat.staffCallDetails ?? '';
    final last = chat.lastMessagePreview;
    return _Open(
      decision: d,
      know: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 22,
        children: [
          if (isBlacklisted(ref, d)) BlacklistLine(customerId: d.customerId, customerName: d.customerName),
          DecisionPart(title: staffReasonLabel(chat.staffCallReason), child: _Prose(staffReasonExplanation(chat.staffCallReason))),
          if (note.isNotEmpty) DecisionPart(title: 'מה הבוט כתב לצוות', child: _Prose(note)),
          if (last.isNotEmpty) DecisionPart(title: 'ההודעה האחרונה', child: _Words(last)),
        ],
      ),
      foot: AnswerButtons(
        lead: AppButton(label: 'לשיחה', icon: AppIcons.chat, onPressed: () => AppLinks.chat(context, d.conversationId!)),
      ),
    );
  }

  /// A draft is sent, edited or dropped in its conversation: here is what it says.
  Widget _draft(BuildContext context) => _Open(
    decision: d,
    know: DecisionPart(
      title: 'הטיוטה',
      child: switch (ref.watch(draftTextProvider(d.conversationId!))) {
        AsyncValue(value: final text?) => _Words(text),
        AsyncValue(isLoading: true, hasError: false) => const AppSkeleton(height: 52, radius: Radii.inner),
        _ => const _Prose('אפשר לקרוא את הטיוטה בשיחה.'),
      },
    ),
    foot: AnswerButtons(
      lead: AppButton(label: 'לבדוק את הטיוטה', onPressed: () => AppLinks.chat(context, d.conversationId!)),
    ),
  );
}

/// The head, what to know, the answer, and the buttons right under them; a long decision scrolls between its head and its
/// buttons. In a large window the answer stands beside what there is to know.
class _Open extends StatelessWidget {
  const _Open({required this.decision, required this.know, this.reply, required this.foot});

  final Decision decision;
  final Widget know;
  final List<Widget?>? reply;
  final Widget? foot;

  @override
  Widget build(BuildContext context) {
    final edge = MediaQuery.sizeOf(context).width < Breakpoints.wide ? DeskSizes.edge : Space.xl;
    final d = decision;
    final linked = d.card != null || d.parked != null;
    final answer = reply == null
        ? null
        : Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: Space.lg, children: reply!.nonNulls.toList());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(edge, Space.lg, edge, Space.md),
          child: DecisionHead(
            decision: d,
            onChat: linked && d.conversationId != null ? () => AppLinks.chat(context, d.conversationId!) : null,
            onCustomer: d.card == null ? null : () => AppLinks.customer(context, d.customerId),
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            primary: false,
            padding: EdgeInsets.fromLTRB(edge, Space.xs, edge, Space.xl),
            child: answer == null
                ? know
                : MediaQuery.sizeOf(context).width >= DeskSizes.large
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 56,
                    children: [Expanded(child: know), Expanded(child: answer)],
                  )
                : Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 22, children: [know, answer]),
          ),
        ),
        if (foot != null)
          Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: context.colors.borderHair)),
            ),
            padding: EdgeInsets.symmetric(horizontal: edge, vertical: 14),
            child: foot,
          ),
      ],
    );
  }
}

/// The question before an answer the customer hears about, in the place of the buttons.
class _Ask extends StatelessWidget {
  const _Ask({required this.title, required this.body, required this.danger, required this.busy, required this.onYes, required this.onNo});

  final String title;
  final String body;
  final bool danger;
  final bool busy;
  final VoidCallback onYes;
  final VoidCallback onNo;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppText.labelLarge.copyWith(color: c.textPrimary)),
        Text(body, style: context.under.copyWith(color: c.textSecondary)),
      ],
    );
    final buttons = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Space.sm,
      children: [
        AppButton(label: 'אישור', style: danger ? AppButtonStyle.danger : AppButtonStyle.primary, loading: busy, onPressed: onYes),
        AppButton(label: 'ביטול', style: AppButtonStyle.tertiary, onPressed: busy ? null : onNo),
      ],
    );
    return _Taking(
      child: LayoutBuilder(
        builder: (_, box) => box.maxWidth < 480
            ? Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: Space.md, children: [words, buttons])
            : Row(spacing: Space.lg, children: [Expanded(child: words), buttons]),
      ),
    );
  }
}

/// Takes the keyboard when it appears, so Escape goes back and Tab goes on to its buttons.
class _Taking extends StatelessWidget {
  const _Taking({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Focus(autofocus: true, skipTraversal: true, child: child);
}

/// Scrolls to its child when it appears.
class _InSight extends StatefulWidget {
  const _InSight({required this.child});

  final Widget child;

  @override
  State<_InSight> createState() => _InSightState();
}

class _InSightState extends State<_InSight> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Scrollable.ensureVisible(context, alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _Prose extends StatelessWidget {
  const _Prose(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: Text(text, textDirection: wordsDirection(text), style: AppText.bodyMedium.copyWith(color: context.colors.textPrimary)),
    ),
  );
}

/// Somebody's words, as written, on a tile.
class _Words extends StatelessWidget {
  const _Words(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: 14),
    decoration: BoxDecoration(color: context.inset, borderRadius: Radii.circular(Radii.inner)),
    child: Text(text, textDirection: wordsDirection(text), style: AppText.bodyMedium.copyWith(color: context.colors.textPrimary)),
  );
}

/// The shape of an open decision while the list loads.
class DecisionPaneSkeleton extends StatelessWidget {
  const DecisionPaneSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    Widget line(Widget child) => Align(alignment: AlignmentDirectional.centerStart, child: child);
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(Space.xl, 20, Space.xl, Space.xl),
      children: [
        const Row(
          spacing: 14,
          children: [
            AppSkeleton.circle(size: 56),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Space.sm,
              children: [AppSkeleton(width: 150, height: 20), AppSkeleton(width: 210, height: 12)],
            ),
          ],
        ),
        const SizedBox(height: Space.xl),
        for (final width in const [200.0, 150.0, 90.0])
          Padding(
            padding: const EdgeInsets.only(bottom: Space.xl),
            child: Row(spacing: 40, children: [const AppSkeleton.line(width: 70), AppSkeleton.line(width: width)]),
          ),
        line(const Row(mainAxisSize: MainAxisSize.min, spacing: Space.sm, children: [AppSkeleton(width: 130, height: 98, radius: Radii.inner), AppSkeleton(width: 130, height: 98, radius: Radii.inner)])),
        const SizedBox(height: Space.xl),
        const Row(
          spacing: Space.lg,
          children: [
            Expanded(child: AppSkeleton(height: 46, radius: Radii.inner)),
            Expanded(child: AppSkeleton(height: 46, radius: Radii.inner)),
          ],
        ),
      ],
    );
  }
}

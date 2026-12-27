import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../chats/modals/sheet_frame.dart';
import '../data/bot_card_models.dart';
import '../data/bot_cards_repository.dart';
import '../logic/bot_card_format.dart';
import '../logic/decisions.dart' show isDestructive;
import '../state/bot_cards_state.dart';
import '../widgets/card_references.dart';
import 'decision_forms.dart';

/// Says what happened. The card that was decided leaves the list and takes its own context with it, so the message is
/// shown by the page, which stays.
typedef BotCardNotify = void Function(String message, FeedbackTone tone);

/// Sends one decision and takes the card off the list. Returns the error, or null when it went through. A card that
/// somebody else decided first (409) leaves the list too.
Future<AppError?> decideCard(WidgetRef ref, BotCard card, Future<void> Function(BotCardsRepository repo) action) async {
  // Read before the answer: what asked may be gone by then.
  final cards = ref.read(botCardsProvider.notifier);
  try {
    await action(ref.read(botCardsRepositoryProvider));
  } on AppError catch (e) {
    if (e.code == cardNotOpen) {
      cards.drop(card);
      cards.refresh();
    }
    return e;
  }
  cards.drop(card);
  cards.refresh();
  return null;
}

/// The server's word for a card that somebody else decided first.
const cardNotOpen = 'bot_card_not_open';

/// What the customer is told, for the confirmation before an action that speaks to them. [desk]: on a computer.
String? confirmBody(BotCardAction a, BotCardKind k, {bool desk = false}) => switch (a) {
  BotCardAction.decline => 'הלקוח יקבל הודעה שהעבודה לא מתאימה לסטודיו.',
  BotCardAction.needsConsultation => 'הלקוח יוזמן לפגישת ייעוץ לפני שמעריכים את העבודה.',
  BotCardAction.approve when k == BotCardKind.approval => 'המועד ישוריין והלקוח יקבל הודעה עם מה שנשאר להשלים.',
  BotCardAction.approve => 'ההצהרה תאושר והבוט ימשיך עם הלקוח.',
  BotCardAction.verify => 'התשלום יאושר והלקוח יקבל הודעה שהתור נקבע.',
  BotCardAction.unrelated => 'הבוט יבקש מהלקוח אישור תשלום מתאים.',
  BotCardAction.willTalk => 'הבוט יפסיק לטפל בהצהרה, ואתם תדברו עם הלקוח.',
  BotCardAction.reject when desk && k == BotCardKind.proof => 'הלקוח יקבל הודעה שהתשלום לא התקבל, ויתבקש לשלוח שוב.',
  BotCardAction.reject when desk => 'הלקוח יקבל הודעה שההצהרה לא התקבלה, ויתבקש לשלוח שוב.',
  BotCardAction.reject => 'הלקוח יקבל הודעה שהתשלום או ההצהרה לא התקבלו, ויתבקש לשלוח שוב.',
  BotCardAction.refund => 'המקדמה תסומן להחזרה ללקוח.',
  BotCardAction.forfeit => 'המקדמה תישאר בסטודיו ולא תוחזר.',
  BotCardAction.credit => 'המקדמה תישמר כזיכוי לתור הבא של הלקוח.',
  BotCardAction.noShow => 'התור יסומן "לא הגיע", והבוט יכתוב ללקוח ויציע לו מועד חדש.',
  _ => null,
};

/// Runs an action that needs no form: asks first (the customer hears about it), then sends it.
Future<void> runSimpleAction(BuildContext context, WidgetRef ref, BotCard card, BotCardAction action, BotCardNotify notify) async {
  final body = confirmBody(action, card.kind, desk: context.onDesk);
  if (body != null) {
    final ok = await showAppDialog(
      context,
      title: botCardActionLabel(action, card.kind),
      subtitle: card.customerName,
      body: body,
      confirmLabel: 'אישור',
      cancelLabel: 'ביטול',
      destructive: isDestructive(action),
    );
    if (ok != true || !context.mounted) return;
  }
  final err = await decideCard(ref, card, (r) => r.simple(card, action));
  notify(err?.message ?? decisionSent, err == null ? FeedbackTone.success : FeedbackTone.danger);
}

// ───────────── the sheets of the answers that need a form ─────────────

String _titled(String title, BotCard card) => card.customerName == null ? title : '$title · ${card.customerName}';

/// Closes the sheet of a form that was sent and says so; nothing when the sheet was closed while it was on its way.
VoidCallback _sent(BuildContext sheet, BotCardNotify notify, String message) => () {
  if (!sheet.mounted) return;
  Navigator.of(sheet).pop(true);
  notify(message, FeedbackTone.success);
};

SheetActions _footer(BuildContext context, DecisionFormParts form, String label, {bool destructive = false}) =>
    SheetActions(primaryLabel: label, onPrimary: form.send, secondaryLabel: 'ביטול', onSecondary: () => Navigator.of(context).pop(false), destructive: destructive);

Future<bool?> showEstimateSheet(BuildContext context, {required BotCard card, required BotCardNotify notify}) => showSheet<bool>(
  context,
  (sheet) => Consumer(
    builder: (_, ref, _) => EstimateForm(
      onSend: (terms) => decideCard(ref, card, (r) => r.estimate(card, terms)),
      onSent: _sent(sheet, notify, estimateSent),
      layout: (context, form) => SheetFrame(
        title: _titled('הערכת מחיר', card),
        footer: _footer(context, form, sendEstimate),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.lg,
          children: [
            if (form.error != null) AppBanner(message: form.error!, tone: FeedbackTone.danger),
            if (card.details?.description case final String idea) Text(idea, style: AppText.bodyMedium.copyWith(color: context.colors.textPrimary)),
            if (card.referenceImages.isNotEmpty) CardReferences(card: card),
            form.fields,
          ],
        ),
      ),
    ),
  ),
);

Future<bool?> showProposeSlotSheet(BuildContext context, {required BotCard card, required BotCardNotify notify}) => showSheet<bool>(
  context,
  (sheet) => ProposeSlotForm(
    card: card,
    onSent: _sent(sheet, notify, slotSent),
    layout: (context, form) => SheetFrame(
      title: _titled('הצעת מועד אחר', card),
      footer: _footer(context, form, sendSlot),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.lg,
        children: [
          if (form.error != null) AppBanner(message: form.error!, tone: FeedbackTone.danger),
          if (card.start != null) Text('המועד שהלקוח ביקש: ${botSlotLabel(card.start!)}', style: context.under.copyWith(color: context.colors.textSecondary)),
          form.fields,
        ],
      ),
    ),
  ),
);

Future<bool?> showRejectSheet(BuildContext context, {required BotCard card, required BotCardNotify notify}) => showSheet<bool>(
  context,
  (sheet) => RejectForm(
    card: card,
    onSent: _sent(sheet, notify, decisionSent),
    layout: (context, form) => SheetFrame(
      title: _titled('לדחות את המועד', card),
      footer: _footer(context, form, sendReject, destructive: true),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.md,
        children: [if (form.error != null) AppBanner(message: form.error!, tone: FeedbackTone.danger), form.fields],
      ),
    ),
  ),
);

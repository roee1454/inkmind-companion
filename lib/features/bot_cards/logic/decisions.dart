import '../../../ui/format.dart';
import '../../chats/data/chat_models.dart';
import '../../chats/logic/thread_view.dart' show staffReasonLabel;
import '../../parked_questions/data/parked_question_models.dart';
import '../../parked_questions/logic/parked_format.dart' show requestLine;
import '../data/bot_card_models.dart';
import 'bot_card_format.dart';

/// The kinds of thing that wait for a person, in the order of the filter chips. Two come from the conversation (the bot
/// called the staff, or wrote a reply that waits for approval), one is a question the bot parked for staff while it kept
/// booking (a customer waits for a person, but the bot carries on); the rest are the bot engine's decision cards.
enum DecisionType {
  call('הבוט קרא לך'),
  question('שאלות'),
  draft('טיוטות'),
  estimate('מחיר'),
  approval('מועד'),
  proof('תשלום'),
  healthForm('הצהרה'),
  settlement('מקדמה'),
  arrival('הגעה');

  const DecisionType(this.chip);

  /// The short word on the filter chip.
  final String chip;

  static DecisionType ofCard(BotCardKind k) => switch (k) {
    BotCardKind.estimate => DecisionType.estimate,
    BotCardKind.approval => DecisionType.approval,
    BotCardKind.proof => DecisionType.proof,
    BotCardKind.healthForm => DecisionType.healthForm,
    BotCardKind.settlement => DecisionType.settlement,
    BotCardKind.arrival => DecisionType.arrival,
  };
}

/// One thing that waits for a person: a decision card, or a conversation the bot handed over or wrote a draft in.
/// The "החלטות" tab of the inbox lists these, one row each.
class Decision {
  const Decision._({
    required this.type,
    required this.customerId,
    required this.customerName,
    required this.since,
    this.conversationId,
    this.card,
    this.chat,
    this.parked,
  });

  factory Decision.card(BotCard card) => Decision._(
    type: DecisionType.ofCard(card.kind),
    customerId: card.customerId,
    customerName: [card.customerName ?? 'לקוח ללא שם', if (card.participant != null) 'בשביל ${card.participant}'].join(' · '),
    since: card.since,
    conversationId: card.conversationId,
    card: card,
  );

  factory Decision.chat(ChatSummary chat, DecisionType type, DateTime fallbackSince) => Decision._(
    type: type,
    customerId: chat.customerId,
    customerName: chat.customerName,
    since: chat.lastMessageAt ?? fallbackSince,
    conversationId: chat.id,
    chat: chat,
  );

  factory Decision.parked(ParkedQuestion q) => Decision._(
    type: DecisionType.question,
    customerId: q.customerId,
    customerName: q.displayName,
    since: q.createdAt,
    conversationId: q.conversationId,
    parked: q,
  );

  final DecisionType type;
  final String customerId;

  /// The customer, and whom the card is for when they booked for someone else ("דנה · בשביל הבן שלי").
  final String customerName;
  final DateTime since;
  final String? conversationId;

  /// Set for the bot engine's cards; [chat] is set for a handover or a draft, [parked] for a parked question.
  final BotCard? card;
  final ChatSummary? chat;
  final ParkedQuestion? parked;

  /// The customer has a name in the studio's list.
  bool get named => card != null ? card!.customerName != null : parked == null || parked!.customerName != null;

  String get id => card != null
      ? 'card/${card!.id}'
      : parked != null
      ? 'question/${parked!.id}'
      : '${type.name}/${chat!.id}';

  /// What the person is asked, coloured by type on the row.
  String get question => switch (type) {
    DecisionType.call => 'הבוט קרא לך',
    DecisionType.question => 'שאלה של לקוח מחכה',
    DecisionType.draft => 'טיוטה של הבוט מחכה לאישור',
    DecisionType.estimate => 'מחכה להערכת מחיר',
    DecisionType.approval => 'בחר/ה מועד. לאשר?',
    DecisionType.proof => 'שלח/ה אישור תשלום',
    DecisionType.healthForm => card?.flagged == true ? 'יש בהצהרה משהו לבדוק' : 'הצהרת בריאות לבדיקה',
    DecisionType.settlement => 'התור לא התקיים, מה עושים במקדמה?',
    DecisionType.arrival => 'התור התחיל. הלקוח הגיע?',
  };

  /// The one line of facts that lets the person decide from the list.
  String get facts {
    final q = parked;
    if (q != null) return [q.question, ?requestLine(q.request)].join(' · ');
    final c = card;
    if (c == null) {
      final ch = chat!;
      return switch (type) {
        DecisionType.call => [staffReasonLabel(ch.staffCallReason), if ((ch.staffCallDetails ?? '').isNotEmpty) ch.staffCallDetails!].join(' · '),
        _ => ch.lastMessagePreview,
      };
    }
    final d = c.details;
    return switch (c.kind) {
      BotCardKind.estimate => [
        if ((d?.description ?? '').isNotEmpty) d!.description!,
        if ((d?.placement ?? '').isNotEmpty) d!.placement!,
        if (botSizeLabel(d?.size).isNotEmpty) botSizeLabel(d?.size),
        if ((d?.references.length ?? 0) > 0) d!.references.length == 1 ? 'תמונה אחת' : '${d.references.length} תמונות',
      ].join(' · '),
      BotCardKind.approval || BotCardKind.settlement || BotCardKind.arrival => [
        if (c.kind == BotCardKind.settlement && c.amount != null) 'מקדמה ₪${formatAmount(c.amount!)}',
        botAppointmentKindLabel(c.appointmentKind),
        if (c.artistName != null) 'עם ${c.artistName}',
        if (c.start != null) botSlotLabel(c.start!),
      ].join(' · '),
      BotCardKind.proof => [if (c.amount != null) '₪${formatAmount(c.amount!)}', if (c.start != null) 'לתור ב${botSlotLabel(c.start!)}'].join(' · '),
      BotCardKind.healthForm => c.flagged == true ? 'יש תשובה שדורשת תשומת לב' : 'ההצהרה מחכה לאישור',
    };
  }

  /// Waited long enough that the row says so (amber time).
  bool late(DateTime now) => now.difference(since) >= const Duration(hours: 1);
}

/// Turns the customer or their money down.
bool isDestructive(BotCardAction a) => a == BotCardAction.decline || a == BotCardAction.reject || a == BotCardAction.forfeit;

/// Everything that waits for a person: a handover first (a customer waits for a human), then the parked questions (a
/// customer waits for a human too, but the bot keeps booking), then the rest, each group oldest first. A conversation
/// with a draft and a card shows both; a draft in a conversation the staff already handles is left out (the handover
/// row covers it). A question stays its own row even in a handed-over conversation: it is answered on its own.
List<Decision> decisionsOf({
  required List<BotCard> cards,
  required List<ChatSummary> chats,
  List<ParkedQuestion> questions = const [],
  required DateTime now,
}) {
  final calls = <Decision>[];
  final asked = <Decision>[for (final q in questions) if (q.waiting) Decision.parked(q)];
  final rest = <Decision>[for (final c in cards) Decision.card(c)];
  for (final ch in chats) {
    if (ch.status == ChatStatus.closed) continue;
    if (ch.needsStaff) {
      calls.add(Decision.chat(ch, DecisionType.call, now));
    } else if (ch.draftWaiting) {
      rest.add(Decision.chat(ch, DecisionType.draft, now));
    }
  }
  int oldest(Decision a, Decision b) => a.since.compareTo(b.since);
  return [...calls..sort(oldest), ...asked..sort(oldest), ...rest..sort(oldest)];
}

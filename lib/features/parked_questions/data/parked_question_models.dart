/// What a parked question is about. Matches the server's `topic`; the label finishes "לגבי …" and "שאלה על …".
enum ParkedTopic {
  parking('parking', 'החניה'),
  whatToBring('what_to_bring', 'מה להביא'),
  locationAccess('location_access', 'ההגעה לסטודיו'),
  studioPolicy('studio_policy', 'מדיניות הסטודיו'),
  aftercare('aftercare', 'הטיפול אחרי הקעקוע'),
  artist('artist', 'המקעקע'),
  other('other', 'השאלה ששאלת');

  const ParkedTopic(this.wire, this.label);
  final String wire;
  final String label;

  static ParkedTopic fromWire(String? raw) => values.firstWhere((t) => t.wire == raw, orElse: () => other);
}

/// Where a parked question stands. Matches the server's `state`. The first three wait for an answer: a reminder or an
/// escalation only says it has waited longer.
enum ParkedState {
  open('open'),
  reminded('reminded'),
  escalated('escalated'),
  answered('answered'),
  resolved('resolved'),
  cancelled('cancelled');

  const ParkedState(this.wire);
  final String wire;

  bool get waiting => this == open || this == reminded || this == escalated;

  static ParkedState fromWire(String? raw) => values.firstWhere((s) => s.wire == raw, orElse: () => cancelled);
}

/// How staff close a question without sending an answer from it.
enum ParkedResolution {
  /// They answered in the chat, on the phone, or with a template.
  answeredInChat('answered_in_chat'),
  notNeeded('not_needed');

  const ParkedResolution(this.wire);
  final String wire;
}

/// The booking the customer was in when they asked, as it is now: context for the answer.
class ParkedRequest {
  const ParkedRequest({required this.id, required this.state, this.kind, this.artistName});

  final String id;

  /// The booking engine's request state (`collecting_details`, `choosing_slot`, … or a closed one).
  final String state;

  /// `consultation`, `session`, `touch_up`; null before the kind is known.
  final String? kind;
  final String? artistName;

  /// The request ended (cancelled or abandoned): the answer still goes, nothing is reopened.
  bool get closed => state == 'cancelled' || state == 'abandoned';
}

/// What staff answered.
class ParkedAnswer {
  const ParkedAnswer({required this.text, required this.at, this.byName});

  final String text;
  final DateTime at;
  final String? byName;
}

/// A question the bot could not answer: it told the customer the team will get back to them and kept booking. Staff
/// answer it without taking the conversation from the bot.
class ParkedQuestion {
  const ParkedQuestion({
    required this.id,
    required this.conversationId,
    required this.customerId,
    this.customerName,
    required this.topic,
    required this.question,
    this.customerWords,
    required this.state,
    this.askCount = 1,
    required this.createdAt,
    required this.lastAskedAt,
    this.request,
    this.windowExpiresAt,
    this.english = false,
    this.answer,
    this.messageId,
  });

  final String id;
  final String conversationId;
  final String customerId;
  final String? customerName;
  final ParkedTopic topic;

  /// The question in the bot's short words ("יש חניה ליד הסטודיו?").
  final String question;

  /// What the customer wrote, as written; null when the bot's words are all there is.
  final String? customerWords;
  final ParkedState state;

  /// How many times the customer asked it.
  final int askCount;
  final DateTime createdAt;
  final DateTime lastAskedAt;
  final ParkedRequest? request;

  /// When WhatsApp stops allowing a free-text answer (24 hours after the customer's last message).
  final DateTime? windowExpiresAt;

  /// The customer writes in English.
  final bool english;
  final ParkedAnswer? answer;

  /// The customer's message that asked it.
  final String? messageId;

  bool get waiting => state.waiting;

  /// Waited long enough that the server reminded and then escalated: the strip turns amber.
  bool get urgent => state == ParkedState.escalated;

  bool windowOpen(DateTime now) => windowExpiresAt != null && windowExpiresAt!.isAfter(now);

  String get displayName => customerName ?? 'לקוח ללא שם';
}

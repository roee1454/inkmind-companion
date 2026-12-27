import '../../customers/data/customer_models.dart' show CustomerBlacklist;
import '../../customers/data/health_answer.dart';

export '../../customers/data/health_answer.dart';

/// What a decision card is waiting for. Matches the server's `kind`.
enum BotCardKind {
  estimate('estimate'),
  approval('approval'),
  proof('proof'),
  healthForm('health_form'),
  settlement('settlement'),
  arrival('arrival');

  const BotCardKind(this.wire);
  final String wire;
}

/// What staff can do with a card. Matches the server's `action`.
enum BotCardAction {
  estimate('estimate'),
  needsConsultation('needs_consultation'),
  decline('decline'),
  approve('approve'),
  proposeSlot('propose_slot'),
  reject('reject'),
  verify('verify'),
  unrelated('unrelated'),
  willTalk('will_talk'),
  refund('refund'),
  forfeit('forfeit'),
  credit('credit'),
  arrived('arrived'),
  noShow('no_show');

  const BotCardAction(this.wire);
  final String wire;

  static BotCardAction? fromWire(String raw) {
    for (final a in values) {
      if (a.wire == raw) return a;
    }
    return null;
  }
}

/// The three fixed reasons for turning a slot down, and "other" (free text, sent to the customer as written).
enum BotRejectReason {
  artistUnavailable('artist_unavailable'),
  slotReserved('slot_reserved'),
  needsMoreTime('needs_more_time'),
  other('other');

  const BotRejectReason(this.wire);
  final String wire;
}

/// What the customer told the bot about the piece, on an estimate card.
class BotCardDetails {
  const BotCardDetails({this.description, this.placement, this.size, this.references = const [], this.followUpAsked = false});

  final String? description;
  final String? placement;

  /// Centimetres as a number, or `small`, `medium`, `large`. Null when not asked yet.
  final Object? size;
  final List<String> references;
  final bool followUpAsked;
}

/// An inspiration picture of a request, full size, with a link that saves it under its name.
class CardImage {
  const CardImage({required this.url, required this.downloadUrl, required this.name});

  final String url;
  final String downloadUrl;
  final String name;
}

/// What the artist sends the customer: the price range, how long a session takes, how many there are and the deposit.
typedef EstimateTerms = ({int priceMin, int priceMax, int durationMinutes, int sessions, int deposit});

/// What the artist gave this job: every one has its own length, price and deposit (0 is "no deposit").
class CardEstimate {
  const CardEstimate({required this.durationMinutes, this.priceMin, this.priceMax, required this.deposit});

  final int durationMinutes;
  final int? priceMin;
  final int? priceMax;
  final int deposit;
}

/// One thing the new bot engine waits for staff to decide. A card is not stored on the server: it is a request, a
/// deposit, a health form or an appointment in a waiting state, so it disappears once somebody decides, here or in the conversation.
class BotCard {
  const BotCard({
    required this.kind,
    required this.entityId,
    required this.customerId,
    this.conversationId,
    required this.customerName,
    this.participant,
    required this.since,
    required this.actions,
    this.appointmentKind,
    this.artistName,
    this.start,
    this.details,
    this.estimate,
    this.amount,
    this.receiptUrl,
    this.flagged,
    this.referenceImages = const [],
    this.healthAnswers = const [],
    this.customerBlacklist,
  });

  final BotCardKind kind;

  /// The request, deposit, health form or appointment the decision is about.
  final String entityId;
  final String customerId;

  /// The customer's conversation: the thread shows the card beside the messages.
  final String? conversationId;
  final String? customerName;

  /// Set when the customer is on the studio's blacklist: staff see the warning before they decide.
  final CustomerBlacklist? customerBlacklist;

  /// Who the card is for when the customer booked for someone else ("הבן שלי").
  final String? participant;
  final DateTime since;

  /// The actions the server offers for this card, in its order. An action the app does not know is left out.
  final List<BotCardAction> actions;

  /// `consultation`, `session` or `touch_up`.
  final String? appointmentKind;
  final String? artistName;
  final DateTime? start;
  final BotCardDetails? details;

  /// The estimate the customer chose a time by; null while there is none.
  final CardEstimate? estimate;

  /// A deposit proof: what the customer says they paid, in shekels.
  final int? amount;
  final String? receiptUrl;

  /// The inspiration pictures the customer sent for the request, in order (estimate and approval cards).
  final List<CardImage> referenceImages;

  /// A health form: what the customer answered, in the form's order. Staff read it before they approve.
  final List<HealthAnswer> healthAnswers;

  /// A health form that needs a look (the customer answered yes to something).
  final bool? flagged;

  /// The key of a card in the list: the same entity can wait for two different decisions over time.
  String get id => '${kind.wire}/$entityId';
}

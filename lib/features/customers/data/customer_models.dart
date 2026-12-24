import 'health_answer.dart';

export 'health_answer.dart';

/// Where a customer stands with the studio. The server derives it from the customer's projects on every read.
enum Lifecycle { lead, prospect, client, returning, dormant }

enum CustomerSort {
  recent('אחרונים תחילה'),
  name('לפי שם');

  const CustomerSort(this.label);
  final String label;
}

/// Why a customer is on the studio's blacklist. Matches the server's `reason`.
enum BlacklistReason {
  noShow('no_show', 'הברזה מתור'),
  abusive('abusive', 'קללות או פגיעה'),
  unpleasant('unpleasant', 'התנהגות לא נעימה'),
  other('other', 'סיבה אחרת');

  const BlacklistReason(this.wire, this.label);
  final String wire;
  final String label;

  /// A reason a newer server added reads as "other".
  static BlacklistReason fromWire(String? wire) => values.firstWhere((r) => r.wire == wire, orElse: () => other);
}

/// The warning the studio put on a customer who gave it a bad time (לקוח מושחר). It blocks nothing: the customer is
/// answered and booked as before, and staff see the mark wherever the customer shows.
class CustomerBlacklist {
  const CustomerBlacklist({required this.reason, this.note, this.since, this.byBot = false, this.staffName});

  final BlacklistReason reason;
  final String? note;

  /// Null where only the reason travels (a decision card).
  final DateTime? since;

  /// The bot put the customer on the list after an abusive message; [note] quotes the message.
  final bool byBot;

  /// Who marked the customer; null for the bot, or once that member was removed.
  final String? staffName;

  bool get hasNote => (note ?? '').trim().isNotEmpty;

  /// What happened, in one line: the reason, and for "other" the note that stands for it.
  String get headline => reason == BlacklistReason.other && hasNote ? note!.trim() : reason.label;

  /// The note, where it adds to [headline].
  String? get detail => reason == BlacklistReason.other || !hasNote ? null : note!.trim();

  /// The headline is what staff wrote (a sentence or more), not one of the fixed reasons.
  bool get inOwnWords => reason == BlacklistReason.other && hasNote;

  /// [headline] for a narrow place (the notice above a conversation), where a long note is cut short.
  String get brief {
    final text = headline;
    return text.length <= _briefLength ? text : '${text.substring(0, _briefLength).trimRight()}…';
  }

  static const _briefLength = 80;
}

/// One customer, as the list and the card need it. Matches the server's `customer`.
class Customer {
  const Customer({
    required this.id,
    required this.phone,
    required this.isVip,
    required this.lifecycle,
    required this.healthSigned,
    required this.createdAt,
    required this.updatedAt,
    this.name,
    this.email,
    this.source,
    this.chatId,
    this.healthDate,
    this.allergies,
    this.medicalNotes,
    this.blacklist,
    this.healthUrl,
    this.healthAnswers = const [],
  });

  final String id;
  final String? name;
  final String phone;
  final String? email;

  /// Free text on the server: `instagram`, `whatsapp`, `referral`...
  final String? source;
  final bool isVip;

  /// The customer's WhatsApp conversation, when there is one.
  final String? chatId;
  final Lifecycle lifecycle;
  final bool healthSigned;
  final DateTime? healthDate;
  final String? allergies;
  final String? medicalNotes;

  /// The form the customer filled in, when it was one with an address of its own (Google Forms).
  final String? healthUrl;

  /// Every question of the health declaration with its answer, in the form's order.
  final List<HealthAnswer> healthAnswers;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Set while the customer is on the studio's blacklist.
  final CustomerBlacklist? blacklist;
  bool get blacklisted => blacklist != null;

  /// A customer can be created from a phone number alone, so the name may be missing.
  String get displayName => (name ?? '').trim().isEmpty ? phone : name!.trim();
  bool get hasName => (name ?? '').trim().isNotEmpty;
  bool get hasChat => chatId != null;
}

/// One page of the list. [nextCursor] is passed back for the next page; null on the last one.
class CustomerPage {
  const CustomerPage({required this.items, this.nextCursor});
  final List<Customer> items;
  final String? nextCursor;
}

/// What the add / edit sheet sends. Empty text clears a field on the server.
class CustomerDraft {
  const CustomerDraft({required this.phone, this.name = '', this.email = '', this.source = '', this.isVip = false});
  final String phone;
  final String name;
  final String email;
  final String source;
  final bool isVip;
}

class CustomerProject {
  const CustomerProject({
    required this.id,
    required this.title,
    required this.stage,
    required this.sessionsDone,
    required this.due,
    required this.credit,
    this.staffId,
    this.staffName,
    this.estimatedSessions,
    this.quoteMin,
    this.quoteMax,
    this.nextAppointmentAt,
    this.lastSessionAt,
    this.lostReason,
  });

  final String id;
  final String title;

  /// The server's stage: `inquiry`, `quoted`, `in_progress`, `completed`, `lost`...
  final String stage;
  /// The artist who works on it.
  final String? staffId;
  final String? staffName;
  final int sessionsDone;
  final int? estimatedSessions;
  final int? quoteMin;
  final int? quoteMax;
  final DateTime? nextAppointmentAt;
  final DateTime? lastSessionAt;
  final String? lostReason;
  final int due;
  final int credit;
}

class CustomerPayment {
  const CustomerPayment({
    required this.id,
    required this.kind,
    required this.method,
    required this.amount,
    required this.status,
    required this.createdAt,
    required this.projectId,
    required this.projectTitle,
    this.receivedAt,
  });

  final String id;

  /// `deposit`, `payment` or `refund`.
  final String kind;

  /// `bit`, `paybox`, `cash`, `credit_card`, `bank_transfer` or `other`.
  final String method;
  final int amount;

  /// `pending_verification`, `verified`, `rejected` or `voided`.
  final String status;
  final DateTime? receivedAt;
  final DateTime createdAt;
  final String projectId;
  final String projectTitle;
}

class MoneyTotals {
  const MoneyTotals({required this.paid, required this.due, required this.credit, required this.awaitingVerification});
  static const zero = MoneyTotals(paid: 0, due: 0, credit: 0, awaitingVerification: 0);
  final int paid;
  final int due;
  final int credit;
  final int awaitingVerification;
}

/// The customer card's second half: projects and money.
class CustomerOverview {
  const CustomerOverview({required this.projects, required this.payments, required this.totals, this.conversationId});
  final String? conversationId;
  final List<CustomerProject> projects;
  final List<CustomerPayment> payments;
  final MoneyTotals totals;
}

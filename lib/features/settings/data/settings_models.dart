/// The studio's identity: what the server lets the app read, and the one field it lets an admin change.
class StudioInfo {
  const StudioInfo({
    required this.name,
    required this.timezone,
    required this.currency,
    required this.address,
    required this.logoUrl,
  });

  final String name;
  final String timezone;
  final String currency;

  /// Where customers come to, as the bot tells them; null until it is written.
  final String? address;

  /// A time-limited link; null without a logo.
  final String? logoUrl;
}

/// Payment, deposit, cancellation and health-declaration rules (`/v1/settings/policy`).
class StudioPolicy {
  const StudioPolicy({
    required this.paymentInstructions,
    required this.reviewLink,
    required this.cancellationCutoffHours,
    required this.healthDeclarationFormUrl,
    required this.healthDeclarationValidityMonths,
    required this.depositRequired,
    required this.depositAmount,
  });

  final String? paymentInstructions;
  final String? reviewLink;

  /// Hours before a visit after which cancelling costs the deposit. 0 means free cancellation any time.
  final int cancellationCutoffHours;
  final String? healthDeclarationFormUrl;

  /// -1 never expires, 0 renew for every appointment, above 0 valid for that many months.
  final int healthDeclarationValidityMonths;
  final bool depositRequired;
  final int? depositAmount;

  bool get hasPaymentInstructions =>
      (paymentInstructions ?? '').trim().isNotEmpty;
}

/// A choice the server stores as a word (`free_within_days`).
abstract interface class WireValue {
  String get wire;
}

T? fromWire<T extends WireValue>(List<T> values, String? raw) {
  for (final v in values) {
    if (v.wire == raw) return v;
  }
  return null;
}

enum TouchUpPolicy implements WireValue {
  freeWithinDays('free_within_days'),
  charged('charged');

  const TouchUpPolicy(this.wire);
  @override
  final String wire;
}

enum DepositApplication implements WireValue {
  firstSession('first_session'),
  lastSession('last_session');

  const DepositApplication(this.wire);
  @override
  final String wire;
}

enum DepositPerSession implements WireValue {
  required('required'),
  notRequired('not_required');

  const DepositPerSession(this.wire);
  @override
  final String wire;
}

enum PostProjectFeedback implements WireValue {
  reviewLinks('review_links'),
  npsThenReview('nps_then_review');

  const PostProjectFeedback(this.wire);
  @override
  final String wire;
}

/// How projects are run: touch-ups, where the deposit goes, healing and follow-up timing. Every value may be "not decided yet" (null).
class ProjectPolicy {
  const ProjectPolicy({
    this.touchUpPolicy,
    this.touchUpFreeDays,
    this.depositApplication,
    this.depositPerSession,
    this.healingPeriodDays,
    this.consultationFollowupDays,
    this.consultationLostAfterDays,
    this.inquiryLostAfterDays,
    this.dormantAfterMonths,
    this.postProjectFeedback,
    this.easyReviewLink,
  });

  final TouchUpPolicy? touchUpPolicy;
  final int? touchUpFreeDays;
  final DepositApplication? depositApplication;
  final DepositPerSession? depositPerSession;
  final int? healingPeriodDays;
  final int? consultationFollowupDays;
  final int? consultationLostAfterDays;
  final int? inquiryLostAfterDays;
  final int? dormantAfterMonths;
  final PostProjectFeedback? postProjectFeedback;
  final String? easyReviewLink;

  /// The one decision with no default: until it is made, staff settle each touch-up themselves.
  bool get touchUpDecided => touchUpPolicy != null;
}

/// What the server says about the WhatsApp line. The credentials themselves live in the server's environment.
class WhatsAppStatus {
  const WhatsAppStatus({required this.configured});

  final bool configured;
}

/// Admin-only diagnostics: which credentials the server holds (never their values).
class WhatsAppDetails {
  const WhatsAppDetails({
    required this.phoneNumberId,
    required this.businessAccountId,
    required this.hasAccessToken,
    required this.hasAppSecret,
    required this.hasVerifyToken,
  });

  final String phoneNumberId;
  final String businessAccountId;
  final bool hasAccessToken;
  final bool hasAppSecret;
  final bool hasVerifyToken;
}

/// A template the bot sends, as the server's one catalog describes it: the same name, wording of its purpose and step on
/// every screen. `approvedLanguages` says which languages Meta approved it in (empty while it is missing).
class BotTemplate {
  const BotTemplate({
    required this.name,
    required this.label,
    required this.when,
    required this.step,
    required this.approvedLanguages,
  });

  final String name;
  final String label;
  final String when;
  final int? step;
  final List<String> approvedLanguages;

  bool get approved => approvedLanguages.isNotEmpty;

  /// The approved Hebrew copy on Meta, or null while it is not approved (Meta lists only approved ones). It is the
  /// studio's own wording when one is in use, under that wording's name on Meta.
  WhatsAppTemplate? approvedIn(List<WhatsAppTemplate> approved) {
    for (final t in approved) {
      if (t.key == name && t.language.startsWith('he') && t.approved) return t;
    }
    return null;
  }
}

class WhatsAppTemplate {
  const WhatsAppTemplate({
    required this.id,
    this.name = '',
    String? key,
    this.custom = false,
    this.language = 'he',
    required this.displayName,
    required this.category,
    required this.status,
    required this.bodyText,
    this.step,
  }) : key = key ?? name;

  final String id;

  /// The template of the catalog this is: [name] itself, or the template a wording of the studio's own replaces.
  final String key;

  /// The studio's own wording, sent in place of the original. Its `{{n}}` follow the wording's order, not the catalog's.
  final bool custom;

  /// The step of the customer's journey (1 to 7) the template belongs to, null for one only staff send.
  final int? step;

  /// The template's name on Meta (`hold_reminder`), the same for every language it is approved in.
  final String name;
  final String language;
  final String displayName;
  final String category;
  final String status;
  final String bodyText;

  bool get approved => status.toUpperCase() == 'APPROVED';
}

class WhatsAppTestResult {
  const WhatsAppTestResult({
    required this.displayPhoneNumber,
    required this.verifiedName,
  });

  final String displayPhoneNumber;
  final String verifiedName;
}

class WhatsAppError {
  const WhatsAppError({
    required this.id,
    required this.source,
    required this.message,
    required this.createdAt,
  });

  final String id;
  final String source;
  final String message;
  final DateTime createdAt;
}

/// Everything the WhatsApp page shows. The diagnostics are admin-only; a failure to read them does not hide the rest.
class WhatsAppOverview {
  const WhatsAppOverview({
    required this.status,
    required this.templates,
    this.catalog = const [],
    this.details,
    this.errors = const [],
    this.detailsFailed = false,
  });

  final WhatsAppStatus status;
  final List<WhatsAppTemplate> templates;

  /// Every template the bot sends, once, approved or not.
  final List<BotTemplate> catalog;
  final WhatsAppDetails? details;
  final List<WhatsAppError> errors;

  /// The diagnostics did not load (all of them or the errors alone), while the rest of the page did.
  final bool detailsFailed;
}

/// A member who has linked a Google calendar.
class CalendarConnection {
  const CalendarConnection({
    required this.staffId,
    required this.staffName,
    required this.email,
    required this.connectedAt,
  });

  final String staffId;
  final String? staffName;
  final String? email;
  final DateTime connectedAt;
}

/// A day the studio is closed. [date] is `YYYY-MM-DD`; a recurring closure repeats on that day every year.
class Closure {
  const Closure({
    required this.id,
    required this.date,
    required this.reason,
    required this.isRecurring,
    required this.fromHolidays,
    this.holidayKey,
  });

  final String id;
  final String date;
  final String? reason;
  final bool isRecurring;

  /// Added from the holiday list (Hebcal) rather than by hand.
  final bool fromHolidays;

  /// The Hebcal id of the holiday this day belongs to, when the studio is closed for the holiday every year. Such days are
  /// shown as one row for the holiday and removed together.
  final String? holidayKey;

  DateTime get day => DateTime.parse(date);
}

/// A Jewish holiday, listed once whatever the year. [date] is the first closed day of its next occurrence and [days] how many
/// days in a row that is. [closed]: the studio is closed for it every year.
class Holiday {
  const Holiday({
    required this.key,
    required this.title,
    required this.hebrew,
    required this.date,
    required this.days,
    required this.minor,
    required this.closed,
  });

  final String key;
  final String title;
  final String hebrew;
  final String date;
  final int days;
  final bool minor;
  final bool closed;

  DateTime get day => DateTime.parse(date);
}

class FaqEntry {
  const FaqEntry({
    required this.id,
    required this.question,
    required this.answer,
  });

  final String id;
  final String question;
  final String answer;
}

/// A personal access token of the signed-in member, for an AI assistant that reads and acts on the studio's data as them.
/// The secret itself is never listed: only its first characters ([prefix]) tell tokens apart.
/// What an assistant holding an access may do: act as the member who made it, or only look.
enum AiAccess {
  staff('נציג צוות', 'עובד באפליקציה בשמכם, כמו איש צוות: נותן הערכות מחיר, מאשר מועדים, מנהל תורים ושולח ללקוחות הודעות וואטסאפ אמיתיות. לא משנה הגדרות סטודיו ולא מנהל את הצוות.'),
  read('צפייה בלבד', 'רואה לקוחות, תורים, תשלומים ושיחות ועונה לכם עליהם. לא משנה כלום ולא שולח הודעות.');

  const AiAccess(this.label, this.meaning);

  final String label;
  final String meaning;

  /// Anything this app does not know counts as looking only.
  static AiAccess parse(Object? value) => value == 'staff' ? staff : read;
}

class AccessToken {
  const AccessToken({
    required this.id,
    required this.name,
    required this.prefix,
    required this.createdAt,
    this.access = AiAccess.read,
    this.lastUsedAt,
    this.expiresAt,
    this.revokedAt,
  });

  final String id;
  final String name;
  final String prefix;
  final DateTime createdAt;
  final AiAccess access;
  final DateTime? lastUsedAt;
  final DateTime? expiresAt;
  final DateTime? revokedAt;

  bool isExpired([DateTime? now]) =>
      expiresAt != null && !expiresAt!.isAfter(now ?? DateTime.now());

  /// Works today: not revoked and not past its expiry.
  bool isActive([DateTime? now]) => revokedAt == null && !isExpired(now);

  static AccessToken fromJson(Map<String, dynamic> j) => AccessToken(
    id: j['id'] as String,
    name: j['name'] as String,
    prefix: j['prefix'] as String,
    createdAt: DateTime.parse(j['createdAt'] as String),
    access: AiAccess.parse(j['access']),
    lastUsedAt: _date(j['lastUsedAt']),
    expiresAt: _date(j['expiresAt']),
    revokedAt: _date(j['revokedAt']),
  );

  static DateTime? _date(Object? v) =>
      v == null ? null : DateTime.parse(v as String);
}

/// A token just made: [secret] is on screen once and cannot be read again.
class CreatedAccessToken {
  const CreatedAccessToken({required this.token, required this.secret});

  final AccessToken token;
  final String secret;
}

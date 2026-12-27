import '../../calendar/data/calendar_models.dart';
import '../../calendar/logic/calendar_format.dart';
import '../../calendar/logic/calendar_slots.dart';
import '../data/project_models.dart';

/// What a session lasts when the project has no earlier session to copy it from.
const defaultSessionMinutes = 240;

/// How many days ahead the suggestions look for a free time.
const suggestionSearchDays = 75;

/// A session that counts: not cancelled and not a no-show.
bool _counts(ProjectAppt a) =>
    a.kind == 'session' && a.status != 'cancelled' && a.status != 'no_show';

/// The number the next session booked for this project gets: the ones done or booked, plus one.
int nextSessionNumber(ProjectDetail d) => d.timeline.where(_counts).length + 1;

/// Sessions the project has finished.
int sessionsDone(ProjectDetail d) => d.timeline
    .where((a) => a.kind == 'session' && a.status == 'completed')
    .length;

/// The latest session that counts (the timeline runs newest first), or null before the first one.
ProjectAppt? lastSession(ProjectDetail d) =>
    d.timeline.where(_counts).firstOrNull;

/// Whether the tattoo that follows the project's consultation can be booked: the project is open, the viewer may manage it
/// and it has no session yet.
bool canBookFirstSession(ProjectDetail d) =>
    d.canManage && !d.closed && lastSession(d) == null;

/// Whether an estimate can go to the customer from the project, for the bot to find the tattoo's first session: nothing is
/// booked yet, no consultation is still ahead, and there is a conversation to send it in.
bool canSendEstimate(ProjectDetail d, {required bool hasChat}) =>
    hasChat && canBookFirstSession(d) && d.stage != 'consultation_scheduled';

/// Verified deposits of appointments that did not happen: the studio may have kept them.
int depositsInDoubt(ProjectFinance f) {
  final off = {
    for (final a in f.appointments)
      if (a.status == 'cancelled' || a.status == 'no_show') a.id,
  };
  return f.payments
      .where((p) => p.kind == 'deposit' && p.status == 'verified' && off.contains(p.appointmentId))
      .fold(0, (sum, p) => sum + p.amount);
}

/// What the customer paid beyond what was billed so far, such as the deposit of a consultation, without [depositsInDoubt].
int paidAhead(ProjectFinance f) {
  final doubtful = depositsInDoubt(f);
  return f.credit > doubtful ? f.credit - doubtful : 0;
}

/// The day the suggested times for the next session start from: today, or the day after a consultation still ahead.
DateTime suggestFrom(ProjectDetail d, DateTime now) {
  final ahead = d.timeline
      .where(
        (a) =>
            a.kind == 'consultation' &&
            (a.status == 'pending' || a.status == 'confirmed') &&
            a.start.isAfter(now),
      )
      .firstOrNull;
  return ahead == null ? now : addDays(dateOnly(ahead.start), 1);
}

/// Where a project stands when nobody has planned what comes next.
enum NextStepKind {
  /// After the consultation or the quote: the first session is not booked.
  first,

  /// In progress, with the last session done and the next one not booked.
  between,
}

class NextStep {
  const NextStep({required this.kind, required this.number, this.weeks});
  final NextStepKind kind;

  /// The number the session to book gets.
  final int number;

  /// Whole weeks since the last session (only when [kind] is [NextStepKind.between]).
  final int? weeks;
}

/// The "next step" of an open project the viewer can manage, or null when something is already planned (a future
/// pending or confirmed appointment), a started session waits to be closed, or the project is not far enough along.
NextStep? nextStepOf(ProjectDetail d, {DateTime? now}) {
  if (!d.canManage || d.closed) return null;
  final t = now ?? DateTime.now();
  if (d.timeline.any(
    (a) =>
        (a.status == 'pending' || a.status == 'confirmed') &&
        a.start.isAfter(t),
  ))
    return null;
  if (d.timeline.any((a) => a.awaitingClose(t))) return null;
  switch (d.stage) {
    case 'consultation_done':
    case 'quoted':
      return NextStep(kind: NextStepKind.first, number: nextSessionNumber(d));
    case 'in_progress':
      final last = d.timeline
          .where((a) => a.kind == 'session' && a.status == 'completed')
          .firstOrNull;
      final weeks = last == null ? null : t.difference(last.start).inDays ~/ 7;
      return NextStep(
        kind: NextStepKind.between,
        number: nextSessionNumber(d),
        weeks: weeks,
      );
  }
  return null;
}

/// `קביעת סשן ראשון`, `קביעת סשן 3`.
String bookSessionLabel(int number) =>
    number == 1 ? 'קביעת סשן ראשון' : 'קביעת סשן $number';

/// `עבר שבוע`, `עברו שבועיים`, `עברו 3 שבועות`.
String weeksPassedText(int weeks) => weeks <= 1
    ? 'עבר שבוע'
    : (weeks == 2 ? 'עברו שבועיים' : 'עברו $weeks שבועות');

/// A free time the artist can take for a session.
class SuggestedSlot {
  const SuggestedSlot(this.day, this.startMinutes);
  final DateTime day;
  final int startMinutes;

  DateTime get start => DateTime(
    day.year,
    day.month,
    day.day,
    startMinutes ~/ 60,
    startMinutes % 60,
  );

  /// `ראשון 20.12 · 10:00`
  String get text => '${shortDate(day)} · ${minutesToHhmm(startMinutes)}';
}

/// Up to [count] free times for [minutes], at most one a day, the nearest first, looking from [from] on. Follows the artist's
/// hours, their appointments, time blocks and the studio's closures, the way the calendar's own slot grid does.
List<SuggestedSlot> suggestSlots(
  CalendarData data, {
  required String staffId,
  required int minutes,
  required DateTime from,
  required DateTime now,
  int count = 3,
}) {
  final out = <SuggestedSlot>[];
  final first = dateOnly(from);
  for (var i = 0; i < suggestionSearchDays && out.length < count; i++) {
    final day = addDays(first, i);
    final free = slotsFor(
      data,
      day,
      staffId,
      minutes,
      now: now,
    ).where((s) => !s.taken);
    if (free.isNotEmpty) out.add(SuggestedSlot(day, free.first.minutes));
  }
  return out;
}

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../calendar/data/calendar_models.dart';
import '../../calendar/data/calendar_repository.dart';
import '../../calendar/logic/calendar_format.dart';
import '../../calendar/state/calendar_state.dart';
import '../../chats/data/chat_models.dart';
import '../../chats/state/chats_state.dart';
import '../../projects/data/project_models.dart';

/// Today's appointments for the home page, cancelled ones and no-shows left out. Read from the calendar when its loaded
/// window holds today (so a change made in the calendar shows here too), fetched for today alone otherwise.
final homeTodayProvider = FutureProvider.autoDispose<List<Appointment>>((ref) async {
  final today = dateOnly(ref.read(calendarClockProvider)());
  final w = ref.watch(calendarWindowProvider);
  final List<Appointment> list;
  if (!today.isBefore(w.from) && today.isBefore(w.to)) {
    list = (await ref.watch(calendarDataProvider.future)).appointmentsOn(today);
  } else {
    list = await ref.read(calendarRepositoryProvider).appointments(from: today, to: addDays(today, 1));
  }
  return [
    for (final a in list)
      if (sameDay(a.day, today) && a.status != ApptStatus.cancelled && a.status != ApptStatus.noShow) a,
  ]..sort((a, b) => a.start.compareTo(b.start));
}, retry: (_, _) => null);

/// The conversations that wait for a person: the bot handed over, a draft waits for approval, or a decision card waits.
/// Handovers first, then the most recent. Null while loading.
final homeWaitingChatsProvider = Provider<List<ChatSummary>?>((ref) {
  final list = ref.watch(chatListProvider).value;
  if (list == null) return null;
  final cards = ref.watch(chatsWithCardsProvider);
  final waiting = [
    for (final c in list.chats)
      if (c.needsStaff || c.draftWaiting || hasCard(cards, c)) c,
  ];
  int rank(ChatSummary c) => c.needsStaff ? 0 : 1;
  waiting.sort((a, b) {
    final r = rank(a).compareTo(rank(b));
    if (r != 0) return r;
    return (b.lastMessageAt ?? DateTime(0)).compareTo(a.lastMessageAt ?? DateTime(0));
  });
  return waiting;
});

/// What the projects that wait for a next step are waiting for, as counts. Closed projects are left out.
class NextSteps {
  const NextSteps({required this.awaitingClose, required this.quoteToSend, required this.awaitingAnswer, required this.needsBooking});

  /// A started session nobody has closed.
  final int awaitingClose;

  /// The consultation happened and no quote went out.
  final int quoteToSend;

  /// A quote went out and the customer has not booked.
  final int awaitingAnswer;

  /// Work is under way and no next session is booked.
  final int needsBooking;

  int get total => awaitingClose + quoteToSend + awaitingAnswer + needsBooking;

  static NextSteps of(List<ProjectRow> projects) {
    var close = 0, quote = 0, answer = 0, booking = 0;
    for (final p in projects) {
      if (p.closed) continue;
      if (p.awaitingClose != null) {
        close++;
      } else if (p.stage == 'consultation_done') {
        quote++;
      } else if (p.stage == 'quoted') {
        answer++;
      } else if (p.stage == 'in_progress' && p.nextAppointmentAt == null) {
        booking++;
      }
    }
    return NextSteps(awaitingClose: close, quoteToSend: quote, awaitingAnswer: answer, needsBooking: booking);
  }
}

/// Morning, afternoon or evening, by the hour.
String greetingFor(DateTime now) => now.hour < 12
    ? 'בוקר טוב'
    : now.hour < 17
    ? 'צהריים טובים'
    : 'ערב טוב';

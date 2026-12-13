import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../calendar/data/calendar_models.dart';
import '../../calendar/data/calendar_repository.dart';
import '../../calendar/logic/calendar_format.dart';
import '../../calendar/state/calendar_state.dart';
import '../logic/booking_logic.dart';

/// What the booking sheets are asked about: the project, its artist (null = nobody assigned) and the session whose length
/// the new one copies (null = none yet).
typedef BookingKey = ({String projectId, String? staffId, String? copyFromId});

/// What a booking needs: the artist's calendar from today on, and how long the session lasts.
class BookingContext {
  const BookingContext({
    required this.data,
    required this.staffId,
    required this.artistName,
    required this.minutes,
    required this.copied,
  });
  final CalendarData data;
  final String staffId;
  final String artistName;
  final int minutes;

  /// The length comes from the previous session, not from the default.
  final bool copied;
}

/// Loads the artist's calendar for the next five months: the calendar screen only holds the month on show, which is too
/// little to look for a free time weeks from now.
final bookingContextProvider = FutureProvider.autoDispose
    .family<BookingContext, BookingKey>((ref, key) async {
      final repo = ref.read(calendarRepositoryProvider);
      final from = dateOnly(ref.read(calendarClockProvider)());
      final to = addDays(from, 150);
      final results = await Future.wait([
        repo.appointments(from: from, to: to),
        repo.timeBlocks(from: from, to: to),
        repo.closures(),
        repo.staff(),
      ]);
      final staff = results[3] as List<CalStaff>;
      final artist =
          staff.where((s) => s.id == key.staffId).firstOrNull ??
          staff.firstOrNull;
      if (artist == null) throw StateError('no artist to book');
      var minutes = defaultSessionMinutes;
      var copied = false;
      if (key.copyFromId != null) {
        try {
          minutes = (await repo.appointment(key.copyFromId!)).minutes;
          copied = true;
        } catch (_) {
          // The default length is a good enough start.
        }
      }
      return BookingContext(
        data: CalendarData(
          appointments: results[0] as List<Appointment>,
          blocks: results[1] as List<TimeBlock>,
          closures: results[2] as List<Closure>,
          staff: staff,
        ),
        staffId: artist.id,
        artistName: artist.name,
        minutes: minutes,
        copied: copied,
      );
    }, retry: (_, _) => null);

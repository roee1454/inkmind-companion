import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../state/calendar_state.dart';

/// Opens the calendar on the day its address names (`/calendar?day=2026-12-29&staff=<id>`): the day view of that day,
/// showing that artist alone, or everybody when the address names none.
///
/// The address is followed when it arrives and when it changes. After that the calendar moves freely, and the address
/// stays behind as the way back to the linked day.
class CalendarLink extends ConsumerStatefulWidget {
  const CalendarLink({super.key, required this.day, required this.staffId, required this.child});

  /// Null when the address names no day: the calendar stays where it is.
  final DateTime? day;
  final String? staffId;
  final Widget child;

  @override
  ConsumerState<CalendarLink> createState() => _CalendarLinkState();
}

class _CalendarLinkState extends ConsumerState<CalendarLink> {
  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateWidget(CalendarLink old) {
    super.didUpdateWidget(old);
    if (widget.day != old.day || widget.staffId != old.staffId) _follow();
  }

  void _follow() {
    final day = widget.day;
    if (day == null) return;
    final staffId = widget.staffId;
    // A provider cannot change while the page builds.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(calendarFocusProvider.notifier)
        ..openDay(day)
        ..setArtist(staffId);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

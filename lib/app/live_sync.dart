import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;

import '../core/live/live_events.dart';
import '../features/bot_cards/state/bot_cards_state.dart';
import '../features/waitlist/state/waitlist_state.dart';
import '../features/calendar/state/calendar_state.dart';
import '../features/chats/state/bot_draft_state.dart';
import '../features/customers/state/customers_state.dart';
import '../features/notifications/state/notifications_state.dart';
import '../features/onboarding/state/setup_checklist_state.dart';
import '../features/payments/state/payments_state.dart';
import '../features/projects/state/projects_state.dart';
import '../features/settings/state/settings_state.dart';
import '../features/team/state/team_state.dart';

/// What to load again when the server says a table was written. Chats and the open thread listen for their own events.
/// Invalidating keeps the old value on screen until the new one arrives, and does nothing for a screen nobody is watching.
final Map<String, List<ProviderOrFamily>> _byTable = {
  'appointments': [
    calendarDataProvider,
    fetchedAppointmentProvider,
    projectBoardProvider,
    projectDetailProvider,
    customerOverviewProvider,
    setupChecklistProvider,
  ],
  'customers': [
    customerListProvider,
    customerProvider,
    customerOverviewProvider,
    calendarCustomersProvider,
  ],
  'projects': [
    projectBoardProvider,
    projectDetailProvider,
    projectFinanceProvider,
    customerOverviewProvider,
  ],
  'payments': [
    paymentsProvider,
    projectFinanceProvider,
    projectDetailProvider,
    projectBoardProvider,
    customerOverviewProvider,
  ],
  'notifications': [notificationListProvider, unreadCountsProvider],
  'staff': [
    teamListProvider,
    calendarConnectionsProvider,
    setupChecklistProvider,
  ],
  'settings': [
    studioProvider,
    policyProvider,
    projectPolicyProvider,
    botProvider,
    customerBotProvider,
    whatsappProvider,
    setupChecklistProvider,
  ],
  'studio_closures': [
    closuresProvider,
    calendarDataProvider,
    holidaysProvider,
    setupChecklistProvider,
  ],
  'time_blocks': [calendarDataProvider],
  'faq': [faqProvider, setupChecklistProvider],
  'google_credentials': [
    calendarConnectionsProvider,
    calendarDataProvider,
    setupChecklistProvider,
  ],
  'waitlist_entries': [
    calendarDataProvider,
    projectBoardProvider,
    waitlistProvider,
  ],
  'conversations': [setupChecklistProvider],
  'bot_turns': [botDraftProvider],
  'booking_requests': [botCardsProvider],
  'deposits': [botCardsProvider],
  'health_forms': [botCardsProvider],
};

/// Everything a screen can show, for after a reconnect or when the app comes back to the front.
final List<ProviderOrFamily> _all = {for (final l in _byTable.values) ...l}
    .toList();

/// Keeps every screen current without a manual refresh: the server's stream says which table changed, the matching
/// providers load again (after a short pause so a burst is one load), and a reconnect or returning to the app reloads all of them.
final liveSyncProvider = Provider<void>((ref) {
  final live = ref.watch(liveEventsProvider);
  final due = <ProviderOrFamily>{};
  Timer? timer;
  void flush() {
    timer = null;
    final batch = {...due};
    due.clear();
    for (final p in batch) {
      ref.invalidate(p);
    }
  }

  void schedule(Iterable<ProviderOrFamily> providers) {
    due.addAll(providers);
    timer?.cancel();
    timer = Timer(const Duration(milliseconds: 350), flush);
  }

  final sub = live.stream.listen((e) {
    if (e.type == LiveEvent.reconnected) {
      schedule(_all);
    } else if (e.type == 'data.changed') {
      final providers = _byTable[e.data['table']];
      if (providers != null) schedule(providers);
    }
  });
  final observer = _ResumeObserver(() => schedule(_all));
  WidgetsBinding.instance.addObserver(observer);
  ref.onDispose(() {
    timer?.cancel();
    unawaited(sub.cancel());
    WidgetsBinding.instance.removeObserver(observer);
  });
});

class _ResumeObserver with WidgetsBindingObserver {
  _ResumeObserver(this.onResume);
  final void Function() onResume;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) onResume();
  }
}

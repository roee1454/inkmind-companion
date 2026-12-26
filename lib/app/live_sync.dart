import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;

import '../core/live/live_stream.dart';
import '../features/bot_cards/state/bot_cards_state.dart';
import '../features/bot_cards/state/decisions_state.dart' show draftTextProvider;
import '../features/waitlist/state/waitlist_state.dart';
import '../features/calendar/state/calendar_state.dart';
import '../features/chats/state/bot_draft_state.dart';
import '../features/customers/state/customers_state.dart';
import '../features/notifications/state/notifications_state.dart';
import '../features/onboarding/state/setup_state.dart';
import '../features/parked_questions/state/parked_questions_state.dart';
import '../features/payments/state/payments_state.dart';
import '../features/projects/state/projects_state.dart';
import '../features/settings/state/settings_state.dart';
import '../features/settings/state/template_wordings_state.dart';
import '../features/team/state/team_state.dart';

/// What to load again when the server says an entity changed. Chats and the open thread take their rows from the stream.
/// Invalidating keeps the old value on screen until the new one arrives, and does nothing for a screen nobody is watching.
final Map<String, List<ProviderOrFamily>> _byEntity = {
  'appointment': [
    botCardsProvider,
    calendarDataProvider,
    fetchedAppointmentProvider,
    relatedAppointmentsProvider,
    projectBoardProvider,
    projectDetailProvider,
    customerOverviewProvider,
    setupProvider,
  ],
  'customer': [
    customerListProvider,
    customerProvider,
    customerOverviewProvider,
    calendarCustomersProvider,
    blacklistProvider,
  ],
  'project': [
    projectBoardProvider,
    projectDetailProvider,
    projectFinanceProvider,
    customerOverviewProvider,
  ],
  'payment': [
    paymentsProvider,
    projectFinanceProvider,
    projectDetailProvider,
    projectBoardProvider,
    customerOverviewProvider,
  ],
  'notification': [notificationListProvider, unreadCountsProvider],
  'staff': [
    teamListProvider,
    calendarConnectionsProvider,
    setupProvider,
    // A member's notification level decides what their list holds.
    notificationListProvider,
    unreadCountsProvider,
  ],
  'settings': [
    policyProvider,
    projectPolicyProvider,
    customerBotProvider,
    whatsappProvider,
    setupProvider,
  ],
  'closure': [
    closuresProvider,
    calendarDataProvider,
    holidaysProvider,
    setupProvider,
  ],
  'time_block': [calendarDataProvider],
  'faq': [faqProvider, setupProvider],
  'template_wording': [templateWordingsProvider, whatsappProvider],
  'google_credential': [
    calendarConnectionsProvider,
    calendarDataProvider,
    setupProvider,
  ],
  'waitlist_entry': [
    calendarDataProvider,
    projectBoardProvider,
    waitlistProvider,
  ],
  'conversation': [setupProvider],
  'bot_turn': [botDraftProvider, draftTextProvider],
  'booking_request': [botCardsProvider],
  'deposit': [botCardsProvider],
  'health_form': [botCardsProvider],
  'parked_question': [parkedQuestionsProvider, conversationQuestionsProvider],
};

/// Everything a screen can show, for after a reconnect or when the app comes back to the front.
final List<ProviderOrFamily> _all = {for (final l in _byEntity.values) ...l}
    .toList();

/// Keeps every screen current without a manual refresh: the server's stream says which entity changed and the matching
/// providers load again (after a short pause, so a burst is one load). A reset from the server reloads all of them.
/// Coming back to the app only wakes the stream: it brings what was missed, or a reset when it cannot.
final liveSyncProvider = Provider<void>((ref) {
  final live = ref.watch(liveStreamProvider);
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
    timer = Timer(const Duration(milliseconds: 150), flush);
  }

  final sub = live.frames.listen((f) {
    switch (f) {
      case LiveReset():
        schedule(_all);
      case LiveChanges(:final changes):
        for (final c in changes) {
          final providers = _byEntity[c.entity];
          if (providers != null) schedule(providers);
        }
    }
  });
  final observer = _ResumeObserver(live.wake);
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

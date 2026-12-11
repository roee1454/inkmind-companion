import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session.dart';
import '../../../core/auth/session_controller.dart';
import '../../team/state/team_state.dart';
import '../data/setup_checklist_repository.dart';

/// Items every studio needs before customers can be served; the card cannot be hidden until these are done.
const essentialItems = [SetupItemId.whatsapp, SetupItemId.depositMethod];
const recommendedItems = [SetupItemId.googleCalendar, SetupItemId.team, SetupItemId.closures, SetupItemId.faq];

class SetupFacts {
  const SetupFacts({required this.done, required this.dismissed, required this.cardDismissed});

  /// Null when the app could not tell: that item is not shown rather than shown wrong.
  final Map<SetupItemId, bool?> done;
  final Set<SetupItemId> dismissed;
  final bool cardDismissed;

  SetupFacts copyWith({Set<SetupItemId>? dismissed, bool? cardDismissed}) =>
      SetupFacts(done: done, dismissed: dismissed ?? this.dismissed, cardDismissed: cardDismissed ?? this.cardDismissed);
}

class SetupChecklistController extends AsyncNotifier<SetupFacts> {
  SetupChecklistRepository get _repo => ref.read(setupChecklistRepositoryProvider);

  @override
  Future<SetupFacts> build() async {
    final server = await _repo.checklist();
    final results = await Future.wait([_soft(_repo.whatsappConfigured()), _soft(_repo.paymentMethodSet()), _soft(_repo.hasClosures()), _soft(_repo.hasFaq())]);
    return SetupFacts(
      done: {SetupItemId.whatsapp: results[0], SetupItemId.depositMethod: results[1], SetupItemId.closures: results[2], SetupItemId.faq: results[3]},
      dismissed: server.dismissed,
      cardDismissed: server.cardDismissed,
    );
  }

  Future<void> skip(SetupItemId id) async {
    final server = await _repo.dismissItem(id);
    state = AsyncData(state.requireValue.copyWith(dismissed: server.dismissed, cardDismissed: server.cardDismissed));
  }

  Future<void> hideCard() async {
    final server = await _repo.dismissCard();
    state = AsyncData(state.requireValue.copyWith(dismissed: server.dismissed, cardDismissed: server.cardDismissed));
  }

  Future<bool?> _soft(Future<bool> f) async {
    try {
      return await f;
    } catch (_) {
      return null;
    }
  }
}

final setupChecklistProvider = AsyncNotifierProvider<SetupChecklistController, SetupFacts>(SetupChecklistController.new);

class SetupView {
  const SetupView({required this.done, required this.cardDismissed});

  /// The items to show, with whether each is done. Skipped items and ones that could not be checked are left out.
  final Map<SetupItemId, bool> done;
  final bool cardDismissed;

  bool get essentialsDone => essentialItems.every((id) => done[id] ?? true);
  bool get allDone => done.values.every((d) => d);
  bool get visible => !cardDismissed && done.isNotEmpty && !allDone;
}

/// Null for anyone who does not set the studio up (only owners and admins do) or while it is not known.
final setupViewProvider = Provider<SetupView?>((ref) {
  final session = ref.watch(sessionProvider);
  if (session is! SignedIn || !session.staff.isAdmin) return null;
  final facts = ref.watch(setupChecklistProvider).value;
  if (facts == null) return null;
  final members = ref.watch(teamListProvider).value?.members;
  final me = members?.where((m) => m.id == session.staff.id).firstOrNull;
  final done = <SetupItemId, bool?>{
    ...facts.done,
    SetupItemId.googleCalendar: members == null ? null : (me?.calendarConnected ?? false),
    SetupItemId.team: members == null ? null : members.length > 1,
  };
  return SetupView(
    done: {
      for (final id in [...essentialItems, ...recommendedItems])
        if (!facts.dismissed.contains(id) && done[id] != null) id: done[id]!,
    },
    cardDismissed: facts.cardDismissed,
  );
});

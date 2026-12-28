import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inkmind_api/inkmind_api.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/api/problem_mapper.dart';

/// A step of the studio setup. `wire` is the server's id; the server decides each step's stage and whether it is done.
enum SetupStepId {
  whatsapp('whatsapp'),
  workHours('work_hours'),
  googleCalendar('google_calendar'),
  payment('payment'),
  faq('faq'),
  healthForm('health_form'),
  policies('policies'),
  closures('closures'),
  portfolio('portfolio'),
  pastChats('past_chats'),
  team('team'),
  notifications('notifications'),
  reviewLink('review_link');

  const SetupStepId(this.wire);
  final String wire;

  static SetupStepId? fromWire(String wire) => values.where((v) => v.wire == wire).firstOrNull;
}

class SetupStepState {
  const SetupStepState({required this.id, required this.stage, required this.done, required this.dismissed});

  final SetupStepId id;

  /// 1 before the bot can book, 2 so it answers better, 3 to finish.
  final int stage;
  final bool done;

  /// Skipped by the studio. Only stage 2 and 3 steps can be.
  final bool dismissed;

  /// Neither done nor skipped.
  bool get open => !done && !dismissed;
}

/// The whole setup as the server sees it.
class StudioSetup {
  const StudioSetup({required this.steps, required this.stage, required this.botReady, required this.cardDismissed});

  final List<SetupStepState> steps;

  /// The first stage with an open step; null when nothing is left.
  final int? stage;

  /// Every stage 1 step is done.
  final bool botReady;

  /// The studio hid the setup card for good.
  final bool cardDismissed;

  List<SetupStepState> ofStage(int stage) => [
    for (final s in steps)
      if (s.stage == stage) s,
  ];
  List<SetupStepState> openIn(int stage) => [
    for (final s in ofStage(stage))
      if (s.open) s,
  ];
  List<SetupStepState> get skipped => [
    for (final s in steps)
      if (s.dismissed) s,
  ];
  int get doneCount => steps.where((s) => s.done).length;
  SetupStepState? step(SetupStepId id) => steps.where((s) => s.id == id).firstOrNull;

  /// The next open step of the same stage after [id], for "next step" inside a page.
  SetupStepState? nextAfter(SetupStepId id) {
    final me = step(id);
    if (me == null) return null;
    return [
      for (final s in openIn(me.stage))
        if (s.id != id) s,
    ].firstOrNull;
  }
}

/// The calls behind the setup: what is done is worked out by the server from the settings each step points at.
class SetupRepository {
  SetupRepository(this._api);

  final InkmindApi _api;

  Future<StudioSetup> get() =>
      guard(() async => _read((await _api.getOnboardingApi().onboardingControllerSetup()).data!));

  Future<StudioSetup> skip(SetupStepId id) =>
      guard(() async => _read((await _api.getOnboardingApi().onboardingControllerSkip(stepId: id.wire)).data!));

  /// Hides the setup card for good, for every member of the studio. The server allows it once the bot is ready.
  Future<StudioSetup> hide() =>
      guard(() async => _read((await _api.getOnboardingApi().onboardingControllerHide()).data!));

  static StudioSetup _read(SetupDtoOutput d) => StudioSetup(
    steps: [
      for (final s in d.steps)
        if (SetupStepId.fromWire(s.id.value) case final id?)
          SetupStepState(id: id, stage: s.stage, done: s.done, dismissed: s.dismissed),
    ],
    stage: d.stage,
    botReady: d.botReady,
    cardDismissed: d.cardDismissed,
  );
}

final setupRepositoryProvider = Provider<SetupRepository>((ref) => SetupRepository(ref.watch(apiClientProvider).api));

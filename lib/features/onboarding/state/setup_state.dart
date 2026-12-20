import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session.dart';
import '../../../core/auth/session_controller.dart';
import '../data/setup_repository.dart';

class SetupController extends AsyncNotifier<StudioSetup> {
  SetupRepository get _repo => ref.read(setupRepositoryProvider);

  @override
  Future<StudioSetup> build() {
    // Saved settings change steps through the live stream (`settings`, `faq`, `closure`, `staff`, ...), see live_sync.dart.
    return _repo.get();
  }

  Future<void> skip(SetupStepId id) async => state = AsyncData(await _repo.skip(id));

  Future<void> hide() async => state = AsyncData(await _repo.hide());
}

final setupProvider = AsyncNotifierProvider<SetupController, StudioSetup>(SetupController.new);

/// The setup for whoever sets the studio up (owners and admins), while something is left and it was not hidden. Null
/// otherwise, and while it loads.
final visibleSetupProvider = Provider<StudioSetup?>((ref) {
  final session = ref.watch(sessionProvider);
  if (session is! SignedIn || !session.staff.isAdmin) return null;
  final setup = ref.watch(setupProvider).value;
  if (setup == null || setup.cardDismissed || setup.stage == null) return null;
  return setup;
});

/// The bot cannot book yet: the strip on the main pages says so until stage 1 is done.
final setupBlocksBotProvider = Provider<bool>((ref) => ref.watch(visibleSetupProvider)?.botReady == false);

/// "Only what is missing" on the settings list. On while the bot cannot book; the strip turns it on before it opens settings.
class MissingOnly extends Notifier<bool> {
  @override
  bool build() => ref.read(visibleSetupProvider)?.botReady == false;

  void set(bool value) => state = value;
}

final missingOnlyProvider = NotifierProvider<MissingOnly, bool>(MissingOnly.new);

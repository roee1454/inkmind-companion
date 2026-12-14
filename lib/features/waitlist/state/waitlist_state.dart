import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/waitlist_models.dart';
import '../data/waitlist_repository.dart';

/// The waitlist in line order. A failed first load shows its own retry, so Riverpod does not retry behind it.
final waitlistProvider =
    AsyncNotifierProvider<WaitlistController, List<WaitlistEntry>>(
      WaitlistController.new,
      retry: (_, _) => null,
    );

class WaitlistController extends AsyncNotifier<List<WaitlistEntry>> {
  @override
  Future<List<WaitlistEntry>> build() =>
      ref.read(waitlistRepositoryProvider).list();

  /// Reloads without blanking the page; a failure keeps the list on screen.
  Future<void> refresh() async {
    try {
      state = AsyncData(await ref.read(waitlistRepositoryProvider).list());
    } catch (_) {
      if (state.value == null) rethrow;
    }
  }
}

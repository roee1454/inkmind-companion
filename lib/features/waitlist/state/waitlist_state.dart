import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/waitlist_models.dart';
import '../data/waitlist_repository.dart';
import '../logic/waitlist_format.dart';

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

  /// Takes the entry off the list. It leaves the screen once the server agreed; a refusal is thrown to the caller.
  Future<void> remove(String id) async {
    await ref.read(waitlistRepositoryProvider).remove(id);
    final list = state.value;
    if (list != null) {
      state = AsyncData([
        for (final e in list)
          if (e.id != id) e,
      ]);
    }
  }
}

/// Which entries the list shows, by where they stand.
enum WaitlistFilter {
  all('הכול'),
  offered('הוצע מקום'),
  waiting('ממתינים');

  const WaitlistFilter(this.label);
  final String label;

  bool takes(WaitlistEntry e) => switch (this) {
    WaitlistFilter.all => true,
    WaitlistFilter.offered => e.offered,
    WaitlistFilter.waiting => !e.offered,
  };
}

class WaitlistFilterChoice extends Notifier<WaitlistFilter> {
  @override
  WaitlistFilter build() => WaitlistFilter.all;
  void set(WaitlistFilter f) => state = f;
}

final waitlistFilterProvider =
    NotifierProvider<WaitlistFilterChoice, WaitlistFilter>(
      WaitlistFilterChoice.new,
    );

class WaitlistQuery extends Notifier<String> {
  @override
  String build() => '';
  void set(String q) => state = q;
}

/// What is typed in the search. The list is short and already loaded, so it is searched here, as the person types.
final waitlistQueryProvider = NotifierProvider<WaitlistQuery, String>(
  WaitlistQuery.new,
);

class WaitlistArtistChoice extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? id) => state = id;
}

/// The artist whose line is shown; null shows everyone's.
final waitlistArtistProvider = NotifierProvider<WaitlistArtistChoice, String?>(
  WaitlistArtistChoice.new,
);

/// The artists people wait for, by name, for the artist filter.
final waitlistArtistsProvider = Provider<List<(String, String)>>((ref) {
  final entries = ref.watch(waitlistProvider).value ?? const [];
  final names = <String, String>{
    for (final e in entries)
      if (e.artistId != null && (e.artistName ?? '').isNotEmpty)
        e.artistId!: e.artistName!,
  };
  return [for (final n in names.entries) (n.value, n.key)]
    ..sort((a, b) => a.$1.compareTo(b.$1));
});

/// The entries on screen: the filters and the search applied. Null until the list has loaded.
final visibleWaitlistProvider = Provider<List<WaitlistEntry>?>((ref) {
  final entries = ref.watch(waitlistProvider).value;
  if (entries == null) return null;
  final filter = ref.watch(waitlistFilterProvider);
  final query = ref.watch(waitlistQueryProvider);
  final artist = ref.watch(waitlistArtistProvider);
  return [
    for (final e in entries)
      // Someone who waits for any artist is in every artist's line.
      if (filter.takes(e) &&
          (artist == null || e.artistId == null || e.artistId == artist) &&
          waitlistMatches(e, query))
        e,
  ];
});

class SelectedWaitlistEntry extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? id) => state = id;
}

/// On a computer the entry opens beside the list; this is the one it shows.
final selectedWaitlistEntryProvider =
    NotifierProvider<SelectedWaitlistEntry, String?>(
      SelectedWaitlistEntry.new,
    );

/// Picks [entryId] for a link to it from another page. What was searched or filtered in the list before is cleared, so
/// it cannot hide the entry.
void pickWaitlistEntry(WidgetRef ref, String entryId) {
  ref.read(waitlistQueryProvider.notifier).set('');
  ref.read(waitlistFilterProvider.notifier).set(WaitlistFilter.all);
  ref.read(waitlistArtistProvider.notifier).set(null);
  ref.read(selectedWaitlistEntryProvider.notifier).set(entryId);
}

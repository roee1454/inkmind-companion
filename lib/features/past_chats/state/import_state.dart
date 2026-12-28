import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_error.dart';
import '../../chats/state/chats_state.dart';
import '../../onboarding/state/setup_state.dart';
import '../data/import_batches.dart';
import '../data/past_chats_file.dart';
import '../data/past_chats_repository.dart';
import '../logic/import_choice.dart';
import 'past_chats_state.dart';

enum ImportStep { file, range, chats, sending, done }

/// Bringing the studio's WhatsApp history in: the file, how far back, which chats, and the sending.
class ImportState {
  const ImportState({
    this.step = ImportStep.file,
    this.reading = false,
    this.error,
    this.file,
    this.ranges = const [],
    this.range,
    this.candidates = const [],
    this.picks = const {},
    this.sent = 0,
    this.progress = 0,
    this.total = 0,
    this.joined = 0,
  });

  final ImportStep step;

  /// The file is being read.
  final bool reading;

  /// What went wrong with the file, or with the sending.
  final String? error;
  final PastChatsFile? file;
  final List<ImportRange> ranges;
  final ImportRange? range;

  /// The chats of the range.
  final List<ImportCandidate> candidates;

  /// What staff ticked or unticked by hand, by phone. The rest follow [ImportCandidate.likely].
  final Map<String, bool> picks;

  /// While sending: how many chats are on the server, of [total], and 0 to 1 of the way by size.
  final int sent;
  final double progress;
  final int total;

  /// Of the sent ones, those that show above a conversation that is already here.
  final int joined;

  bool picked(ImportCandidate c) => picks[c.chat.phone] ?? c.likely;
  List<ImportCandidate> get chosen => [for (final c in candidates) if (picked(c)) c];

  ImportState copyWith({
    ImportStep? step,
    bool? reading,
    String? Function()? error,
    ImportRange? range,
    List<ImportCandidate>? candidates,
    Map<String, bool>? picks,
    int? sent,
    double? progress,
    int? total,
    int? joined,
  }) => ImportState(
    step: step ?? this.step,
    reading: reading ?? this.reading,
    error: error == null ? this.error : error(),
    file: file,
    ranges: ranges,
    range: range ?? this.range,
    candidates: candidates ?? this.candidates,
    picks: picks ?? this.picks,
    sent: sent ?? this.sent,
    progress: progress ?? this.progress,
    total: total ?? this.total,
    joined: joined ?? this.joined,
  );
}

/// Kept while the app is open, so leaving the page neither stops the sending nor forgets what was chosen.
final importProvider = NotifierProvider<ImportController, ImportState>(ImportController.new);

class ImportController extends Notifier<ImportState> {
  List<ImportBatch> _batches = const [];

  /// The first batch that is not on the server yet.
  int _next = 0;

  @override
  ImportState build() => const ImportState();

  /// Reads the file [pick] answers with, and goes on to how far back. Nothing changes when none was picked.
  Future<void> open(Future<Uint8List?> Function() pick) async {
    if (state.reading) return;
    try {
      final bytes = await pick();
      if (bytes == null) return;
      state = const ImportState(reading: true);
      final file = await readPastChatsFile(bytes);
      final ranges = rangesOf(file, DateTime.now());
      state = ImportState(step: ImportStep.range, file: file, ranges: ranges, range: usualRange(ranges));
    } on PastChatsFileError catch (e) {
      state = ImportState(error: e.message);
    } on Object {
      state = const ImportState(error: 'לא הצלחנו לקרוא את הקובץ. נסו לבחור אותו שוב.');
    }
  }

  void setRange(ImportRange range) => state = state.copyWith(range: range);

  /// A month of the person's own, in place of the ranges offered.
  void setMonth(DateTime month) => setRange(rangeFrom(state.file!, month));

  void toChats() => state = state.copyWith(step: ImportStep.chats, candidates: candidatesOf(state.file!, state.range!.from));

  /// One step back; from the range, to picking a file.
  void back() => state = state.step == ImportStep.chats ? state.copyWith(step: ImportStep.range) : const ImportState();

  void pick(Iterable<ImportCandidate> chats, {required bool on}) =>
      state = state.copyWith(picks: {...state.picks, for (final c in chats) c.chat.phone: on});

  /// Sends the chosen chats. After a failure it goes on from the call that failed.
  Future<void> send() async {
    if (state.step != ImportStep.sending) {
      final chosen = state.chosen;
      _batches = importBatches([for (final c in chosen) c.chat]);
      _next = 0;
      state = state.copyWith(step: ImportStep.sending, total: chosen.length, sent: 0, progress: 0, joined: 0);
    }
    state = state.copyWith(error: () => null);
    final size = _batches.fold(0, (n, b) => n + b.size);
    try {
      while (_next < _batches.length) {
        final batch = _batches[_next];
        final joined = await ref.read(pastChatsRepositoryProvider).bring(batch);
        _next++;
        state = state.copyWith(sent: state.sent + batch.finished, progress: state.progress + batch.size / size, joined: state.joined + joined);
      }
    } on AppError catch (e) {
      state = state.copyWith(error: () => e.message);
      return;
    }
    _batches = const [];
    // The file is let go; only the numbers are left to tell.
    state = ImportState(step: ImportStep.done, total: state.total, joined: state.joined);
    ref
      ..invalidate(setupProvider)
      ..invalidate(pastChatsProvider)
      ..invalidate(pastCountProvider);
    // The rows of people who already write here know now that there is history above them.
    if (state.joined > 0) await ref.read(chatListProvider.notifier).refresh();
  }

  void finish() => state = const ImportState();
}

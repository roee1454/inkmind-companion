import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_error.dart';
import '../../bot_cards/data/bot_card_models.dart' show EstimateTerms;
import '../../bot_cards/state/bot_cards_state.dart' show botCardsProvider;
import '../../calendar/data/calendar_models.dart' show Appointment, ApptKind;
import '../../calendar/state/calendar_state.dart' show calendarDataProvider, relatedAppointmentsProvider;
import '../data/project_models.dart';
import '../data/projects_repository.dart';

/// The stage chips. "ייעוץ" covers both consultation stages.
enum ProjectFilter {
  all('הכל'),
  awaitingClose('ממתינים לסגירה'),
  inquiry('פנייה'),
  consultation('ייעוץ'),
  quoted('הצעת מחיר'),
  booked('נקבע סשן'),
  inProgress('בעבודה'),
  completed('הושלמו'),
  lost('אבודים');

  const ProjectFilter(this.label);
  final String label;

  /// The stage chips. "Waiting to be closed" is about a session, not a stage, so no stage matches it: see [matchesRow].
  bool matches(String stage) => switch (this) {
    ProjectFilter.all => true,
    ProjectFilter.awaitingClose => false,
    ProjectFilter.inquiry => stage == 'inquiry',
    ProjectFilter.consultation => stage == 'consultation_scheduled' || stage == 'consultation_done',
    ProjectFilter.quoted => stage == 'quoted',
    ProjectFilter.booked => stage == 'booked',
    ProjectFilter.inProgress => stage == 'in_progress',
    ProjectFilter.completed => stage == 'completed',
    ProjectFilter.lost => stage == 'lost',
  };

  bool matchesRow(ProjectRow p) => this == ProjectFilter.awaitingClose ? p.awaitingClose != null : matches(p.stage);
}

/// The board as last loaded. [offline] means the last refresh failed and this is what was kept from before.
class BoardState {
  const BoardState({required this.board, this.offline = false});
  final ProjectBoard board;
  final bool offline;
}

class ProjectQuery extends Notifier<String> {
  @override
  String build() => '';
  void set(String v) => state = v;
}

class ProjectFilterChoice extends Notifier<ProjectFilter> {
  @override
  ProjectFilter build() => ProjectFilter.all;
  void set(ProjectFilter f) => state = f;
}

/// 0 is the projects tab, 1 the customers who never asked to book.
class ProjectsTab extends Notifier<int> {
  @override
  int build() => 0;
  void set(int i) => state = i;
}

/// On a wide screen the project opens beside the list; this is the one it shows.
class SelectedProject extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? id) => state = id;
}

final projectQueryProvider = NotifierProvider<ProjectQuery, String>(ProjectQuery.new);
final projectFilterProvider = NotifierProvider<ProjectFilterChoice, ProjectFilter>(ProjectFilterChoice.new);
final projectsTabProvider = NotifierProvider<ProjectsTab, int>(ProjectsTab.new);
final selectedProjectProvider = NotifierProvider<SelectedProject, String?>(SelectedProject.new);

// A failed first load shows its own retry button, so Riverpod must not keep retrying behind it.
final projectBoardProvider = AsyncNotifierProvider<ProjectBoardController, BoardState>(ProjectBoardController.new, retry: (_, _) => null);

class ProjectBoardController extends AsyncNotifier<BoardState> {
  ProjectsRepository get _repo => ref.read(projectsRepositoryProvider);

  @override
  Future<BoardState> build() async => BoardState(board: await _repo.board());

  /// Reloads without blanking the list; a failure keeps what is shown and marks it offline.
  Future<void> refresh() async {
    final previous = state.value;
    try {
      state = AsyncData(BoardState(board: await _repo.board()));
    } on AppError catch (e) {
      if (previous == null) {
        state = AsyncError(e, StackTrace.current);
      } else if (e.code == AppError.network.code || (e.status ?? 0) >= 500) {
        state = AsyncData(BoardState(board: previous.board, offline: true));
      }
    }
  }

  /// Retry after a failed first load.
  Future<void> retry() async {
    state = const AsyncLoading();
    ref.invalidateSelf();
    await future.catchError((_) => const BoardState(board: ProjectBoard(projects: [], leads: [])));
  }
}

String _digits(String s) => s.replaceAll(RegExp(r'\D'), '');

bool _matches(ProjectRow p, String q) {
  if (q.isEmpty) return true;
  final text = q.toLowerCase();
  if (p.title.toLowerCase().contains(text) || (p.customerName ?? '').toLowerCase().contains(text) || (p.staffName ?? '').toLowerCase().contains(text)) return true;
  final d = _digits(q);
  return d.length >= 3 && _digits(p.customerPhone).contains(d);
}

/// The projects after the stage chip and the search. Null while loading. The board is small, so both run here.
final visibleProjectsProvider = Provider<List<ProjectRow>?>((ref) {
  final board = ref.watch(projectBoardProvider).value;
  if (board == null) return null;
  final filter = ref.watch(projectFilterProvider);
  final query = ref.watch(projectQueryProvider).trim();
  return [for (final p in board.board.projects) if (filter.matchesRow(p) && _matches(p, query)) p];
});

/// How many projects have a started session waiting to be closed. Zero while loading.
final awaitingCloseCountProvider = Provider<int>((ref) {
  final board = ref.watch(projectBoardProvider).value;
  return board == null ? 0 : board.board.projects.where((p) => p.awaitingClose != null).length;
});

/// Project titles by id, for the screens that only know an appointment's project id (the calendar). Empty until the board loads.
final projectTitlesProvider = Provider<Map<String, String>>((ref) {
  final board = ref.watch(projectBoardProvider).value;
  return board == null ? const {} : {for (final p in board.board.projects) p.projectId: p.title};
});

/// The customers without a project, after the search.
final visibleLeadsProvider = Provider<List<LeadRow>?>((ref) {
  final board = ref.watch(projectBoardProvider).value;
  if (board == null) return null;
  final query = ref.watch(projectQueryProvider).trim().toLowerCase();
  final d = _digits(query);
  return [
    for (final l in board.board.leads)
      if (query.isEmpty || (l.name ?? '').toLowerCase().contains(query) || (d.length >= 3 && _digits(l.phone).contains(d))) l,
  ];
});

/// One project, fresh each time its panel opens.
final projectDetailProvider = FutureProvider.autoDispose.family<ProjectDetail, String>(
  (ref, id) => ref.watch(projectsRepositoryProvider).details(id),
  retry: (_, _) => null,
);

/// The project's money.
final projectFinanceProvider = FutureProvider.autoDispose.family<ProjectFinance, String>(
  (ref, id) => ref.watch(projectsRepositoryProvider).finance(id),
  retry: (_, _) => null,
);

/// The actions the server allows on a project. Each one throws an [AppError] for the sheet to show, and on success refreshes
/// the project, its money and the board, since a project's stage and balance are derived from what happened.
class ProjectActions {
  ProjectActions(this._ref);
  final Ref _ref;

  ProjectsRepository get _repo => _ref.read(projectsRepositoryProvider);

  /// A session was closed (from the calendar or from here): the project's money, stage and "waiting to be closed" changed.
  void sessionClosed() => _changed();

  /// An appointment went to another artist and took its project along (from the calendar): the board names the artist.
  void artistChanged() => _changed();

  /// Hands the project to another artist. Its open appointments may go along, so the calendar is loaded again.
  Future<ProjectArtistMove> moveToArtist(
    String id, {
    required String staffId,
    bool moveAppointments = true,
    bool allowException = false,
    bool notifyCustomer = false,
  }) async {
    final r = await _repo.moveToArtist(id, staffId: staffId, moveAppointments: moveAppointments, allowException: allowException, notifyCustomer: notifyCustomer);
    _changed();
    if (r.appointments > 0) _ref.invalidate(calendarDataProvider);
    return r;
  }

  /// Books a session for the project (`POST /appointments` with the project's id, confirmed): its stage moves to booked, and
  /// the project, the board and the calendar are loaded again.
  Future<Appointment> bookSession({
    required String projectId,
    required String customerId,
    required String staffId,
    required DateTime start,
    required int minutes,
    bool allowException = false,
  }) async {
    final created = await _ref.read(calendarDataProvider.notifier).create(
      customerId: customerId,
      staffId: staffId,
      start: start,
      minutes: minutes,
      kind: ApptKind.session,
      projectId: projectId,
      allowException: allowException,
    );
    _changed();
    _ref.invalidate(calendarDataProvider);
    return created;
  }

  void _changed() {
    _ref.invalidate(projectDetailProvider);
    _ref.invalidate(projectFinanceProvider);
    _ref.invalidate(relatedAppointmentsProvider);
    _ref.read(projectBoardProvider.notifier).refresh();
  }

  Future<void> edit(String id, ProjectEdit edit) async {
    await _repo.update(id, edit);
    _changed();
  }

  /// Sends the estimate to the customer. A decision card that waited for it is answered with it.
  Future<void> sendEstimate(String id, EstimateTerms terms) async {
    await _repo.sendEstimate(id, terms);
    _changed();
    if (_ref.exists(botCardsProvider)) _ref.read(botCardsProvider.notifier).refresh();
  }

  Future<void> markLost(String id, {required String reason, String? note}) async {
    await _repo.markLost(id, reason: reason, note: note);
    _changed();
  }

  Future<void> complete(String id) async {
    await _repo.complete(id);
    _changed();
  }

  Future<void> reopen(String id) async {
    await _repo.reopen(id);
    _changed();
  }

  /// Files an appointment of this customer under [projectId].
  Future<void> attach(String projectId, String appointmentId) async {
    await _repo.attach(projectId, appointmentId);
    _changed();
  }

  /// Moves an appointment into a project of its own and returns that project's id.
  Future<String> split(String appointmentId) async {
    final id = await _repo.split(appointmentId);
    _changed();
    return id;
  }
}

final projectActionsProvider = Provider<ProjectActions>(ProjectActions.new);

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session.dart';
import '../../../core/auth/session_controller.dart';
import '../../../core/errors/app_error.dart';
import '../data/team_models.dart';
import '../data/team_repository.dart';
import '../logic/team_format.dart';

// A failed first load shows its own retry button, so Riverpod must not keep retrying behind it.
final teamListProvider = AsyncNotifierProvider<TeamController, TeamSnapshot>(TeamController.new, retry: (_, _) => null);

/// The signed-in member's own picture: their Google account's while it is connected, otherwise none (initials show).
final myAvatarUrlProvider = FutureProvider.autoDispose<String?>((ref) async {
  final session = ref.watch(sessionProvider);
  if (session is! SignedIn) return null;
  try {
    return (await ref.read(teamRepositoryProvider).get(session.staff.id)).avatarUrl;
  } on AppError {
    return null;
  }
});

class TeamController extends AsyncNotifier<TeamSnapshot> {
  @override
  Future<TeamSnapshot> build() async => TeamSnapshot(members: _sorted(await ref.read(teamRepositoryProvider).list()));

  static List<TeamMember> _sorted(List<TeamMember> l) => [...l]..sort((a, b) => a.name.compareTo(b.name));

  /// Reloads without blanking the list; a failure keeps what is shown and marks it offline.
  Future<void> refresh() async {
    final previous = state.value;
    try {
      state = AsyncData(TeamSnapshot(members: _sorted(await ref.read(teamRepositoryProvider).list())));
    } on AppError catch (e) {
      if (previous == null) {
        state = AsyncError(e, StackTrace.current);
      } else if (e.code == AppError.network.code || (e.status ?? 0) >= 500) {
        state = AsyncData(TeamSnapshot(members: previous.members, offline: true));
      }
    }
  }

  /// Retry after a failed first load.
  Future<void> retry() async {
    state = const AsyncLoading();
    ref.invalidateSelf();
    await future.catchError((_) => const TeamSnapshot(members: []));
  }

  void _put(List<TeamMember> Function(List<TeamMember>) change) {
    final cur = state.value;
    if (cur == null) return;
    state = AsyncData(TeamSnapshot(members: _sorted(change(cur.members)), offline: cur.offline));
  }

  TeamMember? _find(String id) => state.value?.members.where((m) => m.id == id).firstOrNull;

  /// Saves what is given and shows the answer. Throws [AppError] (`last_owner`, `forbidden`, a field message) so the caller can say it.
  Future<TeamMember> save(
    String id, {
    String? name,
    String? phone,
    String? portfolioUrl,
    StaffRole? role,
    bool? active,
    List<WorkWindow>? workHours,
    bool? notificationsEnabled,
    NotificationLevel? notificationLevel,
  }) async {
    final saved = await ref
        .read(teamRepositoryProvider)
        .update(
          id,
          name: name,
          phone: phone,
          portfolioUrl: portfolioUrl,
          role: role,
          active: active,
          workHours: workHours,
          notificationsEnabled: notificationsEnabled,
          notificationLevel: notificationLevel,
        );
    final member = saved.copyWith(calendarConnected: _find(id)?.calendarConnected ?? false);
    _put((l) => [for (final m in l) m.id == id ? member : m]);
    return member;
  }

  /// Invites a new member; the link in the result is shown once.
  Future<MemberInvite> invite({required String name, required String email, required StaffRole role}) async {
    final (member, invite) = await ref.read(teamRepositoryProvider).invite(name: name, email: email, role: role);
    _put((l) => [...l, member]);
    return invite;
  }

  Future<MemberInvite> resend(String id) => ref.read(teamRepositoryProvider).resendInvite(id);

  Future<void> remove(String id) async {
    await ref.read(teamRepositoryProvider).remove(id);
    _put((l) => [for (final m in l) if (m.id != id) m]);
  }
}

class TeamQuery extends Notifier<String> {
  @override
  String build() => '';
  void set(String v) => state = v;
}

class TeamFilterChoice extends Notifier<TeamFilter> {
  @override
  TeamFilter build() => TeamFilter.all;
  void set(TeamFilter f) => state = f;
}

final teamQueryProvider = NotifierProvider<TeamQuery, String>(TeamQuery.new);
final teamFilterProvider = NotifierProvider<TeamFilterChoice, TeamFilter>(TeamFilterChoice.new);

/// The members after the filter and the search box. Null while loading.
final visibleMembersProvider = Provider<List<TeamMember>?>((ref) {
  final snapshot = ref.watch(teamListProvider).value;
  if (snapshot == null) return null;
  final filter = ref.watch(teamFilterProvider);
  final query = ref.watch(teamQueryProvider);
  final me = ref.watch(teamViewerProvider).id;
  final shown = [for (final m in snapshot.members) if (filter.matches(m) && matchesQuery(m, query)) m];
  // The signed-in member comes first; everyone else keeps the alphabetical order of the loaded list.
  return [...shown.where((m) => m.id == me), ...shown.where((m) => m.id != me)];
});

/// One member from the loaded list (the details sheet watches it so it follows an edit).
final memberProvider = Provider.family<TeamMember?, String>(
  (ref, id) => ref.watch(teamListProvider).value?.members.where((m) => m.id == id).firstOrNull,
);

/// Who is looking: what they may change on this page.
class TeamViewer {
  const TeamViewer({required this.id, required this.isAdmin});
  final String? id;
  final bool isAdmin;
}

final teamViewerProvider = Provider<TeamViewer>((ref) {
  final session = ref.watch(sessionProvider);
  return session is SignedIn ? TeamViewer(id: session.staff.id, isAdmin: session.staff.isAdmin) : const TeamViewer(id: null, isAdmin: false);
});

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inkmind_api/inkmind_api.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/api/problem_mapper.dart';
import 'team_models.dart';

/// Everything the team screen asks the server. The screen never sees the generated DTOs.
class TeamRepository {
  TeamRepository(this._api);
  final InkmindApi _api;

  StaffApi get _staff => _api.getStaffApi();

  /// Every member by name, with who has connected a Google calendar filled in.
  Future<List<TeamMember>> list() => guard(() async {
    final members = (await _staff.staffControllerList()).data!;
    final connected = await _connectedCalendars();
    return [for (final m in members) _member(m, connected.contains(m.id))];
  });

  Future<TeamMember> get(String id) => guard(() async => _member((await _staff.staffControllerGet(id: id)).data!, false));

  /// Saves only what is given. Role and status are for admins; the server answers 403 to anyone else.
  Future<TeamMember> update(
    String id, {
    String? name,
    String? phone,
    String? portfolioUrl,
    StaffRole? role,
    bool? active,
    List<WorkWindow>? workHours,
    bool? notificationsEnabled,
    NotificationLevel? notificationLevel,
  }) => guard(
    () async => _member(
      (await _staff.staffControllerUpdate(
        id: id,
        updateStaffDto: UpdateStaffDto(
          name: name,
          phone: phone,
          portfolioUrl: portfolioUrl,
          role: role == null ? null : UpdateStaffDtoRoleEnum.values.firstWhere((e) => e.value == role.name),
          active: active,
          workHours: workHours == null
              ? null
              : [
                  for (final w in workHours)
                    UpdateStaffDtoWorkHoursInner(dayOfWeek: w.dayOfWeek, startTime: WorkWindow.format(w.start), endTime: WorkWindow.format(w.end)),
                ],
          notificationsEnabled: notificationsEnabled,
          notificationLevel: notificationLevel == null
              ? null
              : UpdateStaffDtoNotificationLevelEnum.values.firstWhere((e) => e.value == notificationLevel.name),
        ),
      )).data!,
      false,
    ),
  );

  /// Creates the account and mails the invite. The link in the answer is shown once: the server keeps only its hash.
  Future<(TeamMember, MemberInvite)> invite({required String name, required String email, required StaffRole role}) => guard(() async {
    final result = (await _staff.staffControllerCreate(
      createStaffDto: CreateStaffDto(name: name, email: email, role: CreateStaffDtoRoleEnum.values.firstWhere((e) => e.value == role.name)),
    )).data!;
    final s = result.staff;
    final member = TeamMember(
      id: s.id,
      name: s.name,
      email: s.email,
      phone: s.phone,
      role: _role(s.role.value),
      active: s.active,
      portfolioUrl: s.portfolioUrl,
      avatarUrl: s.avatarUrl,
      workHours: [for (final w in s.workHours) _window(w.dayOfWeek, w.startTime, w.endTime)],
      invitePending: s.invitePending,
      inviteExpiresAt: s.inviteExpiresAt,
      createdAt: s.createdAt,
      notificationsEnabled: s.notificationsEnabled,
      notificationLevel: _level(s.notificationLevel.value),
    );
    return (member, MemberInvite(inviteUrl: result.inviteUrl, emailSent: result.emailSent));
  });

  /// A new link for a member who has not accepted yet.
  Future<MemberInvite> resendInvite(String id) => guard(() async {
    final r = (await _staff.staffControllerResendInvite(id: id)).data!;
    return MemberInvite(inviteUrl: r.inviteUrl, emailSent: r.emailSent);
  });

  /// Deletes the member. The server refuses (`last_owner`) while they are the only active owner.
  Future<void> remove(String id) => guard(() async => _staff.staffControllerRemove(id: id));

  Future<Set<String>> _connectedCalendars() async {
    try {
      final all = (await _api.getGoogleCalendarApi().googleCalendarControllerConnections()).data!;
      return {for (final c in all) c.staffId};
    } catch (_) {
      // Who is connected is a detail of the page, not a reason to hide the team.
      return const {};
    }
  }

  static StaffRole _role(String value) => StaffRole.values.firstWhere((r) => r.name == value, orElse: () => StaffRole.staff);

  /// A level a newer server adds reads as the widest one: the list then shows whatever the server sends.
  static NotificationLevel _level(String value) =>
      NotificationLevel.values.firstWhere((l) => l.name == value, orElse: () => NotificationLevel.everything);

  static WorkWindow _window(int day, String start, String end) =>
      WorkWindow(dayOfWeek: day, start: WorkWindow.parse(start), end: WorkWindow.parse(end));

  static TeamMember _member(StaffDtoOutput s, bool calendarConnected) => TeamMember(
    id: s.id,
    name: s.name,
    email: s.email,
    phone: s.phone,
    role: _role(s.role.value),
    active: s.active,
    portfolioUrl: s.portfolioUrl,
    avatarUrl: s.avatarUrl,
    workHours: [for (final w in s.workHours) _window(w.dayOfWeek, w.startTime, w.endTime)],
    invitePending: s.invitePending,
    inviteExpiresAt: s.inviteExpiresAt,
    createdAt: s.createdAt,
    calendarConnected: calendarConnected,
    notificationsEnabled: s.notificationsEnabled,
    notificationLevel: _level(s.notificationLevel.value),
  );
}

final teamRepositoryProvider = Provider<TeamRepository>((ref) => TeamRepository(ref.watch(apiClientProvider).api));

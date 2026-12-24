import 'dart:async';

import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/team/data/team_models.dart';
import 'package:companion/features/team/data/team_repository.dart';
import 'package:companion/features/team/screens/team_screen.dart';
import 'package:companion/features/team/state/team_state.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart' show Desk, DeskScope;
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

TeamMember member(
  String id,
  String name, {
  StaffRole role = StaffRole.staff,
  bool active = true,
  bool invited = false,
  String? phone = '052-1112233',
  bool calendar = false,
  List<WorkWindow> hours = const [],
  bool notifications = true,
  NotificationLevel level = NotificationLevel.everything,
}) => TeamMember(
  id: id,
  name: name,
  email: '$id@inkmindtattoos.com',
  phone: phone,
  role: role,
  active: active,
  portfolioUrl: 'https://inkmindtattoos.com',
  avatarUrl: null,
  workHours: hours,
  invitePending: invited,
  inviteExpiresAt: invited ? DateTime.now().add(const Duration(days: 5)) : null,
  createdAt: DateTime.utc(2026, 1, 1),
  calendarConnected: calendar,
  notificationsEnabled: notifications,
  notificationLevel: level,
);

WorkWindow window(int day, int from, int to) => WorkWindow(dayOfWeek: day, start: TimeOfDay(hour: from, minute: 0), end: TimeOfDay(hour: to, minute: 0));

/// The studio as the tests see it: an owner, an admin, two staff (one switched off) and one invite waiting.
List<TeamMember> sampleTeam() => [
  member('owner', 'רואי חיילי', role: StaffRole.owner, calendar: true, hours: [window(0, 10, 19), window(1, 10, 19)]),
  member('admin', 'יובל אברהם', role: StaffRole.admin, calendar: true),
  member('michal', 'מיכל לוי', calendar: true),
  member('noam', 'נועם דור', active: false),
  member('lior', 'ליאור כהן', invited: true, phone: null),
];

/// In-memory server: records what the screen asked and answers like the real one (last owner, taken e-mail).
class FakeTeamRepository implements TeamRepository {
  FakeTeamRepository({List<TeamMember>? members, this.listError, this.updateError, this.gate}) : members = members ?? sampleTeam();

  List<TeamMember> members;

  /// Thrown by [list] while set.
  AppError? listError;

  /// Thrown by [update] while set.
  AppError? updateError;

  /// [list] waits for it: the loading state stays on screen until the test completes it.
  Completer<void>? gate;

  final calls = <String>[];
  var _seq = 0;

  @override
  Future<List<TeamMember>> list() async {
    calls.add('list');
    if (gate != null) await gate!.future;
    if (listError != null) throw listError!;
    return [...members];
  }

  @override
  Future<TeamMember> get(String id) async => members.firstWhere((m) => m.id == id);

  @override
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
  }) async {
    calls.add(
      'update $id name=$name phone=$phone portfolio=$portfolioUrl role=${role?.name} active=$active'
      '${workHours == null ? '' : ' hours=${workHours.map((w) => '${w.dayOfWeek}:${WorkWindow.format(w.start)}-${WorkWindow.format(w.end)}').join(',')}'}'
      '${notificationsEnabled == null ? '' : ' notifications=$notificationsEnabled'}'
      '${notificationLevel == null ? '' : ' level=${notificationLevel.name}'}',
    );
    if (updateError != null) throw updateError!;
    final m = members.firstWhere((m) => m.id == id);
    final leaves = m.role == StaffRole.owner && m.active && ((role ?? m.role) != StaffRole.owner || active == false);
    if (leaves && !members.any((o) => o.id != id && o.role == StaffRole.owner && o.active)) {
      throw const AppError(code: 'last_owner', message: 'חייב להישאר לפחות בעלים פעיל אחד בסטודיו.', status: 409);
    }
    final next = TeamMember(
      id: m.id,
      name: name ?? m.name,
      email: m.email,
      phone: phone ?? m.phone,
      role: role ?? m.role,
      active: active ?? m.active,
      portfolioUrl: portfolioUrl ?? m.portfolioUrl,
      avatarUrl: m.avatarUrl,
      workHours: workHours ?? m.workHours,
      invitePending: m.invitePending,
      inviteExpiresAt: m.inviteExpiresAt,
      createdAt: m.createdAt,
      notificationsEnabled: notificationsEnabled ?? m.notificationsEnabled,
      notificationLevel: notificationLevel ?? m.notificationLevel,
    );
    members = [for (final x in members) x.id == id ? next : x];
    return next;
  }

  @override
  Future<(TeamMember, MemberInvite)> invite({required String name, required String email, required StaffRole role}) async {
    calls.add('invite $name $email ${role.name}');
    if (members.any((m) => m.email == email)) throw const AppError(code: 'email_taken', message: 'כתובת אימייל זו כבר קיימת במערכת.', status: 409);
    final id = 'new${++_seq}';
    final created = TeamMember(
      id: id,
      name: name,
      email: email,
      phone: null,
      role: role,
      active: true,
      portfolioUrl: null,
      avatarUrl: null,
      workHours: const [],
      invitePending: true,
      inviteExpiresAt: DateTime.now().add(const Duration(days: 7)),
      createdAt: DateTime.now(),
    );
    members = [...members, created];
    return (created, MemberInvite(inviteUrl: 'https://app.inkmind.test/invite?token=t$_seq', emailSent: true));
  }

  @override
  Future<MemberInvite> resendInvite(String id) async {
    calls.add('resend $id');
    return MemberInvite(inviteUrl: 'https://app.inkmind.test/invite?token=again', emailSent: false);
  }

  @override
  Future<void> remove(String id) async {
    calls.add('remove $id');
    members = [for (final m in members) if (m.id != id) m];
  }
}

/// Pumps the team screen on a phone-sized view, in Hebrew, signed in as [viewerId] (an admin unless [admin] is false).
Future<ProviderContainer> pumpTeam(
  WidgetTester tester,
  FakeTeamRepository repo, {
  String viewerId = 'owner',
  bool admin = true,
  Size size = const Size(390, 844),
  bool settle = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      teamRepositoryProvider.overrideWithValue(repo),
      teamViewerProvider.overrideWithValue(TeamViewer(id: viewerId, isAdmin: admin)),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('he'),
        supportedLocales: const [Locale('he')],
        localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
        // The computer's frame says that its pages are in the card look, for the dialogs over them too.
        builder: (_, child) => DeskScope(desk: size.width >= Breakpoints.desktop ? Desk.page : Desk.none, child: child!),
        home: const TeamScreen(),
      ),
    ),
  );
  if (settle) await settleTeam(tester);
  return container;
}

/// Skeletons pulse forever, so pumpAndSettle would never return: advance a fixed time instead.
Future<void> settleTeam(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

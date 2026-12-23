import 'package:companion/core/api/api_client.dart';
import 'package:companion/core/api/mock/mock_api_adapter.dart';
import 'package:companion/core/api/session_tokens.dart';
import 'package:companion/core/config/app_config.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/team/data/team_models.dart';
import 'package:companion/features/team/data/team_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  TeamRepository repo() {
    final client = ApiClient(
      config: const AppConfig(apiBaseUrl: 'http://unused', useMockApi: true),
      session: const NoSession(),
      adapter: MockApiAdapter(latency: Duration.zero),
    );
    return TeamRepository(client.api);
  }

  Future<AppError> failure(Future<void> Function() call) async {
    try {
      await call();
    } on AppError catch (e) {
      return e;
    }
    throw StateError('expected the call to fail');
  }

  test('lists the seeded team with who connected a Google calendar', () async {
    final team = await repo().list();
    expect(team.length, 4);
    expect(team.where((m) => m.calendarConnected).map((m) => m.name), containsAll(['רואי חיילי', 'יובל אברהם', 'מיכל לוי']));
    expect(team.firstWhere((m) => m.name == 'נועם דור').calendarConnected, isFalse);
    final owner = team.firstWhere((m) => m.role == StaffRole.owner);
    expect(owner.workHours, hasLength(5));
    expect(owner.status, MemberStatus.active);
  });

  test('an invite creates a pending member and gives the link once', () async {
    final r = repo();
    final (member, invite) = await r.invite(name: 'דנה פרידמן', email: 'Dana@InkmindTattoos.com', role: StaffRole.admin);
    expect(member.status, MemberStatus.invited);
    expect(member.role, StaffRole.admin);
    expect(member.email, 'dana@inkmindtattoos.com');
    expect(invite.inviteUrl, contains('/invite?token='));
    expect((await r.list()).length, 5);
    expect((await failure(() => r.invite(name: 'שוב', email: 'dana@inkmindtattoos.com', role: StaffRole.staff))).code, 'email_taken');
  });

  test('a new link can be requested only while the invite is pending', () async {
    final r = repo();
    final (member, first) = await r.invite(name: 'דנה', email: 'dana@inkmindtattoos.com', role: StaffRole.staff);
    final again = await r.resendInvite(member.id);
    expect(again.inviteUrl, isNot(first.inviteUrl));
    expect((await failure(() => r.resendInvite('mock-staff-2'))).code, 'invite_not_pending');
  });

  test('role and status change, and the last active owner is protected', () async {
    final r = repo();
    final promoted = await r.update('mock-staff-3', role: StaffRole.admin);
    expect(promoted.role, StaffRole.admin);
    final off = await r.update('mock-staff-4', active: false);
    expect(off.status, MemberStatus.inactive);
    expect((await failure(() => r.update('mock-staff-owner', active: false))).code, 'last_owner');
    expect((await failure(() => r.update('mock-staff-owner', role: StaffRole.admin))).code, 'last_owner');
    expect((await failure(() => r.remove('mock-staff-owner'))).code, 'last_owner');
    // With a second owner the first may step down.
    await r.update('mock-staff-2', role: StaffRole.owner);
    expect((await r.update('mock-staff-owner', role: StaffRole.admin)).role, StaffRole.admin);
  });

  test('each member carries their notification choice, and a change of it is kept', () async {
    final r = repo();
    final team = await r.list();
    final quiet = team.firstWhere((m) => m.id == 'mock-staff-4');
    expect((quiet.notificationsEnabled, quiet.notificationLevel), (false, NotificationLevel.system));
    expect(team.firstWhere((m) => m.id == 'mock-staff-3').notificationLevel, NotificationLevel.mine);
    expect(team.firstWhere((m) => m.role == StaffRole.owner).notificationLevel, NotificationLevel.everything);

    final changed = await r.update('mock-staff-4', notificationsEnabled: true, notificationLevel: NotificationLevel.mine);
    expect((changed.notificationsEnabled, changed.notificationLevel), (true, NotificationLevel.mine));
    final again = (await r.list()).firstWhere((m) => m.id == 'mock-staff-4');
    expect((again.notificationsEnabled, again.notificationLevel), (true, NotificationLevel.mine));
    // A change of something else leaves the choice as it was.
    expect((await r.update('mock-staff-4', name: 'נועם')).notificationLevel, NotificationLevel.mine);
  });

  test('deleting removes the member', () async {
    final r = repo();
    await r.remove('mock-staff-4');
    expect((await r.list()).map((m) => m.id), isNot(contains('mock-staff-4')));
    expect((await failure(() => r.remove('mock-staff-4'))).code, 'not_found');
  });

  test('editing saves the details', () async {
    final r = repo();
    var m = await r.update('mock-staff-3', name: 'מיכל לוי־כהן', phone: '054-9998877');
    expect([m.name, m.phone], ['מיכל לוי־כהן', '054-9998877']);
  });
}

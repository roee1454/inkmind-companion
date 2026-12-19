import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inkmind_api/inkmind_api.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/api/problem_mapper.dart';
import 'onboarding_models.dart';

/// The calls the first-run wizard makes: what is missing, the member's own details, the calendar and the team.
class OnboardingRepository {
  OnboardingRepository(this._api);

  final InkmindApi _api;

  Future<List<OnboardingGap>> gaps() => guard(() async {
    final gaps = (await _api.getOnboardingApi().onboardingControllerGaps()).data!;
    return [
      for (final g in gaps)
        OnboardingGap(step: switch (g.step) { 1 => GapStep.name, 2 => GapStep.phone, 3 => GapStep.portfolio, _ => GapStep.hours }, message: g.message),
    ];
  });

  /// Marks setup finished. Fails with `onboarding_incomplete` while something is missing.
  Future<void> complete() => guard(() async => _api.getOnboardingApi().onboardingControllerComplete());

  Future<MemberProfile> profile(String staffId) => guard(() async {
    final staff = (await _api.getStaffApi().staffControllerGet(id: staffId)).data!;
    return MemberProfile(
      phone: staff.phone,
      portfolioUrl: staff.portfolioUrl,
      workHours: [
        for (final w in staff.workHours)
          WorkWindow(dayOfWeek: w.dayOfWeek, start: WorkWindow.parse(w.startTime), end: WorkWindow.parse(w.endTime)),
      ],
    );
  });

  /// Saves only what is given.
  Future<void> saveProfile(String staffId, {String? name, String? phone, String? portfolioUrl, List<WorkWindow>? workHours}) => guard(
    () async => _api.getStaffApi().staffControllerUpdate(
      id: staffId,
      updateStaffDto: UpdateStaffDto(
        name: name,
        phone: phone,
        portfolioUrl: portfolioUrl,
        workHours: workHours == null
            ? null
            : [
                for (final w in workHours)
                  UpdateStaffDtoWorkHoursInner(dayOfWeek: w.dayOfWeek, startTime: WorkWindow.format(w.start), endTime: WorkWindow.format(w.end)),
              ],
      ),
    ),
  );

  /// The Google page the member approves access on. Opening it is the caller's job.
  Future<String> calendarAuthUrl(String staffId) =>
      guard(() async => (await _api.getGoogleCalendarApi().googleCalendarControllerConnect(staffId: staffId)).data!.authUrl);

  Future<bool> calendarConnected(String staffId) => guard(() async {
    final connections = (await _api.getGoogleCalendarApi().googleCalendarControllerConnections()).data!;
    return connections.any((c) => c.staffId == staffId);
  });

  /// The studio's events leave the member's calendar and Google's grant is revoked.
  Future<void> disconnectCalendar(String staffId) =>
      guard(() async => _api.getGoogleCalendarApi().googleCalendarControllerDisconnect(staffId: staffId));

  Future<TeamInvite> inviteMember({required String name, required String email, required InviteRole role}) => guard(() async {
    final result = (await _api.getStaffApi().staffControllerCreate(
      createStaffDto: CreateStaffDto(
        name: name,
        email: email,
        role: role == InviteRole.admin ? CreateStaffDtoRoleEnum.admin : CreateStaffDtoRoleEnum.staff,
      ),
    )).data!;
    return TeamInvite(inviteUrl: result.inviteUrl, emailSent: result.emailSent);
  });
}

final onboardingRepositoryProvider = Provider<OnboardingRepository>((ref) => OnboardingRepository(ref.watch(apiClientProvider).api));

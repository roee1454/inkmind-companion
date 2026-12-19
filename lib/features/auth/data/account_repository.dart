import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inkmind_api/inkmind_api.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/api/problem_mapper.dart';
import '../../../core/auth/auth_repository.dart';
import '../../../core/auth/session.dart';

enum InviteProblem { notFound, alreadyAccepted, expired }

/// What opening an invite link found out.
class InviteCheck {
  const InviteCheck.valid({required this.name, required this.email, required this.role}) : problem = null;
  const InviteCheck.invalid(this.problem) : name = null, email = null, role = null;

  final InviteProblem? problem;
  final String? name;
  final String? email;
  final StaffRole? role;

  bool get isValid => problem == null;
}

/// Accounts: the first owner, invitations and the details a member gives after a first Google sign-in. Sign-in itself is
/// in `core/auth`.
class AccountRepository {
  AccountRepository(this._api);

  final InkmindApi _api;

  AuthApi get _auth => _api.getAuthApi();

  /// Mails a code to the address that will own the studio. Returns the seconds to wait before asking for another.
  Future<int> requestBootstrapCode(String email) => guard(
    () async => (await _auth.authControllerRequestBootstrapCode(codeRequestDto: CodeRequestDto(email: email))).data!.resendAfterSeconds,
  );

  Future<AuthSession> bootstrap({required String name, required String email, required String phone, required String code}) =>
      guard(() async => authSessionFrom((await _auth.authControllerBootstrap(
        bootstrapDto: BootstrapDto(name: name, email: email, phone: phone, code: code),
      )).data!));

  Future<InviteCheck> verifyInvite(String token) => guard(() async {
    final result = (await _auth.authControllerVerifyInvite(inviteVerifyDto: InviteVerifyDto(token: token))).data!;
    final staff = result.staff;
    if (result.valid && staff != null) {
      return InviteCheck.valid(
        name: staff.name,
        email: staff.email,
        role: switch (staff.role) {
          InviteVerifyResultDtoOutputStaffRoleEnum.owner => StaffRole.owner,
          InviteVerifyResultDtoOutputStaffRoleEnum.admin => StaffRole.admin,
          _ => StaffRole.staff,
        },
      );
    }
    return InviteCheck.invalid(switch (result.reason) {
      InviteVerifyResultDtoOutputReasonEnum.alreadyAccepted => InviteProblem.alreadyAccepted,
      InviteVerifyResultDtoOutputReasonEnum.expired => InviteProblem.expired,
      _ => InviteProblem.notFound,
    });
  });

  Future<AuthSession> acceptInvite({required String token, required String phone}) =>
      guard(() async => authSessionFrom((await _auth.authControllerAcceptInvite(
        inviteAcceptDto: InviteAcceptDto(token: token, phone: phone),
      )).data!));

  /// Saves the member's own name and phone. Returns them as the server stored them.
  Future<({String name, String? phone})> completeProfile({required String staffId, required String name, required String phone}) => guard(() async {
    final staff = (await _api.getStaffApi().staffControllerUpdate(id: staffId, updateStaffDto: UpdateStaffDto(name: name, phone: phone))).data!;
    return (name: staff.name, phone: staff.phone);
  });
}

final accountRepositoryProvider = Provider<AccountRepository>((ref) => AccountRepository(ref.watch(apiClientProvider).api));

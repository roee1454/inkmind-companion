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

/// Accounts: the first owner, password reset and invitations. Sign-in itself is in `core/auth`.
class AccountRepository {
  AccountRepository(this._api);

  final InkmindApi _api;

  AuthApi get _auth => _api.getAuthApi();

  Future<AuthSession> bootstrap({required String name, required String email, required String phone, required String password}) =>
      guard(() async => authSessionFrom((await _auth.authControllerBootstrap(
        bootstrapDto: BootstrapDto(name: name, email: email, phone: phone, password: password),
      )).data!));

  /// Always succeeds, whether or not the address has an account, so the screen never reveals which.
  Future<void> requestPasswordReset(String email) => guard(
    () async => _auth.authControllerRequestPasswordReset(passwordResetRequestDto: PasswordResetRequestDto(email: email)),
  );

  Future<void> confirmPasswordReset({required String token, required String password}) => guard(
    () async => _auth.authControllerConfirmPasswordReset(passwordResetConfirmDto: PasswordResetConfirmDto(token: token, password: password)),
  );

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

  Future<AuthSession> acceptInvite({required String token, required String password, required String phone}) =>
      guard(() async => authSessionFrom((await _auth.authControllerAcceptInvite(
        inviteAcceptDto: InviteAcceptDto(token: token, password: password, phone: phone),
      )).data!));
}

final accountRepositoryProvider = Provider<AccountRepository>((ref) => AccountRepository(ref.watch(apiClientProvider).api));

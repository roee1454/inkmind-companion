import 'package:inkmind_api/inkmind_api.dart';

import '../api/problem_mapper.dart';
import 'session.dart';

/// The auth routes of the server, in app terms.
class AuthRepository {
  AuthRepository(this._api);

  final InkmindApi _api;

  AuthApi get _auth => _api.getAuthApi();

  /// True until the first owner account exists.
  Future<bool> needsBootstrap() => guard(() async => (await _auth.authControllerBootstrapStatus()).data!.needsBootstrap);

  /// Mails a sign-in code. Succeeds for every address, so the screen never reveals which have an account.
  /// Returns the seconds to wait before asking for another.
  Future<int> requestCode(String email) =>
      guard(() async => (await _auth.authControllerRequestCode(codeRequestDto: CodeRequestDto(email: email))).data!.resendAfterSeconds);

  Future<AuthSession> verifyCode({required String email, required String code}) =>
      guard(() async => authSessionFrom((await _auth.authControllerVerifyCode(codeVerifyDto: CodeVerifyDto(email: email, code: code))).data!));

  /// [refreshToken] is null on web, where the cookie carries it.
  Future<AuthSession> refresh(String? refreshToken) =>
      guard(() async => authSessionFrom((await _auth.authControllerRefresh(refreshDto: RefreshDto(refreshToken: refreshToken))).data!));

  Future<void> logout(String? refreshToken) =>
      guard(() async => _auth.authControllerLogout(refreshDto: RefreshDto(refreshToken: refreshToken)));
}

/// Maps the server's session body, shared by every flow that ends in a signed-in user.
AuthSession authSessionFrom(SessionDtoOutput dto) => AuthSession(
  accessToken: dto.accessToken,
  refreshToken: dto.refreshToken,
  staff: SessionStaff(
    id: dto.staff.id,
    name: dto.staff.name,
    email: dto.staff.email,
    phone: dto.staff.phone,
    role: switch (dto.staff.role) {
      SessionDtoOutputStaffRoleEnum.owner => StaffRole.owner,
      SessionDtoOutputStaffRoleEnum.admin => StaffRole.admin,
      _ => StaffRole.staff,
    },
    isAdmin: dto.staff.isAdmin,
  ),
);

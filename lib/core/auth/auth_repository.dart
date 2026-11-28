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

  Future<AuthSession> login({required String email, required String password}) =>
      guard(() async => authSessionFrom((await _auth.authControllerLogin(loginDto: LoginDto(email: email, password: password))).data!));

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

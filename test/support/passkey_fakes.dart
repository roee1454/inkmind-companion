import 'package:companion/core/auth/passkeys/passkey_platform.dart';
import 'package:companion/core/auth/passkeys/passkey_repository.dart';
import 'package:companion/core/auth/session.dart';
import 'package:companion/core/errors/app_error.dart';

/// The device and the server for passkey tests, in one object: a platform that can be told what it supports (and to refuse),
/// and an in-memory list of passkeys.
class FakePasskeys implements PasskeyPlatform, PasskeyRepository {
  FakePasskeys({this.supported = true, List<Passkey>? passkeys}) : passkeys = passkeys ?? [];

  final bool supported;
  final List<Passkey> passkeys;

  /// Set to make the next ceremony fail as the platform would (the person closing the dialog, for one).
  AppError? failWith;

  /// Makes the list fail, as an unreachable server would.
  bool failList = false;
  /// The credential id each sign-in asked for (null: none named).
  final loginCredentialIds = <String?>[];
  int created = 0;
  int signedIn = 0;

  @override
  Future<bool> isSupported() async => supported;

  @override
  Future<Map<String, dynamic>> create(Map<String, dynamic> options) async {
    if (failWith case final error?) throw error;
    return {'id': 'x'};
  }

  @override
  Future<Map<String, dynamic>> get(Map<String, dynamic> options) async {
    if (failWith case final error?) throw error;
    return {'id': 'x'};
  }

  @override
  Future<Map<String, dynamic>> registerOptions() async => {'challenge': 'c'};

  @override
  Future<Passkey> registerVerify({required Map<String, dynamic> response, required String deviceName}) async {
    created++;
    final passkey = Passkey(id: 'p$created', deviceName: deviceName, backedUp: true, createdAt: DateTime(2026, 12, 16), lastUsedAt: null);
    passkeys.add(passkey);
    return passkey;
  }

  @override
  Future<({String challengeId, Map<String, dynamic> options})> loginOptions({String? credentialId}) async {
    loginCredentialIds.add(credentialId);
    return (challengeId: 'ch', options: <String, dynamic>{});
  }

  @override
  Future<AuthSession> loginVerify({required String challengeId, required Map<String, dynamic> response}) async {
    signedIn++;
    return const AuthSession(
      accessToken: 'a',
      refreshToken: 'r',
      staff: SessionStaff(id: 's', name: 'דנה', email: 'd@x.il', phone: null, role: StaffRole.owner, isAdmin: true),
    );
  }

  @override
  Future<List<Passkey>> list() async {
    if (failList) throw AppError.network;
    return [...passkeys];
  }

  @override
  Future<void> revoke(String id) async => passkeys.removeWhere((p) => p.id == id);
}

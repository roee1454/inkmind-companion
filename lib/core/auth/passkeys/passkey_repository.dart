import 'package:dio/dio.dart';

import '../../api/api_client.dart';
import '../../api/problem_mapper.dart';
import '../session.dart';

/// One passkey of the signed-in member, as the list shows it.
class Passkey {
  const Passkey({required this.id, required this.deviceName, required this.backedUp, required this.createdAt, required this.lastUsedAt});

  factory Passkey.fromJson(Map<String, dynamic> json) => Passkey(
    id: json['id'] as String,
    deviceName: json['deviceName'] as String,
    backedUp: json['backedUp'] as bool,
    createdAt: DateTime.parse(json['createdAt'] as String),
    lastUsedAt: json['lastUsedAt'] == null ? null : DateTime.parse(json['lastUsedAt'] as String),
  );

  final String id;
  final String deviceName;

  /// Synced to the member's other devices through iCloud Keychain or Google Password Manager.
  final bool backedUp;
  final DateTime createdAt;
  final DateTime? lastUsedAt;
}

/// The `/auth/passkeys` routes. The options and answers are WebAuthn JSON the platform plugin reads and writes, so they
/// stay maps; the generated client has no model for them.
class PasskeyRepository {
  PasskeyRepository(this._client);

  final ApiClient _client;

  Dio get _dio => _client.dio;

  Future<Map<String, dynamic>> registerOptions() =>
      guard(() async => ((await _dio.post<Map<String, dynamic>>('/v1/auth/passkeys/register/options')).data!['options'] as Map).cast<String, dynamic>());

  Future<Passkey> registerVerify({required Map<String, dynamic> response, required String deviceName}) => guard(() async {
    final res = await _dio.post<Map<String, dynamic>>('/v1/auth/passkeys/register/verify', data: {'response': response, 'deviceName': deviceName});
    return Passkey.fromJson(res.data!);
  });

  /// The challenge id and the options to hand to the platform.
  /// With [credentialId], the passkey this device made, the options name it so the system goes straight to the biometric.
  Future<({String challengeId, Map<String, dynamic> options})> loginOptions({String? credentialId}) => guard(() async {
    final data = (await _dio.post<Map<String, dynamic>>('/v1/auth/passkeys/login/options', data: {'credentialId': ?credentialId})).data!;
    return (challengeId: data['challengeId'] as String, options: (data['options'] as Map).cast<String, dynamic>());
  });

  Future<AuthSession> loginVerify({required String challengeId, required Map<String, dynamic> response}) => guard(() async {
    final data = (await _dio.post<Map<String, dynamic>>('/v1/auth/passkeys/login/verify', data: {'challengeId': challengeId, 'response': response})).data!;
    return sessionFromJson(data);
  });

  Future<List<Passkey>> list() => guard(() async {
    final data = (await _dio.get<Map<String, dynamic>>('/v1/auth/passkeys')).data!;
    return [for (final item in data['items'] as List) Passkey.fromJson((item as Map).cast<String, dynamic>())];
  });

  Future<void> revoke(String id) => guard(() => _dio.delete<void>('/v1/auth/passkeys/$id'));
}

/// A session body of the server (`SessionDto`), for the routes this app calls without the generated client.
AuthSession sessionFromJson(Map<String, dynamic> data) {
  final staff = data['staff'] as Map<String, dynamic>;
  return AuthSession(
    accessToken: data['accessToken'] as String,
    refreshToken: data['refreshToken'] as String?,
    staff: SessionStaff(
      id: staff['id'] as String,
      name: staff['name'] as String,
      email: staff['email'] as String,
      phone: staff['phone'] as String?,
      role: switch (staff['role']) {
        'owner' => StaffRole.owner,
        'admin' => StaffRole.admin,
        _ => StaffRole.staff,
      },
      isAdmin: staff['isAdmin'] as bool,
    ),
  );
}

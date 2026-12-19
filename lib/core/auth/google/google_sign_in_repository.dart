import 'package:dio/dio.dart';

import '../../api/api_client.dart';
import '../../api/problem_mapper.dart';
import '../passkeys/passkey_repository.dart' show sessionFromJson;
import '../session.dart';

/// The `/auth/google` routes: where to send the browser, and the trade of the one-time code for a session.
class GoogleSignInRepository {
  GoogleSignInRepository(this._client);

  final ApiClient _client;

  Dio get _dio => _client.dio;

  /// Google's consent page for this attempt. [returnTo] `app` brings the result back on the `inkmind-auth` scheme.
  Future<Uri> start({required String codeChallenge, required String returnTo}) => guard(() async {
    final data = (await _dio.post<Map<String, dynamic>>('/v1/auth/google/start', data: {'codeChallenge': codeChallenge, 'returnTo': returnTo})).data!;
    return Uri.parse(data['url'] as String);
  });

  Future<AuthSession> exchange({required String code, required String codeVerifier}) => guard(() async {
    final data = (await _dio.post<Map<String, dynamic>>('/v1/auth/google/exchange', data: {'code': code, 'codeVerifier': codeVerifier})).data!;
    return sessionFromJson(data);
  });
}

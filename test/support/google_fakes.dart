import 'package:companion/core/auth/google/google_sign_in_service.dart';
import 'package:companion/core/auth/session.dart';
import 'package:companion/core/errors/app_error.dart';

import 'fakes.dart';

/// Google's round trip for widget tests: a sign-in that answers with [staff], or fails with [failWith].
class FakeGoogleSignIn implements GoogleSignInService {
  FakeGoogleSignIn({this.staff = ownerStaff});

  SessionStaff staff;
  AppError? failWith;
  int signedIn = 0;
  final returns = <Map<String, String>>[];

  AuthSession get _session => AuthSession(accessToken: 'google-access', refreshToken: 'google-refresh', staff: staff);

  @override
  Future<AuthSession> signIn() async {
    if (failWith case final error?) throw error;
    signedIn++;
    return _session;
  }

  @override
  Future<AuthSession> completeReturn(Map<String, String> query) async {
    returns.add(query);
    if (failWith case final error?) throw error;
    return _session;
  }
}

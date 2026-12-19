import 'package:companion/core/api/api_client.dart';
import 'package:companion/core/auth/google/google_sign_in_repository.dart';
import 'package:companion/core/auth/session.dart';

/// Signs in on the offline mock the way the app does after Google's page: the one-time code is traded for a session.
/// The mock answers with the owner of its preset (or the preset's default role).
Future<AuthSession> mockSignIn(ApiClient client) =>
    GoogleSignInRepository(client).exchange(code: 'mock-one-time-code-0000', codeVerifier: 'mock-verifier-mock-verifier-mock-verifier-0000');

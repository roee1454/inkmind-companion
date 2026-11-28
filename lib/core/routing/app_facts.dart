import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/session.dart';
import '../auth/session_controller.dart';
import '../studio/studio_repository.dart';

bool _signedIn(SessionState s) => s is SignedIn;

/// True until the first owner exists. Asked while signed out; signed in means it is already false.
final needsBootstrapProvider = FutureProvider<bool>((ref) async {
  if (ref.watch(sessionProvider.select(_signedIn))) return false;
  return ref.watch(authRepositoryProvider).needsBootstrap();
}, retry: (_, _) => null); // the splash offers the retry

/// Whether first-run setup is finished. Only asked once signed in.
final onboardingCompletedProvider = FutureProvider<bool?>((ref) async {
  if (!ref.watch(sessionProvider.select(_signedIn))) return null;
  return ref.watch(studioRepositoryProvider).isOnboardingCompleted();
}, retry: (_, _) => null);

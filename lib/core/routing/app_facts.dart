import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/session.dart';
import '../auth/session_controller.dart';
import '../../features/onboarding/data/onboarding_repository.dart';
import '../studio/studio_repository.dart';

bool _signedIn(SessionState s) => s is SignedIn;

/// True until the first owner exists. Asked while signed out; signed in means it is already false.
final needsBootstrapProvider = FutureProvider<bool>((ref) async {
  if (ref.watch(sessionProvider.select(_signedIn))) return false;
  return ref.watch(authRepositoryProvider).needsBootstrap();
}, retry: (_, _) => null); // the splash offers the retry

/// Whether setup is finished for the signed-in member. Only asked once signed in.
///
/// The studio's flag is set once, by the owner. A member who joined later (an invitation) still has their own working
/// hours, portfolio link and calendar to fill in, so a studio that is complete is not enough: the member must have no
/// gaps either.
final onboardingCompletedProvider = FutureProvider<bool?>((ref) async {
  if (!ref.watch(sessionProvider.select(_signedIn))) return null;
  if (!await ref.watch(studioRepositoryProvider).isOnboardingCompleted()) return false;
  return (await ref.watch(onboardingRepositoryProvider).gaps()).isEmpty;
}, retry: (_, _) => null);

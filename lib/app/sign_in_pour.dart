import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/auth/session.dart';
import '../core/auth/session_controller.dart';
import '../core/routing/route_guard.dart';
import '../features/auth/state/biometric_offer.dart';
import '../theme/app_theme.dart';
import '../ui/ui.dart';
import 'app_router.dart';

/// Signing in, in the lively look: when the app leaves the sign-in pages, the ink that hangs over them pours over the
/// screen and runs into the navigation (see [InkPour]). Right after signing in the app still has to ask the server about
/// the studio; the ink covers that wait. On a computer the gentle look has a quiet version of it ([InkPourState.lift]). In
/// the other looks the pages change as they do anywhere.
class SignInPour extends ConsumerStatefulWidget {
  const SignInPour({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<SignInPour> createState() => _SignInPourState();
}

class _SignInPourState extends ConsumerState<SignInPour> {
  static const _signIn = {Paths.login, Paths.invite, Paths.setup, Paths.googleReturn, Paths.biometric};
  static const _waiting = {'/', Paths.splash};

  final _ink = GlobalKey<InkPourState>();
  GoRouter? _router;
  String? _path;

  /// The page the app opens on is there and laid out, so the ink can find its navigation.
  bool _arrived = false;

  void _follow(GoRouter router) {
    if (identical(router, _router)) return;
    _router?.routerDelegate.removeListener(_changed);
    _router = router..routerDelegate.addListener(_changed);
  }

  void _changed() {
    final path = _router!.routerDelegate.currentConfiguration.uri.path, was = _path;
    _path = path;
    if (!mounted) return;
    if (path != was) {
      _arrived = false;
      if (!_waiting.contains(path)) WidgetsBinding.instance.addPostFrameCallback((_) => _arrived = _path == path);
    }
    if (!_signIn.contains(was) || _signIn.contains(path) || ref.read(sessionProvider) is! SignedIn) return;
    // Another page with the ink comes next.
    if (ref.read(biometricOfferPendingProvider)) return;
    final look = DisplayScope.of(context);
    final lifts = look.signIn == InkLook.gentle && look.navigation == NavLook.ink && AppMotion.isWide(context);
    if (look.signInCalm || !(lifts || look.signIn == InkLook.lively)) return;
    // The picture of the page that leaves can only be taken between frames.
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) return;
    lifts ? _ink.currentState?.lift() : _ink.currentState?.pour();
  }

  @override
  void dispose() {
    _router?.routerDelegate.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _follow(ref.watch(routerProvider));
    return InkPour(key: _ink, target: navigationPlace, ready: () => _arrived, child: widget.child);
  }
}

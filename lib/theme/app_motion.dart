import 'package:material_ui/material_ui.dart';

import '../core/platform/browser_history.dart';
import 'app_tokens.dart';

/// The one set of movements the app uses between pages, so no tab or screen has a transition of its own.
///
/// * A page opened from another (a drill-down, a settings page, a jump from a notification) slides in from the end edge,
///   which is the left in a right-to-left layout, and slides back out on back. The page below moves a little the other way.
/// * On a wide screen (a computer) nothing slides across the whole window: a page fades in with a small rise, quickly.
/// * A step the browser took itself (its back button, an edge swipe) is not animated again: the browser did that already.
/// * Switching between tabs fades the new page in over the old one on a phone and is instant on a computer.
/// * Sheets and dialogs keep Material's own rise and fade, the same on every platform.
abstract final class AppMotion {
  static const pageIn = Duration(milliseconds: 300);
  static const pageOut = Duration(milliseconds: 260);
  static const tab = Duration(milliseconds: 180);
  static const curve = Curves.easeOutCubic;
  static const reverseCurve = Curves.easeInCubic;

  /// A screen as wide as a computer's window gets the desktop set of movements.
  static bool isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= Breakpoints.desktop;

  /// Every platform gets the same page transition, so the web app, the Android app and an iPhone's home-screen app match.
  static final pageTransitions = PageTransitionsTheme(
    builders: {
      for (final p in TargetPlatform.values) p: const AppPageTransitionsBuilder(),
    },
  );
}

class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  // A route reads its duration once, so the wide set shortens itself with an interval of the same run (0.6 of 300 ms).
  @override
  Duration get transitionDuration => AppMotion.pageIn;

  @override
  Duration get reverseTransitionDuration => AppMotion.pageOut;

  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
    // The browser already animated its own step: show the page at once, hide the leaving one at once.
    if (browserHistoryMoving()) {
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: const Interval(0, 0.01)),
        child: child,
      );
    }
    final incoming = CurvedAnimation(parent: animation, curve: AppMotion.curve, reverseCurve: AppMotion.reverseCurve);
    if (AppMotion.isWide(context)) {
      // Fade in with a small rise; the page below stays still. Only the first part of the run moves, so it is brisk.
      final quick = CurvedAnimation(
        parent: animation,
        curve: const Interval(0, 0.6, curve: Curves.easeOutCubic),
        reverseCurve: const Interval(0.4, 1, curve: Curves.easeInCubic),
      );
      return FadeTransition(
        opacity: quick,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.015), end: Offset.zero).animate(quick),
          child: child,
        ),
      );
    }
    final dir = Directionality.of(context);
    final below = CurvedAnimation(parent: secondaryAnimation, curve: AppMotion.curve, reverseCurve: AppMotion.reverseCurve);
    // Offsets are mirrored by [textDirection]: +x is the end edge, the left side in Hebrew.
    return SlideTransition(
      textDirection: dir,
      position: Tween(begin: Offset.zero, end: const Offset(-0.18, 0)).animate(below),
      child: SlideTransition(
        textDirection: dir,
        position: Tween(begin: const Offset(1, 0), end: Offset.zero).animate(incoming),
        child: child,
      ),
    );
  }
}

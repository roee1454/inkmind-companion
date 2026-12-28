import 'package:material_ui/material_ui.dart';

import '../core/platform/browser_history.dart';
import 'app_tokens.dart';

/// The one set of movements the app uses between pages, so no tab or screen has a transition of its own.
///
/// * A page opened from another (a drill-down, a settings page, a jump from a notification) slides in from the end edge,
///   which is the left in a right-to-left layout, and slides back out on back. The page below moves a little the other way.
/// * On a wide screen (a computer) nothing slides across the whole window: a page fades in with a small rise, quickly.
/// * A step the browser took itself (its back button, an edge swipe) is not animated again: the browser did that already.
/// * Switching tabs on a phone slides the content sideways, the way the tabs are laid out; on a computer it is instant.
/// * Sheets rise from the bottom on a phone; on a computer they open as a centred dialog that fades (see showAdaptiveSheet).
abstract final class AppMotion {
  static const pageIn = Duration(milliseconds: 300);
  static const pageOut = Duration(milliseconds: 260);
  static const tab = Duration(milliseconds: 260);
  static const curve = Curves.easeOutQuart;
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
  const AppPageTransitionsBuilder({this.browserMoving = browserHistoryMoving});

  /// Whether the browser took this step itself; replaced in tests, which have no browser.
  final bool Function() browserMoving;

  // A route reads its duration once, so the wide set shortens itself with an interval of the same run (0.6 of 300 ms).
  @override
  Duration get transitionDuration => AppMotion.pageIn;

  @override
  Duration get reverseTransitionDuration => AppMotion.pageOut;

  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
    // The browser already animated its own step: show the page at once, hide the leaving one at once.
    // By status, not by a curve: a curve that shows a page at once keeps the leaving one opaque until its run is over,
    // and the closed page flashed back after the iPhone's edge swipe.
    if (browserMoving()) {
      final leaving = animation.status == AnimationStatus.reverse || animation.status == AnimationStatus.dismissed;
      return FadeTransition(opacity: AlwaysStoppedAnimation(leaving ? 0 : 1), child: child);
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
    // The way iOS does it: the new page slides over the old one with a soft shadow on its edge, while the old one drifts
    // a third of the way and darkens a little. Offsets are mirrored by [textDirection]: +x is the end edge (left in Hebrew).
    final towardBelow = dir == TextDirection.rtl ? 1.0 : -1.0;
    return SlideTransition(
      textDirection: dir,
      position: Tween(begin: Offset.zero, end: const Offset(-0.3, 0)).animate(below),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          SlideTransition(
            textDirection: dir,
            position: Tween(begin: const Offset(1, 0), end: Offset.zero).animate(incoming),
            child: Stack(
              clipBehavior: Clip.none,
              fit: StackFit.passthrough,
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: FadeTransition(
                      opacity: incoming,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          boxShadow: [BoxShadow(color: const Color(0x33000000), blurRadius: 18, offset: Offset(8 * towardBelow, 0))],
                        ),
                      ),
                    ),
                  ),
                ),
                child,
              ],
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: FadeTransition(
                opacity: Tween(begin: 0.0, end: 0.12).animate(below),
                child: const ColoredBox(color: Color(0xFF000000)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

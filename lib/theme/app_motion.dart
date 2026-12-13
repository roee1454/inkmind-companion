import 'package:material_ui/material_ui.dart';

/// The one set of movements the app uses between pages, so no tab or screen has a transition of its own.
///
/// * A page opened from another (a drill-down, a settings page, a jump from a notification) slides in from the end edge,
///   which is the left in a right-to-left layout, and slides back out on back. The page below moves a little the other way.
/// * Switching between tabs is a short cross-fade, as nothing is opened or closed.
/// * Sheets and dialogs keep Material's own rise and fade, the same on every platform.
abstract final class AppMotion {
  static const pageIn = Duration(milliseconds: 300);
  static const pageOut = Duration(milliseconds: 260);
  static const tab = Duration(milliseconds: 180);
  static const curve = Curves.easeOutCubic;
  static const reverseCurve = Curves.easeInCubic;

  /// Every platform gets the same page transition, so the web app, the Android app and an iPhone's home-screen app match.
  static final pageTransitions = PageTransitionsTheme(
    builders: {
      for (final p in TargetPlatform.values) p: const AppPageTransitionsBuilder(),
    },
  );
}

class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  @override
  Duration get transitionDuration => AppMotion.pageIn;

  @override
  Duration get reverseTransitionDuration => AppMotion.pageOut;

  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
    final dir = Directionality.of(context);
    final incoming = CurvedAnimation(parent: animation, curve: AppMotion.curve, reverseCurve: AppMotion.reverseCurve);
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

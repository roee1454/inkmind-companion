import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// Which dialogs and sheets are open, so the computer's frame can dim the side navigation with them.
///
/// On a computer [DesktopFrame] draws the side navigation beside the root navigator, outside it, so a dialog's barrier
/// covers the page but not the navigation. Every navigator of the app reports its routes here; while a route with a
/// barrier is on screen, the frame lays the same colour over the navigation, fading with the route, and a click there does
/// what a click on the barrier does.
class ModalScrim extends ChangeNotifier {
  ModalScrim._();

  static final instance = ModalScrim._();

  final _routes = <ModalRoute<dynamic>>[];

  /// The open routes that dim what is under them, the newest last. A popped route stays until it has faded out.
  List<ModalRoute<dynamic>> get routes => List.unmodifiable(_routes);

  /// A new observer for one navigator (a navigator observer belongs to one navigator only).
  NavigatorObserver observer() => _ScrimObserver(this);

  static bool _dims(Route<dynamic> route) {
    if (route is! PopupRoute) return false;
    final color = route.barrierColor;
    return color != null && color.a > 0;
  }

  void _add(Route<dynamic> route) {
    if (!_dims(route) || _routes.contains(route)) return;
    final modal = route as ModalRoute<dynamic>;
    _routes.add(modal);
    // Gone once it has finished fading out, however it left (popped, removed, or replaced).
    void status(AnimationStatus s) {
      if (s == AnimationStatus.dismissed) {
        modal.animation?.removeStatusListener(status);
        _remove(modal);
      }
    }

    modal.animation?.addStatusListener(status);
    _changed();
  }

  void _remove(Route<dynamic> route) {
    if (_routes.remove(route)) _changed();
  }

  /// Navigator callbacks can come while a frame is being built; let the frame finish first.
  void _changed() {
    final phase = WidgetsBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.persistentCallbacks || phase == SchedulerPhase.midFrameMicrotasks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
    } else {
      notifyListeners();
    }
  }

  @visibleForTesting
  void reset() {
    _routes.clear();
    notifyListeners();
  }
}

class _ScrimObserver extends NavigatorObserver {
  _ScrimObserver(this.scrim);

  final ModalScrim scrim;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => scrim._add(route);

  // A popped route stays while it fades out; the status listener takes it away.
  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) => scrim._remove(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (oldRoute != null) scrim._remove(oldRoute);
    if (newRoute != null) scrim._add(newRoute);
  }
}

/// The dimming laid over the side navigation while [ModalScrim] has routes open: the colour of each route's barrier, one over
/// the other as they lie over the page, faded in and out with its route. It takes the clicks too, so nothing behind it can
/// be reached while a dialog is open.
class ModalScrimLayer extends StatelessWidget {
  const ModalScrimLayer({super.key, this.scrim});

  /// For tests; the app's otherwise.
  final ModalScrim? scrim;

  @override
  Widget build(BuildContext context) {
    final source = scrim ?? ModalScrim.instance;
    return ListenableBuilder(
      listenable: source,
      builder: (context, _) => Stack(
        fit: StackFit.expand,
        children: [
          for (final route in source.routes)
            if (route.animation case final animation?) _RouteDim(key: ObjectKey(route), route: route, animation: animation),
        ],
      ),
    );
  }
}

class _RouteDim extends StatelessWidget {
  const _RouteDim({super.key, required this.route, required this.animation});

  final ModalRoute<dynamic> route;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    builder: (context, _) {
      final t = route.barrierCurve.transform(animation.value.clamp(0.0, 1.0));
      final color = Color.lerp(Colors.transparent, route.barrierColor, t)!;
      // Leaving: let clicks through at once, as the route's own barrier does.
      final leaving = animation.status == AnimationStatus.reverse || animation.status == AnimationStatus.dismissed;
      return IgnorePointer(
        ignoring: leaving,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            if (route.barrierDismissible && route.isCurrent) route.navigator?.maybePop();
          },
          child: ColoredBox(color: color, child: const SizedBox.expand()),
        ),
      );
    },
  );
}

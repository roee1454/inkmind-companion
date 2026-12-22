import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// A number that follows the finger directly while touched and moves by a spring once let go.
///
/// Setting [value] stops any spring and notifies at once (zero latency); [springTo] starts a [SpringSimulation] that
/// keeps the velocity it is given, or the velocity it already has.
class SpringValue {
  SpringValue(TickerProvider vsync, [double value = 0]) : controller = AnimationController.unbounded(vsync: vsync, value: value);

  final AnimationController controller;

  double get value => controller.value;
  set value(double v) => controller.value = v;

  /// The current speed, in units a second; 0 when still or held.
  double get velocity => controller.velocity;

  bool get isAnimating => controller.isAnimating;

  TickerFuture springTo(double target, SpringDescription spring, {double? velocity, Tolerance tolerance = Tolerance.defaultTolerance}) =>
      controller.animateWith(SpringSimulation(spring, value, target, velocity ?? this.velocity, tolerance: tolerance));

  void stop() => controller.stop();

  void dispose() => controller.dispose();
}

/// The two kinds of haptic tick the app uses.
abstract final class TactileHaptics {
  static bool _silent = false;

  /// A step between items while scrubbing.
  static void selection() {
    if (!_silent) HapticFeedback.selectionClick();
  }

  /// A press that took effect, or something locking into place.
  static void impact() {
    if (!_silent) HapticFeedback.lightImpact();
  }

  /// Runs [touch], a touch that no finger made (a live example plays itself), without the device answering it.
  static void silently(VoidCallback touch) {
    final was = _silent;
    _silent = true;
    try {
      touch();
    } finally {
      _silent = was;
    }
  }
}

/// A finger's velocity, smoothed over the last moves, in logical pixels a second.
class SmoothedVelocity {
  Offset value = Offset.zero;
  Duration? _last;

  void reset() {
    value = Offset.zero;
    _last = null;
  }

  void add(Offset delta, Duration time) {
    final last = _last;
    _last = time;
    if (last == null) return;
    final dt = (time - last).inMicroseconds / Duration.microsecondsPerSecond;
    if (dt <= 0) return;
    value = value * 0.6 + (delta / dt) * 0.4;
  }
}

/// Where [context]'s box sits on screen, to notice when something else (a scroll, a sheet being dragged) moves it
/// under a finger that is pressing it.
Offset? globalOrigin(BuildContext context) {
  final box = context.findRenderObject();
  return box is RenderBox && box.attached && box.hasSize ? box.localToGlobal(Offset.zero) : null;
}

/// A matrix that stretches by [amount] along [angle] (radians) and narrows across it, keeping the area close.
Matrix4 directionalStretch(double amount, double angle) {
  if (amount == 0) return Matrix4.identity();
  return Matrix4.rotationZ(angle)
    ..multiply(Matrix4.diagonal3Values(1 + amount, 1 - amount * 0.6, 1))
    ..multiply(Matrix4.rotationZ(-angle));
}

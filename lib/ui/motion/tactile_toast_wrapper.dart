import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/tactile_motion_config.dart';
import 'tactile_physics.dart';

/// Lets [TactileToastWrapper] be dismissed from outside (a timer, an action).
class TactileToastController {
  VoidCallback? _dismiss;

  /// Sends the toast up and out, then calls `onDismissed`.
  void dismiss() => _dismiss?.call();
}

/// A toast, banner or notification card that drops in on a spring and can be swiped away: it follows the finger one to
/// one, resists being pulled down (the way that does not dismiss), tilts and stretches a little with the throw, flies
/// out when swiped up or sideways past the threshold or fast enough, and springs back when let go before it.
///
/// ```dart
/// TactileToastWrapper(
///   onDismissed: () => entry.remove(),
///   onHoldChanged: (held) => held ? timer.cancel() : restartTimer(),
///   child: const MyToastCard(),
/// )
/// ```
class TactileToastWrapper extends StatefulWidget {
  const TactileToastWrapper({
    super.key,
    required this.child,
    required this.onDismissed,
    this.controller,
    this.sideways = true,
    this.dropsIn = true,
    this.fromBelow = false,
    this.onHoldChanged,
  });

  final Widget child;

  /// Called once the toast is out of sight.
  final VoidCallback onDismissed;
  final TactileToastController? controller;

  /// Off: only an upward swipe dismisses; sideways it gives a little and comes back.
  final bool sideways;

  /// Off: it stands in its place from the start, because its child brings its own way in.
  final bool dropsIn;

  /// It stands at the bottom of the screen: comes up from under the edge, and leaves back down.
  final bool fromBelow;

  /// True while a finger holds the toast (pause its timer), false when it springs back.
  final ValueChanged<bool>? onHoldChanged;

  @override
  State<TactileToastWrapper> createState() => _TactileToastWrapperState();
}

class _TactileToastWrapperState extends State<TactileToastWrapper> with TickerProviderStateMixin {
  late final _x = SpringValue(this);
  // Away from the screen is negative, whichever edge it hangs from.
  late final _y = SpringValue(this);
  late final Listenable _motion = Listenable.merge([_x.controller, _y.controller]);
  final _velocity = SmoothedVelocity();
  late TactileMotionConfig _config;
  Offset _base = Offset.zero;
  Offset _drag = Offset.zero;
  bool _held = false;
  bool _leaving = false;
  bool _gone = false;
  bool _entered = false;
  double get _side => widget.fromBelow ? -1 : 1;

  @override
  void initState() {
    super.initState();
    widget.controller?._dismiss = _dismissUp;
    _x.controller.addListener(_checkGone);
    _y.controller.addListener(_checkGone);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _config = TactileMotionConfig.of(context);
    if (!_entered) {
      _entered = true;
      // Start above the screen edge and drop in. Started while building, the spring's clock begins with this frame.
      _hidden = MediaQuery.paddingOf(context).top + 96;
      if (widget.dropsIn) {
        _y.controller.value = -_hidden;
        _y.springTo(0, _config.spring());
      }
      WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    }
  }

  @override
  void didUpdateWidget(TactileToastWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) widget.controller?._dismiss = _dismissUp;
  }

  @override
  void dispose() {
    _x.dispose();
    _y.dispose();
    super.dispose();
  }

  // Measured outside build (a box's size cannot be read while building): how far up the toast must go to be out of
  // sight, and its width.
  double _hidden = 160;
  double _width = 1;

  void _measure() {
    if (!mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    _width = math.max(box.size.width, 1);
    final top = box.localToGlobal(Offset.zero).dy;
    _hidden = (widget.fromBelow ? MediaQuery.sizeOf(context).height - top : top + box.size.height) + 8;
  }

  void _checkGone() {
    if (!_leaving || _gone) return;
    if (_y.value < -_hidden || _x.value.abs() > _width * 1.2) {
      _gone = true;
      _x.stop();
      _y.stop();
      widget.onDismissed();
    }
  }

  void _dismissUp([double velocity = 0]) {
    if (_leaving) return;
    _measure();
    _leaving = true;
    _y.springTo(-_hidden - 80, _config.spring(stiffnessFactor: 0.9, minDampingRatio: 1), velocity: math.min(velocity, 0));
  }

  void _start(DragStartDetails d) {
    if (_leaving) return;
    _held = true;
    _measure();
    _x.stop();
    _y.stop();
    _base = Offset(_x.value, _y.value);
    _drag = Offset.zero;
    _velocity.reset();
    _velocity.add(Offset.zero, d.sourceTimeStamp ?? Duration.zero);
    widget.onHoldChanged?.call(true);
  }

  void _update(DragUpdateDetails d) {
    if (!_held) return;
    _drag += Offset(d.delta.dx, d.delta.dy * _side);
    if (d.sourceTimeStamp != null) _velocity.add(d.delta, d.sourceTimeStamp!);
    final raw = _base + _drag;
    _x.value = widget.sideways ? raw.dx : _config.rubberBand(raw.dx, 10);
    _y.value = raw.dy > 0 ? _config.rubberBand(raw.dy, _config.toastRubber) : raw.dy;
  }

  void _end(DragEndDetails d) {
    if (!_held) return;
    _held = false;
    _velocity.reset();
    final v = Offset(d.velocity.pixelsPerSecond.dx, d.velocity.pixelsPerSecond.dy * _side);
    final c = _config;
    final w = _width;
    if (widget.sideways && v.dx.abs() > v.dy.abs() && (_x.value.abs() > w * c.toastDismissFraction || v.dx.abs() > c.toastFlingVelocity)) {
      _leaving = true;
      final side = (_x.value != 0 ? _x.value : v.dx).sign;
      _x.springTo(side * w * 1.5, c.spring(stiffnessFactor: 0.8, minDampingRatio: 1), velocity: v.dx);
      return;
    }
    if (_y.value < -c.toastUpDistance || v.dy < -c.toastUpVelocity) {
      _dismissUp(v.dy);
      return;
    }
    _x.springTo(0, c.spring(), velocity: v.dx);
    _y.springTo(0, c.spring(), velocity: v.dy);
    widget.onHoldChanged?.call(false);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onPanStart: _start,
    onPanUpdate: _update,
    onPanEnd: _end,
    onPanCancel: () => _end(DragEndDetails()),
    child: AnimatedBuilder(
      animation: _motion,
      child: widget.child,
      builder: (context, child) {
        final c = _config;
        final x = _x.value, y = _y.value;
        final w = _width;
        final tilt = (x / w).clamp(-1.0, 1.0) * c.toastTiltDegrees * math.pi / 180;
        final v = _held ? _velocity.value : Offset(_x.velocity, _y.velocity * _side);
        final stretch = (v.distance / c.stretchVelocity).clamp(0.0, 1.0) * c.toastStretch;
        final hidden = math.max(_hidden, 1.0);
        final opacity = math.min(
          (1 - x.abs() / (w * 1.2)).clamp(0.0, 1.0),
          y < 0 ? (1 + y / hidden * 0.6).clamp(0.0, 1.0) : 1.0,
        );
        return Opacity(
          opacity: opacity,
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.translationValues(x, y * _side, 0)
              ..multiply(Matrix4.rotationZ(tilt))
              ..multiply(directionalStretch(stretch, v.direction)),
            child: child,
          ),
        );
      },
    ),
  );
}

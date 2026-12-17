import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/tactile_motion_config.dart';
import 'tactile_physics.dart';

/// Makes a button, chip or card physical: it squeezes a little under the finger, leans toward the finger with rubber-band
/// resistance and a slight stretch along the drag, and springs back when let go.
///
/// It only listens to raw pointer events and never joins the gesture arena, so the child's own `onTap`, `onLongPress`
/// or a scroll around it work exactly as before. When something else moves the child while it is held (a list
/// scrolls, a sheet is dragged), it lets go at once.
///
/// ```dart
/// TactileSpringWrapper(child: FilledButton(onPressed: save, child: const Text('שמירה')))
/// ```
///
/// Every interactive component of the app already gets this through `Pressable`.
class TactileSpringWrapper extends StatefulWidget {
  const TactileSpringWrapper({super.key, required this.child, this.enabled = true, this.follow = true});

  final Widget child;

  /// Off: the child is left as it is (a disabled button).
  final bool enabled;

  /// Off: it only squeezes, without leaning toward the finger (rows that span the full width of a list).
  final bool follow;

  @override
  State<TactileSpringWrapper> createState() => _TactileSpringWrapperState();
}

class _TactileSpringWrapperState extends State<TactileSpringWrapper> with TickerProviderStateMixin {
  late final _scale = SpringValue(this, 1);
  late final _dx = SpringValue(this);
  late final _dy = SpringValue(this);
  late final Listenable _motion = Listenable.merge([_scale.controller, _dx.controller, _dy.controller]);
  final _velocity = SmoothedVelocity();
  late TactileMotionConfig _config;
  int? _pointer;
  Offset _start = Offset.zero;
  Offset? _origin;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _config = TactileMotionConfig.of(context);
  }

  @override
  void didUpdateWidget(TactileSpringWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && _pointer != null) _release(Offset.zero);
  }

  @override
  void dispose() {
    _scale.dispose();
    _dx.dispose();
    _dy.dispose();
    super.dispose();
  }

  bool get _follows => widget.follow && _config.pressMaxDrag > 0;

  void _down(PointerDownEvent e) {
    if (!widget.enabled || _pointer != null || e.buttons & kPrimaryButton == 0) return;
    _pointer = e.pointer;
    _start = e.position;
    _origin = globalOrigin(context);
    _velocity.reset();
    _velocity.add(Offset.zero, e.timeStamp);
    _scale.springTo(_config.pressScale, _config.spring(stiffnessFactor: 2.6, minDampingRatio: 0.75));
  }

  void _move(PointerMoveEvent e) {
    if (e.pointer != _pointer) return;
    final origin = globalOrigin(context);
    if (origin != null && _origin != null && (origin - _origin!).distance > 1) {
      // Something else took the gesture and is moving us: stop leaning and let go.
      _release(Offset.zero);
      return;
    }
    _velocity.add(e.delta, e.timeStamp);
    if (!_follows) return;
    final d = e.position - _start;
    _dx.value = _config.rubberBand(d.dx, _config.pressMaxDrag);
    _dy.value = _config.rubberBand(d.dy, _config.pressMaxDrag);
  }

  void _up(PointerEvent e) {
    if (e.pointer != _pointer) return;
    _release(_velocity.value);
  }

  void _release(Offset velocity) {
    _pointer = null;
    _velocity.reset();
    // The finger's speed went through the rubber band, so only a share of it carries into the return.
    final carry = velocity * (_follows ? 0.18 : 0);
    final back = _config.spring(stiffnessFactor: 1.4);
    _dx.springTo(0, back, velocity: carry.dx);
    _dy.springTo(0, back, velocity: carry.dy);
    _scale.springTo(1, _config.spring(stiffnessFactor: 1.6));
  }

  Matrix4 _matrix() {
    final c = _config;
    final offset = Offset(_dx.value, _dy.value);
    final s = _scale.value;
    var stretch = 0.0;
    var angle = 0.0;
    if (c.pressStretch > 0 && c.pressMaxDrag > 0) {
      final held = _pointer != null;
      final v = held ? _velocity.value : Offset(_dx.velocity, _dy.velocity) * 4;
      final pull = (offset.distance / c.pressMaxDrag).clamp(0.0, 1.0);
      stretch = c.pressStretch * (0.55 * pull + 0.45 * (v.distance / c.stretchVelocity * 1.2).clamp(0.0, 1.0));
      angle = pull > 0.04 ? math.atan2(offset.dy, offset.dx) : v.direction;
    }
    return Matrix4.translationValues(offset.dx, offset.dy, 0)
      ..multiply(directionalStretch(stretch, angle))
      ..multiply(Matrix4.diagonal3Values(s, s, 1));
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: _down,
    onPointerMove: _move,
    onPointerUp: _up,
    onPointerCancel: (e) {
      if (e.pointer == _pointer) _release(Offset.zero);
    },
    child: AnimatedBuilder(
      animation: _motion,
      builder: (_, child) => Transform(transform: _matrix(), alignment: Alignment.center, child: child),
      child: widget.child,
    ),
  );
}

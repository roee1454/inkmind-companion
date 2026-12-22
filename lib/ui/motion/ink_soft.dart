import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/display_look.dart';
import 'ink_live.dart';
import 'ink_mesh.dart';
import 'press_touch.dart';

/// Whether the ink of the shared components itself moves here: a look that flows, and nobody asked for less motion.
bool inkFlows(BuildContext context) =>
    DisplayScope.of(context).components.flows && !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);

/// The filled surface of a button, soft like ink in the looks that flow: it gives under the finger where it is touched,
/// bulges below it, and sloshes back when let go. In the lively look a drop runs off it, unless [drips] is off (red ink
/// never drips).
///
/// At rest, and in every other look, it is a plain rounded box.
class InkSoft extends StatefulWidget {
  const InkSoft({super.key, required this.color, required this.radius, required this.child, this.border, this.enabled = true, this.drips = true});

  final Color color;
  final double radius;
  final BoxBorder? border;

  /// Off: it does not answer the finger.
  final bool enabled;
  final bool drips;
  final Widget child;

  @override
  State<InkSoft> createState() => _InkSoftState();
}

class _InkSoftState extends State<InkSoft> with SingleTickerProviderStateMixin {
  late final _clock = InkClock(this, _step);
  _SoftBox? _box;
  PressTouch? _touch;
  late InkLook _look;
  bool _flows = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _look = DisplayScope.of(context).components;
    _flows = inkFlows(context);
    if (!_flows && _box != null) {
      _clock.stop();
      _box = null;
    }
    final touch = PressTouch.of(context);
    if (touch == _touch) return;
    _touch?.removeListener(_touched);
    _touch = touch?..addListener(_touched);
  }

  // A scroll that began on the button took the touch: the ink lets go and keeps its drop.
  void _touched() {
    if (!_touch!.held && _touch!.cancelled) _box?.free(drop: false);
  }

  @override
  void dispose() {
    _touch?.removeListener(_touched);
    _clock.dispose();
    super.dispose();
  }

  bool _step(double dt) => _box?.step(dt) ?? false;

  void _down(PointerDownEvent e) {
    final size = context.size;
    if (!_flows || !widget.enabled || size == null || e.buttons & kPrimaryButton == 0) return;
    final now = _box;
    final box = now != null && now.size == size ? now : _box = _SoftBox(size, widget.radius);
    setState(() {});
    box.press(e.localPosition.dx, lively: _look == InkLook.lively, drips: widget.drips);
    _clock.wake();
  }

  void _up(PointerEvent _) => _box?.free();

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: _down,
    onPointerUp: _up,
    onPointerCancel: _up,
    child: CustomPaint(
      painter: _SoftPainter(_box, color: widget.color, radius: widget.radius, border: widget.border, repaint: _flows ? _clock : null),
      child: widget.child,
    ),
  );
}

class _SoftBox {
  _SoftBox(this.size, double radius)
    : _outline = inkBoxOutline(Offset.zero & size, radius),
      _top = InkWave(size.width, points: 30, pull: 220, spread: 1100, damping: 7, pinned: true),
      _bottom = InkWave(size.width, points: 30, pull: 170, spread: 900, damping: 5, pinned: true);

  final Size size;
  final List<(Offset, Offset)> _outline;
  final InkWave _top;
  final InkWave _bottom;
  final _runs = <InkRunner>[];
  final _drops = InkDrops(gravity: 1300);
  bool _held = false;
  bool _lively = false;
  double _x = 0;

  // A narrow button gives less, so it keeps its shape.
  double get _give => math.min(1, size.width / 150);

  void press(double x, {required bool lively, required bool drips}) {
    _held = true;
    _lively = lively;
    _x = x.clamp(math.min(18, size.width / 2), math.max(size.width - 18, size.width / 2)).toDouble();
    final force = 150 * _give * (lively ? 1 : 0.62);
    _top.hit(_x, -force, 24);
    _bottom.hit(_x, force, 26);
    if (lively && drips) {
      _runs.add(InkRunner(x: _x, length: 15 * _give, width: 6 + 3 * _give, reach: 1.05, rest: 0)..feed());
    }
  }

  void free({bool drop = true}) {
    if (!drop) {
      for (final r in _runs) {
        r.withdraw();
      }
    }
    if (!_held) return;
    _held = false;
    _top.hit(_x, 90 * _give, 22);
    _bottom.hit(_x, -90 * _give, 24);
  }

  bool step(double dt) {
    if (_held) {
      _top.hold(_x, (_lively ? -3.4 : -2.2) * _give, 30);
      _bottom.hold(_x, (_lively ? 3 : 2) * _give, 36);
    }
    _top.step(dt);
    _bottom.step(dt);
    for (final r in _runs) {
      r.step(dt, (below, radius) {
        _drops.add(InkFlight(r.x, size.height + below, radius, tail: 1.2, dries: 96));
        _bottom.hit(r.x, -40);
      });
    }
    _runs.removeWhere((r) => r.still);
    _drops.step(dt);
    return !still;
  }

  bool get still => !_held && _top.still && _bottom.still && _runs.isEmpty && _drops.still;

  void paint(Canvas canvas, Paint fill, Paint? line) {
    final body = [
      for (final (at, way) in _outline)
        Offset(at.dx, at.dy + (way.dy < 0 ? _top.at(at.dx) * way.dy : _bottom.at(at.dx) * way.dy)),
    ];
    for (final r in _runs) {
      canvas.drawPath(r.path(size.height + _bottom.at(r.x) - 0.5, root: 4), fill);
    }
    drawInkShape(canvas, body, fill.color);
    if (line != null) canvas.drawPath(inkPolygon(body), line);
    _drops.paint(canvas, fill.color);
  }
}

class _SoftPainter extends CustomPainter {
  _SoftPainter(this.box, {required this.color, required this.radius, required this.border, super.repaint});

  final _SoftBox? box;
  final Color color;
  final double radius;
  final BoxBorder? border;

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = color;
    final b = box;
    if (b != null && b.size == size && !b.still) {
      final side = border?.top;
      final line = side == null
          ? null
          : (Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = side.width
              ..color = side.color);
      b.paint(canvas, fill, line);
      return;
    }
    final rect = Offset.zero & size, corners = BorderRadius.circular(radius);
    canvas.drawRRect(corners.toRRect(rect), fill);
    border?.paint(canvas, rect, borderRadius: corners);
  }

  @override
  bool shouldRepaint(_SoftPainter old) => old.box != box || old.color != color || old.radius != radius || old.border != border;
}

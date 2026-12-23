import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'ink_live.dart';
import 'ink_mesh.dart';

/// The mark of the chosen row in a list that flows up or down to the next one: its head runs ahead, its tail follows
/// through a thinner waist, and it wobbles once it is whole again. The flowing mark of a bar is [InkFlow]; a row is much
/// wider than it is high, so here it is the sides that draw in.
///
/// Heights are those of the middle of the row the mark is on. At rest it is the blot of an `InkBlotPainter`.
class InkRowMark {
  InkRowMark({required this.size, required double at, this.lively = true, double radius = 20, double rough = 1.2, double seed = 5})
    : _head = InkSpring(at, stiffness: lively ? 520 : 300, damping: lively ? 0.8 : 0.95),
      _tail = InkSpring(at, stiffness: lively ? 200 : 240, damping: lively ? 0.82 : 0.95) {
    final box = Rect.fromCenter(center: Offset.zero, width: size.width, height: size.height);
    final outline = inkIslandOutline(box, radius, rough: rough, seed: seed, step: 9, steps: 4);
    // Lying on its side, so what is left and right is the upper and the lower side.
    final (:upper, :lower) = inkSides([for (final p in outline) Offset(p.dy, p.dx)]);
    final from = math.max(upper.first.dx, lower.first.dx), to = math.min(upper.last.dx, lower.last.dx);
    _down = {
      for (final p in outline)
        if (p.dy >= from && p.dy <= to) p.dy,
      for (var y = from; y < to; y += 1.5) y,
      to,
    }.toList()..sort();
    _left = inkHeights(upper, _down);
    _right = inkHeights(lower, _down);
  }

  final Size size;
  final bool lively;

  final InkSpring _head;
  final InkSpring _tail;
  final InkSpring _flat = InkSpring(0, stiffness: 260, damping: 0.42);
  bool _under = false;

  /// The heights down the mark, from its middle, and how far its sides are from there at each.
  late final List<double> _down;
  late final List<double> _left;
  late final List<double> _right;

  /// Where its head is now.
  double get at => _head.x;

  void go(double y) {
    _under = _under || (y - _tail.x).abs() > 8;
    _head.to = _tail.to = y;
  }

  void jump(double y) {
    _head.jump(y);
    _tail.jump(y);
    _flat.jump(0);
    _under = false;
  }

  /// [onArrive] is called when it is whole again on its new row.
  void step(double dt, {VoidCallback? onArrive}) {
    _head.step(dt);
    _tail.step(dt);
    if (_under && (_head.x - _tail.x).abs() <= 8 && (_head.x - _head.to).abs() <= 8) {
      _under = false;
      _flat.velocity = lively ? 5 : 2;
      onArrive?.call();
    }
    _flat.step(dt);
  }

  bool get still => _head.still && _tail.still && _flat.still;

  /// Its left and its right side from the top down, with the row's middle at [x].
  (List<Offset>, List<Offset>) _sides(double x) {
    final h = size.height, low = math.min(_head.x, _tail.x), high = math.max(_head.x, _tail.x);
    final k = ((high - low) / (h * 2.2)).clamp(0.0, 1.0) * (lively ? 1 : 0.55), down = _head.x >= _tail.x, flat = _flat.x * 0.06;
    final one = <Offset>[], other = <Offset>[];
    for (final (i, y) in _down.indexed) {
      final u = inkSmooth((y / h + 0.5).clamp(0.0, 1.0)), toHead = down ? u : 1 - u;
      final waist = 1 - 0.5 * k * math.pow(math.sin(math.pi * (toHead * 1.06).clamp(0.0, 1.0)), 1.2) - 0.3 * k * (1 - toHead);
      final at = inkLerp(low, high, u) + y * (1 + flat), wide = waist * (1 - flat);
      one.add(Offset(x + _left[i] * wide, at));
      other.add(Offset(x + _right[i] * wide, at));
    }
    return (one, other);
  }

  void paint(Canvas canvas, double x, Color color) {
    final (one, other) = _sides(x);
    drawInkRibbon(canvas, one, other, color);
  }

  Path path(double x) {
    final (one, other) = _sides(x);
    return inkPolygon([...one, ...other.reversed]);
  }
}

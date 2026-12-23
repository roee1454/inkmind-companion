import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../motion/ink_live.dart';
import '../motion/ink_mesh.dart';
import '../motion/ink_wet_island.dart';
import 'ink_landing.dart';

/// The end of signing in on a computer: ink that covers the window is wiped aside into the box of the side navigation.
/// Its edge hangs back in the middle, like a cloth that is pulled at both ends, and small beads stay behind and fall. What
/// is left is the navigation, full of ink, which it then goes on with by itself ([InkVessel.sink]).
class InkWipe implements InkArrival {
  InkWipe({required this.screen, required this.target}) {
    // The navigation waits under the ink, and the page beside it arrives as the ink leaves it.
    target.vessel!.hold();
  }

  final Size screen;
  final InkTarget target;

  /// Seconds the ink is on its way.
  static const _way = 0.85;

  /// The furthest the middle of its edge hangs back, and the corners of the navigation.
  static const _bow = 70.0;
  static const _corner = 30.0;

  final InkDrops _beads = InkDrops(gravity: 1100);
  final math.Random _random = math.Random(77);
  double _time = 0;
  double _bead = 0;

  double get _part => inkSegment(_time, 0, _way);
  bool get _there => _time >= _way;

  /// The navigation is at the window's right edge, as in a right-to-left layout: the ink's left edge is the one that
  /// is seen running. Otherwise everything is the other way round.
  bool get _toRight => target.box.center.dx > screen.width / 2;
  double _x(double x) => _toRight ? x : screen.width - x;

  Rect get _home {
    final box = target.box;
    return _toRight ? box : Rect.fromLTRB(screen.width - box.right, box.top, screen.width - box.left, box.bottom);
  }

  @override
  double get turned => inkSmooth(inkSegment(_time, 0.1, _way));

  @override
  bool step(double dt) {
    final was = _there;
    _time += dt;
    _beads
      ..step(dt)
      ..flights.removeWhere((d) => d.y > screen.height + 20);
    if (_there) {
      if (!was) target.vessel!.sink(speed: 80);
      return !_beads.still;
    }
    _bead += dt;
    while (_bead > 0.034 && _part > 0.04 && _part < 0.93) {
      _bead -= 0.034;
      final far = _random.nextDouble();
      _beads.add(
        InkFlight(
          _x(_box.left - 4 - far * 26),
          20 + _random.nextDouble() * (screen.height - 60),
          2.4 + _random.nextDouble() * 4.2,
          vx: (_toRight ? 60 : -60) * far,
          vy: 10,
          tail: 0.5,
        ),
      );
    }
    return true;
  }

  Rect get _box => Rect.lerp((Offset.zero & screen).inflate(40), _home, inkEaseInOut(_part))!;

  @override
  void paint(Canvas canvas, {required Color ink, required Color splash}) {
    if (!_there) {
      final s = inkSmooth((_part * 1.4).clamp(0.0, 1.0)), box = _box;
      _paint(canvas, Rect.fromLTRB(box.left - 7 * (1 - s), box.top - 6 * (1 - s), box.right, box.bottom).shift(InkWetIsland.splashOffset * s), splash);
      _paint(canvas, box, ink);
    }
    _beads.paint(canvas, ink);
  }

  void _paint(Canvas canvas, Rect box, Color color) {
    final corner = math.max(2.0, _corner * (_part * 1.15).clamp(0.0, 1.0));
    final bow = _bow * math.pow(math.sin(math.pi * _part), 1.4), wobble = 5 * (1 - _part);
    final edge = <Offset>[], back = <Offset>[];
    void row(double y) {
      final near = corner - math.min(corner, math.min(y - box.top, box.bottom - y));
      final round = corner - math.sqrt(math.max(0, corner * corner - near * near));
      final hang = bow * math.pow(math.sin(math.pi * inkSegment(y, box.top, box.bottom)), 0.8) + wobble * math.sin(y * 0.021 + _time * 9);
      edge.add(Offset(_x(box.left + round - hang), y));
      back.add(Offset(_x(box.right - round), y));
    }

    const steps = 12;
    for (var i = 0; i < steps; i++) {
      row(box.top + corner * (1 - math.cos(i / steps * math.pi / 2)));
    }
    final straight = box.height - corner * 2, n = (straight / 12).ceil();
    for (var i = 0; i <= n; i++) {
      row(box.top + corner + straight * i / n);
    }
    for (var i = steps - 1; i >= 0; i--) {
      row(box.bottom - corner * (1 - math.cos(i / steps * math.pi / 2)));
    }
    drawInkRibbon(canvas, edge, back, color);
  }
}

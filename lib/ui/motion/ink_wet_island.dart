import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/display_look.dart';
import 'ink_island.dart';
import 'ink_live.dart';

/// A white island that came up out of the ink: paint shows from under it, its lower edge is still wet, and ink hangs
/// from it in drips. The navigation stands on one.
///
/// At rest it is a picture. When the chosen item moves ([knock]) the wet edge answers: it sloshes and the drips bounce,
/// and in the lively look they let go.
class InkWetIsland {
  InkWetIsland({required this.size, this.radius = 30, this.wet = 4.8, List<({double at, double length, double width})>? drips})
    : _low = InkWave(size.width, pull: 120, spread: 700, damping: 4.5, pinned: true),
      _drips = [
        for (final d in drips ?? _navigationDrips) InkRunner(x: size.width * d.at, length: d.length, width: d.width, reach: 0.9),
      ];

  static const _navigationDrips = [(at: 0.2, length: 13.0, width: 6.5), (at: 0.62, length: 7.0, width: 5.0)];

  final Size size;
  final double radius;

  /// How far up from its lower edge the island is wet.
  final double wet;

  final InkWave _low;
  final List<InkRunner> _drips;
  final InkDrops _drops = InkDrops(gravity: 1300);
  int _knocks = 0;

  /// The chosen mark went from [from] to [to] (places along the island).
  void knock({required double from, required double to, required InkLook look}) {
    if (!look.flows) return;
    _low
      ..hit(to, 110, 26)
      ..hit(from, -60, 30);
    if (look == InkLook.lively) {
      _low.hit(to, 90, 22);
      _knocks++;
      for (final (i, d) in _drips.indexed) {
        if (i == 0 || _knocks.isOdd) d.feed();
      }
    } else {
      for (final (i, d) in _drips.indexed) {
        d.nudge(i == 0 ? 6 : 4);
      }
    }
  }

  /// False once it is at rest.
  bool step(double dt) {
    _low.step(dt);
    for (final d in _drips) {
      d.step(dt, (below, radius) {
        _low.hit(d.x, -36);
        _drops.add(InkFlight(d.x, size.height - 2 + below, radius, tail: 1.2, floor: (_) => size.height + 80));
      });
    }
    _drops.step(dt);
    return !(_low.still && _drops.still && _drips.every((d) => d.still));
  }

  void rest() {
    _low.settle();
    _drops.clear();
  }

  static final _shadow = Paint()
    ..color = const Color(0x330A1F4D)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

  void paint(Canvas canvas, {required Color surface, required Color ink, required Color splash}) {
    final box = Offset.zero & size;
    final body = _low.still ? inkIslandPath(box, radius, rough: 1.3) : _moving(box);
    canvas
      ..drawPath(body.shift(const Offset(0, 5)), _shadow)
      ..drawPath(inkIslandPath(box.shift(const Offset(3, 4)), radius, rough: 1.3, seed: 1.3), Paint()..color = splash);
    final fill = Paint()..color = ink;
    for (final d in _drips) {
      canvas.drawPath(d.path(size.height - 1.6 + _low.at(d.x), root: 3), fill);
    }
    canvas
      ..drawPath(body, Paint()..color = surface)
      ..save()
      ..clipPath(body)
      ..drawPath(_wetEdge(), fill)
      ..restore();
    _drops.paint(canvas, ink);
  }

  Path _moving(Rect box) {
    final mid = size.height / 2;
    return inkPolygon([
      for (final p in inkIslandOutline(box, radius, rough: 1.3))
        p.dy > mid ? Offset(p.dx, p.dy + _low.at(p.dx) * inkSmooth(inkSegment(p.dy, mid, size.height))) : p,
    ]);
  }

  /// The ink along the lower edge, up to a line that wanders.
  Path _wetEdge() {
    final foot = size.height + 40;
    final path = Path()..moveTo(-4, foot);
    for (var x = -4.0; x <= size.width + 4; x += 3) {
      path.lineTo(x, size.height - wet + 1.5 * math.sin(x * 0.06 + 1.7) + 0.8 * math.sin(x * 0.13 + 1.6) - _low.at(x) * 0.35);
    }
    return path
      ..lineTo(size.width + 4, foot)
      ..close();
  }
}

/// Paints an [InkWetIsland] that somebody else steps.
class InkWetIslandPainter extends CustomPainter {
  InkWetIslandPainter(this.island, {required this.surface, required this.ink, required this.splash, super.repaint});

  final InkWetIsland island;
  final Color surface;
  final Color ink;
  final Color splash;

  @override
  void paint(Canvas canvas, Size size) => island.paint(canvas, surface: surface, ink: ink, splash: splash);

  /// The island is only looked at: what is laid over it takes the touches.
  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(InkWetIslandPainter old) => old.island != island || old.surface != surface || old.ink != ink || old.splash != splash;
}

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'ink_spill.dart';

/// The outline of an island of ink: a rounded box pulled by hand, so its edge wanders by up to [rough] either way.
/// [seed] gives two islands of one size different edges.
Path inkIslandPath(Rect box, double radius, {double rough = 1.2, double seed = 0, double step = 12}) {
  final edge = inkIslandCorners(box, radius, rough: rough, seed: seed, step: step);
  // A smooth closed line through the middles of the sides.
  final path = Path();
  for (var i = 0; i < edge.length; i++) {
    final before = edge[(i - 1 + edge.length) % edge.length], at = edge[i], after = edge[(i + 1) % edge.length];
    final from = (before + at) / 2, to = (at + after) / 2;
    if (i == 0) path.moveTo(from.dx, from.dy);
    path.quadraticBezierTo(at.dx, at.dy, to.dx, to.dy);
  }
  return path..close();
}

/// The points [inkIslandPath] draws its line by.
List<Offset> inkIslandCorners(Rect box, double radius, {double rough = 1.2, double seed = 0, double step = 12}) {
  final r = math.min(radius, box.shortestSide / 2);
  // Each point of the outline with the way out of the shape there.
  final pts = <(Offset, Offset)>[];
  void line(Offset a, Offset b, Offset out) {
    final n = ((b - a).distance / step).floor();
    for (var i = 1; i < n; i++) {
      pts.add((Offset.lerp(a, b, i / n)!, out));
    }
  }

  void corner(Offset centre, double from) {
    final n = math.max(3, (r * math.pi / 2 / step).floor() + 2);
    for (var i = 0; i <= n; i++) {
      final a = from + i / n * math.pi / 2;
      final out = Offset(math.cos(a), math.sin(a));
      pts.add((centre + out * r, out));
    }
  }

  line(Offset(box.left + r, box.top), Offset(box.right - r, box.top), const Offset(0, -1));
  corner(Offset(box.right - r, box.top + r), -math.pi / 2);
  line(Offset(box.right, box.top + r), Offset(box.right, box.bottom - r), const Offset(1, 0));
  corner(Offset(box.right - r, box.bottom - r), 0);
  line(Offset(box.right - r, box.bottom), Offset(box.left + r, box.bottom), const Offset(0, 1));
  corner(Offset(box.left + r, box.bottom - r), math.pi / 2);
  line(Offset(box.left, box.bottom - r), Offset(box.left, box.top + r), const Offset(-1, 0));
  corner(Offset(box.left + r, box.top + r), math.pi);

  return [
    for (var i = 0; i < pts.length; i++)
      pts[i].$1 + pts[i].$2 * (rough * (0.62 * math.sin(i * 2.4 + seed) + 0.38 * math.sin(i * 5.3 + seed * 1.7))),
  ];
}

/// An island of ink filling its box: the floating navigation, the way back of a page. Paint shows from under it at
/// [splashOffset], a drip can hang from its lower edge, and it can float (a soft shadow under it).
class InkIslandPainter extends CustomPainter {
  const InkIslandPainter({
    required this.ink,
    this.splash,
    this.radius = 30,
    this.rough = 1.3,
    this.seed = 0,
    this.step = 12,
    this.splashOffset = const Offset(3, 4),
    this.dripAt,
    this.dripLength = 12,
    this.dripWidth = 6,
    this.floats = false,
  });

  final Color ink;
  final Color? splash;
  final double radius;
  final double rough;
  final double seed;
  final double step;
  final Offset splashOffset;

  /// Where the drip hangs, as a share of the width from the left; null for none.
  final double? dripAt;
  final double dripLength;
  final double dripWidth;
  final bool floats;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final shape = inkIslandPath(box, radius, rough: rough, seed: seed, step: step);
    if (floats) {
      canvas.drawPath(
        shape.shift(const Offset(0, 7)),
        Paint()
          ..color = const Color(0x520A1F4D)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
      );
    }
    final paint = splash;
    if (paint != null) {
      canvas.drawPath(inkIslandPath(box.shift(splashOffset), radius, rough: rough, seed: seed + 1.3, step: step), Paint()..color = paint);
    }
    final fill = Paint()..color = ink;
    final at = dripAt;
    if (at != null) canvas.drawPath(inkDrip(size.width * at, size.height - 2, dripLength, dripWidth, root: 5), fill);
    canvas.drawPath(shape, fill);
  }

  /// The island is only looked at: what is laid over it takes the touches.
  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(InkIslandPainter old) =>
      old.ink != ink ||
      old.splash != splash ||
      old.radius != radius ||
      old.rough != rough ||
      old.seed != seed ||
      old.dripAt != dripAt ||
      old.dripLength != dripLength ||
      old.floats != floats;
}

/// A blot filling its box, with a fleck beside it: the mark behind the chosen item of an island, or the chosen
/// filter of a capsule. [shown] fades it.
class InkBlotPainter extends CustomPainter {
  const InkBlotPainter({required this.color, this.radius = 22, this.rough = 1.2, this.seed = 5, this.fleck = true, this.shown = 1});

  final Color color;
  final double radius;
  final double rough;
  final double seed;
  final bool fleck;
  final double shown;

  @override
  void paint(Canvas canvas, Size size) {
    if (shown <= 0) return;
    final fill = Paint()..color = color.withValues(alpha: color.a * shown.clamp(0, 1));
    canvas.drawPath(inkIslandPath(Offset.zero & size, radius, rough: rough, seed: seed, step: 9), fill);
    if (fleck) canvas.drawCircle(Offset(-3, size.height - 8), 1.8, fill);
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(InkBlotPainter old) => old.color != color || old.radius != radius || old.rough != rough || old.seed != seed || old.fleck != fleck || old.shown != shown;
}

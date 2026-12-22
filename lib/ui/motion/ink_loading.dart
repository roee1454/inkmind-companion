import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'ink_spill.dart';

/// The loading states in spilled ink: the placeholder shapes of a skeleton, the typing dots and the progress bar.
/// They share the drips of the icons and the logo ([inkDrip]).

double _easeOut(double x) => 1 - math.pow(1 - x, 4).toDouble();

/// A placeholder shape filled with pale ink. A sliver of paint slips out from under it as it breathes out, and a drip
/// or two under it grow longer with the breath.
class InkSkeletonPainter extends CustomPainter {
  InkSkeletonPainter({
    required this.circle,
    required this.radius,
    required this.ink,
    required this.splash,
    required this.slip,
    required this.grown,
  });

  final bool circle;
  final double radius;

  /// The pale ink of the shape and its drips, and the paint under it.
  final Color ink;
  final Color splash;

  /// How far the paint has slipped out from under the shape, in pixels.
  final double slip;

  /// How far the drips have run, 0 to 1 (the first; the second runs when the first draws back).
  final double grown;

  /// The drips of a shape of this [size]: where along its lower edge, how wide, how long at rest and how much longer
  /// when fully run. A wide block gets two heavy ones, a line one or two fine ones, a short line none.
  static List<(double, double, double, double)> dripsFor(Size size) {
    final w = size.width, h = size.height;
    if (h >= 40) {
      return [
        (math.min(w * 0.22, 70), 9, 6, 10),
        if (w >= 120) (w * 0.7, 7, 4, 7),
      ];
    }
    if (w < 44) return const [];
    final fine = math.min(5.5, h * 0.4);
    return [
      (math.max(16, w * 0.3), fine, 2.5, 5),
      if (w >= 150) (w * 0.74, fine * 0.8, 2, 3.5),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final shape = Path();
    if (circle) {
      shape.addOval(box);
    } else {
      shape.addRRect(RRect.fromRectAndRadius(box, Radius.circular(math.min(radius, size.shortestSide / 2))));
    }
    if (slip > 0.05) {
      canvas.drawPath(
        Path.combine(PathOperation.difference, shape.shift(Offset(slip, slip)), shape),
        Paint()..color = splash,
      );
    }
    // The shape and its drips as one outline, so the pale ink is the same shade where they overlap.
    var all = shape;
    if (circle) {
      final r = size.width / 2, x = size.width * 0.38;
      final edge = r + math.sqrt(r * r - (x - r) * (x - r));
      final drip = inkDripOffDisc(Offset(r, r), r, x, edge + r * (0.2 + 0.3 * grown), math.max(3.5, r * 0.26));
      all = Path.combine(PathOperation.union, all, drip);
    } else {
      final marks = dripsFor(size);
      for (var i = 0; i < marks.length; i++) {
        final (x, width, rest, more) = marks[i];
        final run = i.isEven ? grown : 1 - grown;
        final drip = inkDrip(x, size.height, rest + more * run, width, root: math.min(3, size.height / 2));
        all = Path.combine(PathOperation.union, all, drip);
      }
    }
    canvas.drawPath(all, Paint()..color = ink);
  }

  @override
  bool shouldRepaint(InkSkeletonPainter old) =>
      old.slip != slip ||
      old.grown != grown ||
      old.ink != ink ||
      old.splash != splash ||
      old.circle != circle ||
      old.radius != radius;
}

/// Three drops of ink in a row. While they work each one in turn swells into a drip, lets a small drop fall and
/// springs back; [phase] is where in the round they are (0 to 1), or null to stand still.
class InkDotsPainter extends CustomPainter {
  InkDotsPainter({required this.dot, required this.gap, required this.color, required this.phase, required this.rtl});

  /// The width of a drop and the space between two.
  final double dot;
  final double gap;
  final Color color;
  final double? phase;
  final bool rtl;

  /// How far a drip runs below its drop's middle at its longest, in drop widths.
  static const reach = 1.25;

  /// How long one drop's drip is at [p] of its own round (0 to 1 of its longest), and how far its fallen drop is on
  /// its way (0 to 1, or null with none in the air).
  static (double, double?) drip(double p) {
    if (p < 0.34) return (_easeOut(p / 0.3 > 1 ? 1 : p / 0.3), null);
    final x = (p - 0.34) * 1.2;
    // A loose spring: the drip snaps back when its drop lets go.
    const k = 300.0, z = 0.5;
    final w = math.sqrt(k), wd = w * math.sqrt(1 - z * z);
    final back = 1 - math.exp(-z * w * x) * (math.cos(wd * x) + (z * w / wd) * math.sin(wd * x));
    return ((1 - back).clamp(0.0, 1.2), p < 0.8 ? (p - 0.34) / 0.46 : null);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()..color = color;
    final r = dot / 2;
    for (var i = 0; i < 3; i++) {
      final at = r + i * (dot + gap);
      final x = rtl ? size.width - at : at;
      canvas.drawCircle(Offset(x, r), r, ink);
      final t = phase;
      if (t == null) continue;
      final (long, fallen) = drip((t - i * 0.16) % 1);
      canvas.drawPath(inkDrip(x, r, dot * reach * long, dot * 0.86, flow: 0, root: 0), ink);
      if (fallen != null) {
        canvas.drawPath(inkDrop(x, r + dot * (reach + 0.45 + fallen * fallen), dot * 0.3 * (1 - fallen)), ink);
      }
    }
  }

  @override
  bool shouldRepaint(InkDotsPainter old) =>
      old.phase != phase || old.color != color || old.dot != dot || old.gap != gap || old.rtl != rtl;
}

/// A progress bar of ink: the ink runs along the track with a wet, slightly swollen head, and drips where it has
/// already passed.
class InkBarPainter extends CustomPainter {
  InkBarPainter({required this.value, required this.color, required this.track, required this.rtl, this.moving = const []});

  /// 0 to 1.
  final double value;
  final Color color;
  final Color track;
  final bool rtl;

  /// The drips that somebody else draws, because they move.
  final List<bool> moving;

  /// Where along the track ink drips once it has passed, how long the drip gets and how wide it is (the last two in
  /// bar heights, plus a little so a thin bar still shows them).
  static const drips = [(0.16, 1.1, 0.9), (0.42, 0.7, 0.7), (0.67, 1.3, 0.95), (0.88, 0.8, 0.75)];

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height, w = size.width, round = Radius.circular(h / 2);
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, round), Paint()..color = track);
    final v = value.clamp(0.0, 1.0);
    if (v <= 0) return;
    final length = math.max(h, w * v);
    double along(double d) => rtl ? w - d : d;
    var ink = Path()
      ..addRRect(RRect.fromLTRBR(math.min(along(0), along(length)), 0, math.max(along(0), along(length)), h, round));
    for (final (i, (at, long, wide)) in drips.indexed) {
      if (i < moving.length && moving[i]) continue;
      // A drip starts once the ink is past it, and runs as the ink moves on.
      final run = _easeOut(((v - at) * 5).clamp(0.0, 1.0));
      if (run <= 0) continue;
      final drip = inkDrip(along(w * at), h, (h * long + 2.5) * run, h * wide + 1.5, root: h / 2);
      ink = Path.combine(PathOperation.union, ink, drip);
    }
    final paint = Paint()..color = color;
    canvas.drawPath(ink, paint);
    // The wet head, a touch taller than the bar, until the bar is full.
    if (v < 1) canvas.drawCircle(Offset(along(length - h / 2), h / 2), h * 0.8, paint);
  }

  @override
  bool shouldRepaint(InkBarPainter old) =>
      old.value != value || old.color != color || old.track != track || old.rtl != rtl;
}

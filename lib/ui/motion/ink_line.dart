import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'ink_spill.dart';

/// The ink line: the edge of a bar (the top bar's lower edge, the bottom bar's upper edge) drawn as a line of ink with
/// a little paint showing under it. The ink gathers at the place you are in and drips from there, so the line is the
/// bar's selection indicator too. These are its measures and the shape of its edges.
abstract final class InkLine {
  /// The ink's weight at rest, and how much paint shows under it.
  static const double weight = 3;
  static const double peek = 2;

  /// The height the resting line takes at the edge of its bar: the ink, the paint and the wobble of both.
  static const double band = 6;

  /// How much thicker the ink gets where it gathers.
  static const double gather = 4.6;

  /// The lower edge of the ink at [x], from the line's top. Hand-pulled: it wanders by less than a pixel.
  static double inkEdge(double x) => weight + 0.7 * (0.65 * math.sin(x / 37 + 1.1) + 0.35 * math.sin(x / 13.7 + 4.2));

  /// The lower edge of the paint under the ink at [x], from the line's top.
  static double paintEdge(double x) => weight + peek + 0.9 * (0.65 * math.sin(x / 43 + 2.6) + 0.35 * math.sin(x / 16.1 + 0.4));

  /// How much of the gathering is at [x], 0 to 1, for ink gathered around [centre] over [width].
  static double swell(double x, double centre, double width) {
    final d = (x - centre) / (width / 2);
    return math.exp(-d * d);
  }

  /// How long the drips are while the gathered ink is [width] wide and [rest] wide when still: full length at rest,
  /// drawn back into the line while the ink is on the move (it is stretched then), gone at a quarter wider.
  static double dripFor(double width, double rest) => rest <= 0 ? 1 : (1 - (width / rest - 1) / 0.25).clamp(0.0, 1.0);
}

/// Where the ink of a line is gathered: around [centre] (from the left), over [width], with drips at [drip] of their
/// length.
typedef InkGather = ({double centre, double width, double drip});

/// The ink line across the whole width of its box.
///
/// With [hangs] off it is the lower edge of a bar: it lies in the last [InkLine.band] of the box and stays as it is
/// along its length; the place it gathers at is drawn on top of it by [InkGatherPainter] and its drips, which hang
/// below the bar over the page, by [InkLineDripsPainter].
///
/// With [hangs] on it is the upper edge of a bar: it lies at the top of the box, and at [gather] the ink thickens
/// downwards into the bar and drips there.
class InkLinePainter extends CustomPainter {
  const InkLinePainter({required this.ink, required this.splash, this.hangs = false, this.gather});

  final Color ink;
  final Color splash;
  final bool hangs;
  final InkGather? gather;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final y0 = hangs ? 0.0 : size.height - InkLine.band;
    final at = hangs ? gather : null;
    double g(double x) => at == null ? 0 : InkLine.swell(x, at.centre, at.width);
    double inkAt(double x) => InkLine.inkEdge(x) + InkLine.gather * g(x);
    double paintAt(double x) => InkLine.paintEdge(x) + (InkLine.gather + 1.2) * g(x);
    Path strip(double Function(double x) lower) {
      final p = Path()
        ..moveTo(0, y0)
        ..lineTo(w, y0);
      for (var x = w; x > 0; x -= 3) {
        p.lineTo(x, y0 + lower(x));
      }
      return p
        ..lineTo(0, y0 + lower(0))
        ..close();
    }

    final paintFill = Paint()..color = splash;
    final inkFill = Paint()..color = ink;
    canvas.drawPath(strip(paintAt), paintFill);
    if (at != null) {
      final x = at.centre - 12;
      canvas.drawPath(inkDrip(x, y0 + paintAt(x) - 0.5, 5 * at.drip, 4.2, root: 3), paintFill);
    }
    canvas.drawPath(strip(inkAt), inkFill);
    if (at != null) {
      final x = at.centre + 4;
      canvas.drawPath(inkDrip(x, y0 + inkAt(x) - 0.5, 8 * at.drip, 5.6, root: 3), inkFill);
    }
  }

  @override
  bool shouldRepaint(InkLinePainter old) => old.ink != ink || old.splash != splash || old.hangs != hangs || old.gather != gather;
}

/// The place where the ink of a bar's lower edge gathers: a swell on top of the line ([InkLinePainter]), rising into
/// the bar around [centre]. Drawn in a box whose lower edge is the bar's.
class InkGatherPainter extends CustomPainter {
  const InkGatherPainter({required this.ink, required this.centre, required this.width});

  final Color ink;
  final double centre;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final y0 = size.height - InkLine.band;
    final p = Path()..moveTo(centre - width, y0 + 1);
    for (var x = centre - width; x <= centre + width; x += 2) {
      p.lineTo(x, y0 - InkLine.gather * InkLine.swell(x, centre, width));
    }
    canvas.drawPath(
      p
        ..lineTo(centre + width, y0 + 1)
        ..close(),
      Paint()..color = ink,
    );
  }

  @override
  bool shouldRepaint(InkGatherPainter old) => old.ink != ink || old.centre != centre || old.width != width;
}

/// The drips under the place where a bar's lower edge gathers. They hang below the bar, so they are drawn in the
/// overlay above the page; the painter's origin is on the bar's lower edge, and [gather] is measured from it.
class InkLineDripsPainter extends CustomPainter {
  InkLineDripsPainter({required this.ink, required this.splash, required this.gather}) : super(repaint: gather);

  final Color ink;
  final Color splash;
  final ValueListenable<InkGather> gather;

  /// How far the drips hang, at rest.
  static const double inkLength = 11;
  static const double paintLength = 7;

  @override
  void paint(Canvas canvas, Size size) {
    final at = gather.value;
    if (at.drip <= 0) return;
    // The edges wander; a drip starts at the highest its edge gets and reaches up into the line, so it always joins.
    // The paint's drip is drawn over the line, so it may not reach above the lowest the ink gets.
    const top = -InkLine.band;
    canvas.drawPath(inkDrip(at.centre + 13, top + InkLine.weight + InkLine.peek - 0.9, paintLength * at.drip, 4.4, root: 0.4), Paint()..color = splash);
    canvas.drawPath(inkDrip(at.centre - 7, top + InkLine.weight - 0.7, inkLength * at.drip, 5.4, root: 2), Paint()..color = ink);
  }

  @override
  bool shouldRepaint(InkLineDripsPainter old) => old.ink != ink || old.splash != splash || old.gather != gather;
}

/// The mark beside the chosen row of a list that runs down the page (the side navigation): a short stroke of ink
/// pulled down the row's start edge, with paint beside it and a drip at its end. [shown] grows it from the top.
class InkStrokePainter extends CustomPainter {
  const InkStrokePainter({required this.ink, required this.splash, required this.x, required this.outward, this.shown = 1});

  final Color ink;
  final Color splash;

  /// The middle of the stroke, and the side the paint shows on (-1 left, 1 right).
  final double x;
  final double outward;
  final double shown;

  Path _stroke(double x, double from, double to, double weight) {
    final left = <Offset>[], right = <Offset>[];
    const steps = 9;
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final taper = math.pow(math.sin(math.pi * t.clamp(0.04, 0.96)), 0.4).toDouble();
      final half = weight / 2 * taper * (1 + 0.2 * math.sin(i * 2.4 + weight));
      final mid = x + 0.5 * math.sin(i * 1.7 + weight);
      final y = from + (to - from) * t;
      left.add(Offset(mid - half, y));
      right.add(Offset(mid + half, y));
    }
    return Path()..addPolygon([...left, ...right.reversed], true);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (shown <= 0) return;
    final h = size.height;
    final end = 4 + (h - 8) * shown;
    canvas.drawPath(_stroke(x + outward * 3.4, 7, math.max(8, end - 4), 4), Paint()..color = splash);
    final inkFill = Paint()..color = ink;
    canvas.drawPath(_stroke(x, 4, end, 5.6), inkFill);
    final drip = ((shown - 0.6) / 0.4).clamp(0.0, 1.0);
    canvas.drawPath(inkDrip(x, end - 2.5, 11 * drip, 4.8, flow: 0, root: 2), inkFill);
  }

  @override
  bool shouldRepaint(InkStrokePainter old) =>
      old.ink != ink || old.splash != splash || old.x != x || old.outward != outward || old.shown != shown;
}

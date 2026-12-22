import 'dart:math' as math;
import 'dart:ui';

/// The shapes of spilled ink shared by the logo, the loading screen and the loading mark: a rough paint blob whose
/// edge can breathe, and a drip that hangs from a point. The opening video (assets/splash) is drawn with the same
/// numbers, so the loading screen can carry on from its last frame.

/// A small repeatable random source: the same seed gives the same blob on every device and in the video.
class _Rng {
  _Rng(int seed) : _s = seed % 2147483647;

  int _s;

  double next() {
    _s = (_s * 16807) % 2147483647;
    return _s / 2147483647;
  }
}

/// A rough round blob of paint with a few longer spikes, centred on ([cx], [cy]) with radius [radius].
class InkBlob {
  InkBlob(
    this.cx,
    this.cy,
    this.radius,
    int seed, {
    int points = 44,
    double rough = 0.08,
    double spikes = 6,
    double spikeLength = 0.3,
  }) {
    final r = _Rng(seed);
    for (var i = 0; i < points; i++) {
      final angle = i / points * 2 * math.pi + (r.next() - 0.5) * 0.09;
      var reach = 1 + (r.next() - 0.5) * 2 * rough;
      if (r.next() < spikes / points) reach *= 1 + spikeLength * (0.75 + r.next() * 0.5);
      _points.add((angle, reach, 1.2 + r.next() * 1.9, r.next() * 6.28));
    }
  }

  final double cx;
  final double cy;
  final double radius;

  /// Angle, reach (1 = on the radius), wobble speed and wobble phase of every point of the outline.
  final List<(double, double, double, double)> _points = [];

  /// How far the outline is from the middle toward [angle], as a share of [radius].
  double reachAt(double angle) {
    final n = _points.length, turn = angle % (2 * math.pi);
    for (var i = 0; i < n; i++) {
      final a = _points[i], b = _points[(i + 1) % n];
      final from = a.$1, to = b.$1 + (i == n - 1 ? 2 * math.pi : 0);
      final at = turn < _points.first.$1 && i == n - 1 ? turn + 2 * math.pi : turn;
      if (at < from || at > to) continue;
      final u = (at - from) / (to - from);
      return a.$2 + (b.$2 - a.$2) * u * u * (3 - 2 * u);
    }
    return 1;
  }

  /// Points along the outline, [steps] to each of its curves, for fitting drips to it ([inkDripOffEdge]). Takes what
  /// [path] takes.
  List<Offset> outline({double scale = 1, double time = 0, double wobble = 0, Offset shift = Offset.zero, int steps = 5}) {
    final pts = _corners(scale, time, wobble, shift);
    final n = pts.length;
    Offset mid(Offset a, Offset b) => Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
    final out = <Offset>[];
    for (var i = 0; i < n; i++) {
      // One curve of the outline: between the middles of two sides, bent towards the corner.
      final from = mid(pts[(i + n - 1) % n], pts[i]), to = mid(pts[i], pts[(i + 1) % n]), bend = pts[i];
      for (var k = 0; k < steps; k++) {
        final t = k / steps;
        out.add(from * ((1 - t) * (1 - t)) + bend * (2 * t * (1 - t)) + to * (t * t));
      }
    }
    return out;
  }

  List<Offset> _corners(double scale, double time, double wobble, Offset shift) => [
    for (final (angle, reach, speed, phase) in _points)
      Offset(
        cx + shift.dx + radius * scale * reach * (1 + wobble * math.sin(time * speed + phase)) * math.cos(angle),
        cy + shift.dy + radius * scale * reach * (1 + wobble * math.sin(time * speed + phase)) * math.sin(angle),
      ),
  ];

  /// The outline at [scale] of its size. With [wobble] above 0 every point breathes in and out by that share of its
  /// reach, each at its own pace, as [time] (seconds) runs. [shift] moves the whole blob.
  Path path({double scale = 1, double time = 0, double wobble = 0, Offset shift = Offset.zero}) {
    final pts = _corners(scale, time, wobble, shift);
    final n = pts.length;
    Offset mid(Offset a, Offset b) => Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
    final start = mid(pts[n - 1], pts[0]);
    final out = Path()..moveTo(start.dx, start.dy);
    for (var i = 0; i < n; i++) {
      final m = mid(pts[i], pts[(i + 1) % n]);
      out.quadraticBezierTo(pts[i].dx, pts[i].dy, m.dx, m.dy);
    }
    return out..close();
  }
}

/// The measures of a drip [length] long that ends in a drop [width] wide. A short drip has no neck; [thin] is how thin
/// the neck of a long one gets (1 = as wide as the drop). The icons are drawn with the same numbers
/// (tool/icons/shapes.js).
///
/// A drip that is about to let go is heavier at its end and thinner above it: [bulb] is how much fatter the drop is
/// (1 = as drawn at rest), [pinch] how far the neck has closed, 0 at rest to 1, a thread about to snap.
class InkDripSize {
  InkDripSize(double length, double width, {double thin = 0.72, double bulb = 1, double pinch = 0}) {
    final half = width / 2;
    final rest = math.min(half, length * 0.45);
    drop = math.min(half * bulb, length * 0.45);
    necked = ((length - 1.3 * width) / (1.7 * width)).clamp(0.0, 1.0);
    final open = rest * (1 - (1 - thin) * necked);
    start = open + (half - open) * 0.4;
    neck = open + (width * 0.05 - open) * pinch;
  }

  /// The radius of the drop at the end.
  late final double drop;

  /// Half the width of the neck where it is thinnest.
  late final double neck;

  /// Half the width of the drip where it leaves the shape.
  late final double start;

  /// How much of a neck it has, 0 to 1.
  late final double necked;
}

/// One side of the place where a drip leaves a shape: the ink leaves the shape's edge at [from], turns along a ball
/// of radius [round], and runs straight down from height [at].
typedef InkFillet = ({Offset from, double at, double round});

/// How wide the fillets of a drip are, in drip widths, unless told otherwise.
const double inkDripFlow = 0.55;

/// The fillet a drip can have on one [side] (-1 left, 1 right): the largest of the usual size that is done above the
/// drop at the end of the drip, whose middle is at [dropAt]. [fit] places a ball of a given radius against the shape
/// and says where the fillet would be. Null when the drip is too short for any.
InkFillet? inkFillet(double width, double dropAt, double flow, InkFillet Function(double round) fit) {
  for (var round = flow * width; round > 0.12 * width; round *= 0.75) {
    final fillet = fit(round);
    if (fillet.at <= dropAt) return fillet;
  }
  return null;
}

/// The outline of a drip with its middle on [x] and its lowest point at [tip]. On each side the ink flows out of the
/// shape in a fillet ([left], [right]); a side without one swells out of the drip's middle instead, between [top] and
/// a little below [y]. Lower down the drip narrows into a neck and ends in a round drop. The outline is closed at
/// [top], which has to be inside the shape the drip hangs from.
Path inkDripPath(double x, double y, double top, double tip, InkDripSize size, InkFillet? left, InkFillet? right) {
  final r = size.drop, n = size.neck, n0 = size.start;
  final dropAt = tip - r;
  final start = math.min(math.max(left?.at ?? y, right?.at ?? y), dropAt);
  final neckFrom = math.min(start + r * 0.15, dropAt);
  final neckAt = math.max(neckFrom, dropAt - r * (0.9 + 1.1 * size.necked));
  final swell = math.min(y + r * (left != null || right != null ? 0.7 : 1.3), neckAt);
  final out = Path();
  if (left != null) {
    out
      ..moveTo(left.from.dx, top)
      ..lineTo(left.from.dx, left.from.dy)
      ..arcToPoint(Offset(x - n0, left.at), radius: Radius.circular(left.round));
  } else {
    out
      ..moveTo(x, top)
      ..cubicTo(x - n0 * 0.15, top + (swell - top) * 0.6, x - n0, swell - (swell - top) * 0.5, x - n0, swell);
  }
  out
    ..lineTo(x - n0, neckFrom)
    ..cubicTo(x - n0, neckFrom + (neckAt - neckFrom) * 0.5, x - n, neckAt - (neckAt - neckFrom) * 0.5, x - n, neckAt)
    ..cubicTo(x - n, neckAt + (dropAt - neckAt) * 0.55, x - r, dropAt - (dropAt - neckAt) * 0.5, x - r, dropAt)
    ..arcToPoint(Offset(x + r, dropAt), radius: Radius.circular(r), clockwise: false)
    ..cubicTo(x + r, dropAt - (dropAt - neckAt) * 0.5, x + n, neckAt + (dropAt - neckAt) * 0.55, x + n, neckAt)
    ..cubicTo(x + n, neckAt - (neckAt - neckFrom) * 0.5, x + n0, neckFrom + (neckAt - neckFrom) * 0.5, x + n0, neckFrom);
  if (right != null) {
    out
      ..lineTo(x + n0, right.at)
      ..arcToPoint(right.from, radius: Radius.circular(right.round))
      ..lineTo(right.from.dx, top);
  } else {
    out
      ..lineTo(x + n0, swell)
      ..cubicTo(x + n0, swell - (swell - top) * 0.5, x + n0 * 0.15, top + (swell - top) * 0.6, x, top);
  }
  return out..close();
}

/// A drip of ink running [length] down from the point ([x], [y]) on the lower edge of a shape, ending in a drop
/// [width] wide. The edge may slope ([slope], how much lower it gets per step to the right). The ink flows out of the
/// edge in fillets [flow] drip widths wide; with [flow] 0 the drip just carries on from a line of its own width.
/// The outline reaches [root] above the edge, into the shape. [bulb] and [pinch]: see [InkDripSize].
Path inkDrip(
  double x,
  double y,
  double length,
  double width, {
  double slope = 0,
  double flow = inkDripFlow,
  double root = 2,
  double bulb = 1,
  double pinch = 0,
}) {
  if (length <= width * 0.08) return Path();
  final size = InkDripSize(length, width, bulb: bulb, pinch: pinch);
  final tip = y + length;
  final steep = math.sqrt(1 + slope * slope);
  // A neck that is closing needs room between the fillets and the drop to narrow in.
  final room = (size.start - size.neck) * 1.2 * math.min(1, pinch * 3);
  InkFillet? side(int s) => flow <= 0
      ? null
      : inkFillet(width, tip - size.drop - room, flow, (round) {
          // A ball of this radius, beside the drip, pushed up against the edge.
          final cx = x + s * (size.start + round);
          final cy = y + slope * (cx - x) + round * steep;
          return (from: Offset(cx + round * slope / steep, cy - round / steep), at: cy, round: round);
        });
  final left = side(-1), right = side(1);
  final top = math.min(y, math.min(left?.from.dy ?? y, right?.from.dy ?? y)) - root;
  return inkDripPath(x, y, top, tip, size, left, right);
}

/// A drip running down from the lower edge of a disc ([centre], [radius]) at [x], to the height [tip].
Path inkDripOffDisc(Offset centre, double radius, double x, double tip, double width, {double flow = inkDripFlow}) {
  final dx = x - centre.dx;
  final y = centre.dy + math.sqrt(math.max(0, radius * radius - dx * dx));
  if (tip - y <= width * 0.08) return Path();
  final size = InkDripSize(tip - y, width);
  InkFillet? side(int s) => inkFillet(width, tip - size.drop, flow, (round) {
    // A ball of this radius, beside the drip, pushed up against the disc.
    final cx = x + s * (size.start + round), reach = radius + round;
    final cy = centre.dy + math.sqrt(math.max(0, reach * reach - (cx - centre.dx) * (cx - centre.dx)));
    final ball = Offset(cx, cy);
    return (from: centre + (ball - centre) * (radius / reach), at: cy, round: round);
  });
  final left = side(-1), right = side(1);
  final top = math.min(y, math.min(left?.from.dy ?? y, right?.from.dy ?? y)) - radius * 0.1;
  return inkDripPath(x, y, top, tip, size, left, right);
}

/// A drip running down to the height [tip] from the lower edge of a shape whose outline is the closed line through
/// [edge] (see [InkBlob.outline]), under [x]. The fillets are fitted to the outline as it is, so the drip stays joined
/// to an edge that is rough or moving.
Path inkDripOffEdge(
  List<Offset> edge,
  double x,
  double tip,
  double width, {
  double flow = inkDripFlow,
  double root = 12,
  double bulb = 1,
  double pinch = 0,
}) {
  final n = edge.length;
  // The lowest place where the outline passes [x].
  double? under(double at) {
    double? found;
    for (var i = 0; i < n; i++) {
      final a = edge[i], b = edge[(i + 1) % n];
      if ((a.dx - at) * (b.dx - at) > 0 || a.dx == b.dx) continue;
      final y = a.dy + (b.dy - a.dy) * (at - a.dx) / (b.dx - a.dx);
      if (found == null || y > found) found = y;
    }
    return found;
  }

  final y = under(x);
  if (y == null || tip - y <= width * 0.08) return Path();
  final size = InkDripSize(tip - y, width, bulb: bulb, pinch: pinch);
  final room = (size.start - size.neck) * 1.2 * math.min(1, pinch * 3);
  InkFillet? side(int s) => inkFillet(width, tip - size.drop - room, flow, (round) {
    final cx = x + s * (size.start + round);
    // The stretch of outline a ball beside the drip can touch.
    final near = [
      for (var i = 0; i < n; i++)
        if ((edge[i].dx - cx).abs() < round * 1.6 || (edge[(i + 1) % n].dx - cx).abs() < round * 1.6) (edge[i], edge[(i + 1) % n]),
    ];
    Offset nearest(Offset p) {
      var best = Offset.infinite, far = double.infinity;
      for (final (a, b) in near) {
        final ab = b - a, len = ab.distanceSquared;
        final t = len == 0 ? 0.0 : (((p - a).dx * ab.dx + (p - a).dy * ab.dy) / len).clamp(0.0, 1.0);
        final q = a + ab * t, d = (p - q).distanceSquared;
        if (d < far) {
          far = d;
          best = q;
        }
      }
      return best;
    }

    // Push the ball up against the outline: lower it from the edge until it only just touches.
    var lo = under(cx) ?? y, hi = lo + round * 3;
    for (var i = 0; i < 14; i++) {
      final mid = (lo + hi) / 2;
      if ((nearest(Offset(cx, mid)) - Offset(cx, mid)).distance > round) {
        hi = mid;
      } else {
        lo = mid;
      }
    }
    return (from: near.isEmpty ? Offset(cx, hi - round) : nearest(Offset(cx, hi)), at: hi, round: round);
  });
  final left = side(-1), right = side(1);
  final top = math.min(y, math.min(left?.from.dy ?? y, right?.from.dy ?? y)) - root;
  return inkDripPath(x, y, top, tip, size, left, right);
}

/// A falling drop of ink, pointed at the top, whose round part has radius [r] and its middle at ([x], [y]).
Path inkDrop(double x, double y, double r) {
  if (r <= 0) return Path();
  return Path()
    ..moveTo(x, y - r * 2.1)
    ..cubicTo(x + r * 0.8, y - r * 1.1, x + r, y - r * 0.55, x + r, y)
    ..arcToPoint(Offset(x - r, y), radius: Radius.circular(r))
    ..cubicTo(x - r, y - r * 0.55, x - r * 0.8, y - r * 1.1, x, y - r * 2.1)
    ..close();
}

/// One round of a drip's life on the loading screen, [phase] from 0 to 1: it slowly grows heavy, swells, lets a drop
/// go and springs back. Returns how long it is (1 = its resting length) and how far its drop has fallen (0 to 1, or
/// null while no drop is in the air).
(double, double?) inkDripCycle(double phase) {
  double easeOut(double x) => 1 - math.pow(1 - x, 4).toDouble();
  if (phase < 0.55) return (1 + 0.55 * easeOut(phase / 0.55), null);
  if (phase < 0.68) return (1.55 + 0.12 * math.sin((phase - 0.55) / 0.13 * math.pi), null);
  final u = (phase - 0.68) / 0.32;
  final x = u * 0.9;
  // The same spring as the app's, a little looser, so the drip wobbles when the drop lets go.
  const k = 260.0, z = 0.55;
  final w = math.sqrt(k), wd = w * math.sqrt(1 - z * z);
  final spring = x <= 0 ? 0.0 : 1 - math.exp(-z * w * x) * (math.cos(wd * x) + (z * w / wd) * math.sin(wd * x));
  return (1.55 - 0.55 * spring, u);
}

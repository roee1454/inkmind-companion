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

  /// The outline at [scale] of its size. With [wobble] above 0 every point breathes in and out by that share of its
  /// reach, each at its own pace, as [time] (seconds) runs. [shift] moves the whole blob.
  Path path({double scale = 1, double time = 0, double wobble = 0, Offset shift = Offset.zero}) {
    final pts = [
      for (final (angle, reach, speed, phase) in _points)
        Offset(
          cx + shift.dx + radius * scale * reach * (1 + wobble * math.sin(time * speed + phase)) * math.cos(angle),
          cy + shift.dy + radius * scale * reach * (1 + wobble * math.sin(time * speed + phase)) * math.sin(angle),
        ),
    ];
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

/// A drip of ink hanging [length] down from ([x], [y]), [width] wide at its root: a tapering neck that ends in a bulb.
/// It starts [root] above the point, so it joins the shape it hangs from.
Path inkDrip(double x, double y, double length, double width, {double root = 2}) {
  final out = Path();
  if (length <= 0.5) return out;
  final h = width / 2, b = h * 1.08, bottom = y + length;
  out
    ..moveTo(x - h, y - root)
    ..lineTo(x - h, y);
  if (length < b * 2.4) {
    // Too short for a neck: a round tongue.
    out.arcToPoint(Offset(x + h, y), radius: Radius.elliptical(h, length), clockwise: false);
  } else {
    out
      ..cubicTo(x - h, y + length * 0.45, x - h * 0.45, bottom - b * 2.6, x - b, bottom - b)
      ..arcToPoint(Offset(x + b, bottom - b), radius: Radius.circular(b), clockwise: false)
      ..cubicTo(x + h * 0.45, bottom - b * 2.6, x + h, y + length * 0.45, x + h, y);
  }
  return out
    ..lineTo(x + h, y - root)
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

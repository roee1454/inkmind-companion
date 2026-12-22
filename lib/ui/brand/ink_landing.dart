import 'dart:math' as math;

import 'package:flutter/material.dart' show Color;
import 'package:flutter/widgets.dart';

import '../motion/ink_island.dart';
import '../motion/ink_live.dart';
import '../motion/ink_spill.dart';

/// Where ink runs to: the navigation's box and the middle of its chosen item. [island]: it is the island with a blot
/// under the chosen item; the plain bar has nothing to gather in.
typedef InkTarget = ({Rect box, Offset mark, bool island});

/// Everything between the line [top] and the height [foot], the whole [width] of the screen.
Path _under(double width, double foot, double Function(double x) top) {
  final path = Path()..moveTo(-2, foot);
  for (var x = -2.0; x < width + 2; x += 5) {
    path.lineTo(x, top(x));
  }
  return path
    ..lineTo(width + 2, top(width + 2))
    ..lineTo(width + 2, foot)
    ..close();
}

/// Ink that collects at the foot of the screen, drop by drop, while the app loads.
class InkPool extends ChangeNotifier {
  Size _size = Size.zero;
  InkWave _wave = InkWave(390, points: 52, pull: 70, spread: 760, damping: 1.7);
  final InkSpring _level = InkSpring(0, stiffness: 40, damping: 1);
  double _wide = 0;
  double _centre = 0;
  int _caught = 0;

  /// How deep it gets drop by drop, and how deep the ink that runs to the navigation is at least.
  static const _deepest = 82.0;
  static const _flood = 92.0;

  set size(Size size) {
    if (size == _size) return;
    if (size.width != _size.width) {
      _wave = InkWave(size.width, points: (size.width / 7.5).round().clamp(24, 220), pull: 70, spread: 760, damping: 1.7);
    }
    _size = size;
  }

  bool get isEmpty => _level.x < 0.5;
  InkWave get wave => _wave;
  double get surface => _size.height - _level.x;

  double _share(double x) => ((_wide - (x - _centre).abs()) / math.max(30, _wide * 0.55)).clamp(0.0, 1.0);

  /// The height of the ink at [x]; the foot of the screen where there is none.
  double top(double x) {
    final share = _share(x);
    return _size.height - _level.x * inkSmooth(share) - _wave.at(x) * share;
  }

  /// A drop fell in.
  void catchDrop(double x, double radius) {
    if (_caught++ == 0) _centre = x;
    _wide += (_caught < 3 ? 110 : 150) * math.max(1, _size.width / 390);
    _level.to = math.min(_deepest, _level.to + (_caught < 3 ? 13 : 10));
    _wave.hit(x, -150 * math.min(1, radius / 7), 13);
  }

  void ripple(double x) => _wave.hit(x, -22, 8);

  /// Lets it fill up at once: it is about to run to the navigation.
  void flood() {
    if (_caught == 0) _centre = _size.width / 2;
    _wide = _size.width * 3;
    _level
      ..stiffness = 190
      ..to = math.max(_level.to, _flood);
    _wave
      ..hit(_size.width * 0.24, 120, 60)
      ..hit(_size.width * 0.77, 150, 70);
  }

  /// False when nothing moves.
  bool step(double dt) {
    _wave.step(dt);
    _level.step(dt);
    notifyListeners();
    return !(_wave.still && _level.still);
  }

  void paint(Canvas canvas, {required Color ink, required Color splash}) {
    if (isEmpty) return;
    final deep = _level.x, foot = _size.height + 6;
    Path under(double lift, double amount, double waves) {
      return _under(_size.width, foot, (x) {
        final share = _share(x);
        final wander = amount * math.sin(x * waves + lift) * (deep / 30).clamp(0.0, 1.0) + lift * (deep / 24).clamp(0.0, 1.0);
        return top(x) + inkSmooth(share) * wander + (share <= 0 ? 6 : 0);
      });
    }

    canvas
      ..drawPath(under(-6, 4, 0.031), Paint()..color = splash)
      ..drawPath(under(0, 1.6, 0.052), Paint()..color = ink);
  }
}

class _Bit {
  _Bit(double x, this.y, this.radius) : place = InkSpring(x, stiffness: 60, damping: 1);
  final InkSpring place;
  final double y;
  final double radius;
  double age = 0;
}

/// The end of the opening and of signing in: ink that covers the screen, or stands in a pool at its foot, runs together
/// into the navigation's island and from there into the mark of the chosen item. The navigation itself is already
/// there, under it. Where there is no island to run to, the ink drains away down the screen.
class InkLanding {
  /// From a pool.
  InkLanding.pool(InkPool pool, {required this.screen, this.target}) : _wave = pool.wave, _from = pool.surface, _whole = false {
    _start();
  }

  /// From ink that covers the whole screen.
  InkLanding.whole({required this.screen, this.target})
    : _wave = InkWave(screen.width, points: (screen.width / 7.5).round().clamp(24, 220), pull: 60, spread: 700, damping: 1.9),
      _from = -30,
      _whole = true {
    _start();
  }

  final Size screen;
  final InkTarget? target;
  final InkWave _wave;
  final double _from;
  final bool _whole;

  /// Seconds since it began.
  double time = 0;

  /// The ink has run together into the island, 0 to 1, and from there into the mark.
  late final InkSpring _together = InkSpring(0, stiffness: _whole ? 95 : 105, damping: 0.8);
  final InkSpring _home = InkSpring(0, stiffness: 30, damping: 1);

  /// The surface of ink that only drains.
  late final InkSpring _level = InkSpring(_from, stiffness: _whole ? 30 : 60, damping: 0.95);

  final InkDrops _drops = InkDrops(gravity: 1300);
  late final List<InkRunner> _hanging;
  final Set<InkRunner> _fed = {};

  /// Ink left behind on the way to the mark, that runs after it.
  final List<(double, double, double)> _toLeave = [(0.148, 5.2, 18), (0.377, 3.6, 9), (0.612, 4.4, 0)];
  final List<_Bit> _bits = [];

  static const _blot = Size(72, 54);
  static final _blotEdge = inkIslandOutline(
    Rect.fromCenter(center: Offset.zero, width: _blot.width, height: _blot.height),
    22,
    seed: 5,
    step: 9,
    steps: 4,
  );

  bool get _gathers => target?.island ?? false;

  /// The ink reaches the mark last from the far end of the island; everything is worked out as if that were the left.
  bool get _flipped => _gathers && target!.mark.dx < target!.box.center.dx;
  double get _mark => _flipped ? target!.box.left + target!.box.right - target!.mark.dx : target!.mark.dx;

  void _start() {
    _hanging = [
      if (_gathers)
        for (final (at, length, width) in const [(0.158, 11.0, 8.0), (0.48, 15.0, 9.0), (0.803, 9.0, 7.0)])
          InkRunner(x: target!.box.left + target!.box.width * at, length: length, width: width, reach: 1, rest: 0),
    ];
    if (_gathers) {
      _together.to = 1;
      if (_whole) {
        _wave
          ..hit(screen.width * 0.23, 170, 60)
          ..hit(screen.width * 0.77, 220, 70);
      }
    } else {
      _level.to = screen.height + 60;
      _wave
        ..hit(screen.width * 0.2, _whole ? -260 : -120, 70)
        ..hit(screen.width * 0.74, _whole ? 240 : 130, 80);
    }
  }

  double get _tail => inkLerp(target!.box.left + 36, _mark, inkSmooth(_home.x.clamp(0.0, 1.0)));

  /// How far the ink's colour has turned from the page's into the navigation's, 0 to 1.
  double get turned => inkSmooth(inkSegment(time, 0.1, 0.85));

  /// False once there is nothing left to paint.
  bool step(double dt) {
    time += dt;
    _wave.step(dt);
    if (!_gathers) {
      _level.step(dt);
      return _level.x < screen.height + 24 && time < 3;
    }
    final box = target!.box;
    _together.step(dt);
    if (time > 0.56) _home.to = 1;
    _home.step(dt);
    for (final (i, r) in _hanging.indexed) {
      if (time > 0.04 + i * 0.05 && _fed.add(r)) r.feed(seconds: 0.27);
      r.step(dt, (below, radius) => _drops.add(InkFlight(r.x, box.bottom - 2 + below, radius, tail: 1.2)));
    }
    _drops.step(dt);
    while (_toLeave.isNotEmpty && _tail - 30 > box.left + box.width * _toLeave.first.$1) {
      final (at, radius, off) = _toLeave.removeAt(0);
      _bits.add(_Bit(box.left + box.width * at, box.center.dy + off - 9, radius));
    }
    for (final b in _bits) {
      b.age += dt;
      if (b.age > 0.16) {
        b.place
          ..to = _mark
          ..step(dt);
      }
    }
    _bits.removeWhere((b) => b.place.x > _mark - 34);
    return time < 2.4 && !(_home.x > 0.995 && _bits.isEmpty && _drops.still);
  }

  void paint(Canvas canvas, {required Color ink, required Color splash}) {
    final fill = Paint()..color = ink, under = Paint()..color = splash;
    if (!_gathers) return _drain(canvas, fill, under);
    if (_home.x < 0.004) return _gather(canvas, fill, under);
    // From here on the chosen item shows through the mark: what is under the ink there is the same blot.
    final shown = inkSegment(time, 0.95, 1.2);
    if (shown > 0) canvas.saveLayer(null, Paint());
    canvas.save();
    if (_flipped) {
      canvas
        ..translate(target!.box.left + target!.box.right, 0)
        ..scale(-1, 1);
    }
    _runHome(canvas, fill);
    canvas.restore();
    _drops.paint(canvas, ink);
    if (shown > 0) {
      canvas
        ..drawPath(
          inkPolygon([for (final p in _blotEdge) p + target!.mark]),
          Paint()
            ..blendMode = BlendMode.dstOut
            ..color = Color.fromRGBO(0, 0, 0, shown),
        )
        ..restore();
    }
  }

  /// The big shape shrinks into the island.
  void _gather(Canvas canvas, Paint fill, Paint under) {
    final box = target!.box, sprung = _together.x;
    // On the long way from the whole screen a spring's swing past the end would be many pixels.
    final p = sprung > 1 ? 1 + (sprung - 1) * (_whole ? 0.22 : 1) : sprung;
    final from = _whole
        ? Rect.fromLTRB(-16, -30, screen.width + 16, screen.height + 26)
        : Rect.fromLTRB(-14, _from, screen.width + 14, screen.height + 24);
    final q = Rect.fromLTWH(
      inkLerp(from.left, box.left, p),
      inkLerp(from.top, box.top, p),
      inkLerp(from.width, box.width, p),
      inkLerp(from.height, box.height, p),
    );
    final radius = math.max(2.0, inkLerp(0, 30, (p * 1.15).clamp(0.0, 1.0)));
    final s = (p * 1.4).clamp(0.0, 1.0);
    canvas.drawPath(
      inkIslandPath(q.shift(Offset(3 * s, inkLerp(-6, 4, s))), radius, rough: inkLerp(3.4, 1.3, p.clamp(0.0, 1.0)), seed: 1.3),
      under,
    );
    final mid = q.top + math.min(q.height / 2, 60);
    canvas.drawPath(
      inkPolygon([
        for (final at in inkIslandOutline(q, radius, rough: 1.3))
          at.dy < mid ? at.translate(0, -_wave.at(at.dx.clamp(0, screen.width)) * inkSmooth(inkSegment(mid - at.dy, 0, 30))) : at,
      ]),
      fill,
    );
    for (final r in _hanging) {
      canvas.drawPath(r.path(q.bottom - 2, root: 6), fill);
    }
    _drops.paint(canvas, fill.color);
  }

  /// The ink on the island draws back into the mark: its near end first, its far end through a thin waist.
  void _runHome(Canvas canvas, Paint fill) {
    final box = target!.box, mark = _mark, home = _home.x;
    final low = _tail, high = inkLerp(box.right - 36, mark, inkEaseOut((home * 2.2).clamp(0.0, 1.0)));
    final gap = ((high - low) / 90).clamp(0.0, 1.0), thin = inkSegment(home, 0.02, 0.3);
    final tall = inkLerp(box.height / _blot.height, 1, inkEaseOut((home * 2).clamp(0.0, 1.0)));
    for (final r in _hanging) {
      final long = r.current * inkSegment(r.x - low, -20, 14);
      if (long > 0.5) canvas.drawPath(inkDrip(r.x, box.bottom - 2, long, r.width, root: 6, bulb: r.bulb, pinch: r.pinch), fill);
    }
    canvas.drawPath(
      inkPolygon([
        for (final p in _blotEdge)
          () {
            final u = inkSmooth((p.dx / _blot.width + 0.5).clamp(0.0, 1.0));
            final waist = 1 - thin * gap * (0.46 * math.pow(math.sin(math.pi * (u * 1.06).clamp(0.0, 1.0)), 1.2) + 0.3 * (1 - u));
            return Offset(
              inkLerp(low, high, u) + p.dx,
              target!.mark.dy + p.dy * waist * tall + 1.6 * gap * math.sin(u * 13 + time * 9) * (p.dy < 0 ? 1 : 0.6),
            );
          }(),
      ]),
      fill,
    );
    for (final b in _bits) {
      final near = inkSmooth(inkSegment(b.place.x, box.left + box.width * 0.5, mark));
      canvas.drawPath(inkFallingDrop(b.place.x, inkLerp(b.y, target!.mark.dy, near), b.radius * inkEaseOut(inkSegment(b.age, -0.05, 0.12)), 0), fill);
    }
  }

  void _drain(Canvas canvas, Paint fill, Paint under) {
    final calm = ((_level.x / screen.height - 0.83) / 0.14).clamp(0.0, 1.0), foot = screen.height + 60;
    Path sea(double lift, double amount, double waves, double phase) => _under(
      screen.width,
      foot,
      (x) => _level.x - _wave.at(x) + lift + amount * math.sin(x * waves + phase) + amount * 0.5 * math.sin(x * waves * 2.3 + phase * 2),
    );

    canvas
      ..drawPath(sea(inkLerp(-9, -3.4, calm), inkLerp(6, 1.7, calm), 0.021, 2), under)
      ..drawPath(sea(0, inkLerp(3, 1.2, calm), 0.033, 0), fill);
  }
}

/// Paints an [InkPool] or, once it is there, the [InkLanding] it turned into.
class InkArrivalPainter extends CustomPainter {
  InkArrivalPainter({required super.repaint, required this.pool, required this.landing, required this.ink, required this.splash});

  final InkPool? pool;
  final ValueGetter<InkLanding?> landing;
  final Color ink;
  final Color splash;

  @override
  void paint(Canvas canvas, Size size) {
    final landing = this.landing();
    if (landing != null) {
      landing.paint(canvas, ink: ink, splash: splash);
    } else {
      pool?.paint(canvas, ink: ink, splash: splash);
    }
  }

  /// Nothing under it is out of reach.
  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(InkArrivalPainter old) => old.ink != ink || old.splash != splash || old.pool != pool;
}

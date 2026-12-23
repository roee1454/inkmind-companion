import 'dart:math' as math;
import 'dart:ui' show ClipOp;

import 'package:flutter/widgets.dart';

import '../motion/ink_live.dart';
import '../motion/ink_mesh.dart';
import '../motion/ink_wet_island.dart';

/// Where ink that covers the screen, or a pool of it, runs to: the [box] of the navigation, the middle of its chosen item
/// ([mark]), and whether it is an [island]; ink has nowhere to run to in a plain bar. On a computer the navigation is a
/// tall [vessel], which takes the ink over once it has come to its box.
typedef InkTarget = ({Rect box, Offset mark, bool island, InkVessel? vessel});

/// A navigation that ink can fill, and build: the computer's side one.
abstract interface class InkVessel {
  /// The logo at its head, in [space]'s coordinates.
  Rect logoIn(RenderBox space);

  /// It is not there until ink brings it with one of the others.
  void hold();

  /// The logo has just come to its place, and ink runs down from it. The navigation is there as far as the ink has run.
  void runDown();

  /// It stands full of ink, which came in at some [speed] and now sinks to its lower edge.
  void sink({double speed = 0});

  /// It comes up from a little lower, and then its lower edge gets wet.
  void rise();
}

/// What becomes of ink that came over the screen.
abstract interface class InkArrival {
  /// How far the ink's colour has turned from the page's into the navigation's, 0 to 1.
  double get turned;

  /// False once there is nothing left to paint.
  bool step(double dt);

  void paint(Canvas canvas, {required Color ink, required Color splash});
}

/// Ink that collects at the foot of the screen, drop by drop, while the app loads.
class InkPool extends ChangeNotifier {
  Size _size = Size.zero;
  InkWave _wave = InkWave(390, points: 52, pull: 70, spread: 760, damping: 1.7);
  final InkSpring _level = InkSpring(0, stiffness: 40, damping: 1);

  /// How far it reaches to each side of its middle: it spreads there, it is not there at once.
  final InkSpring _wide = InkSpring(0, stiffness: 70, damping: 1);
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

  double _share(double x) => ((_wide.x - (x - _centre).abs()) / math.max(30, _wide.x * 0.55)).clamp(0.0, 1.0);

  /// The height of the ink at [x]; the foot of the screen where there is none.
  double top(double x) {
    final share = _share(x);
    return _size.height - _level.x * inkSmooth(share) - _wave.at(x) * share;
  }

  /// A drop fell in.
  void catchDrop(double x, double radius) {
    if (_caught++ == 0) _centre = x;
    _wide.to += (_caught < 3 ? 110 : 150) * math.max(1, _size.width / 390);
    _level.to = math.min(_deepest, _level.to + (_caught < 3 ? 13 : 10));
    _wave.hit(x, -150 * math.min(1, radius / 7), 13);
  }

  void ripple(double x) => _wave.hit(x, -22, 8);

  /// Lets it fill up at once: it is about to run to the navigation.
  void flood() {
    if (_caught == 0) _centre = _size.width / 2;
    _wide
      ..stiffness = 500
      ..to = _size.width * 3;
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
    _wide.step(dt);
    notifyListeners();
    return !(_wave.still && _level.still && _wide.still);
  }

  void paint(Canvas canvas, {required Color ink, required Color splash}) {
    if (isEmpty) return;
    final deep = _level.x;
    void under(Color color, double Function(double x) wander) => drawInkField(
      canvas,
      color,
      left: -2,
      right: _size.width + 2,
      foot: _size.height + 6,
      edge: (x) {
        final share = _share(x);
        return top(x) + inkSmooth(share) * wander(x) + (share <= 0 ? 6 : 0);
      },
    );

    final calm = (deep / 30).clamp(0.0, 1.0);
    under(splash, (x) => splashRough(x) * calm + splashLift * (deep / 24).clamp(0.0, 1.0));
    under(ink, (x) => inkRough(x) * calm);
  }

  /// How rough the surface is, and the paint that shows over it by [splashLift]. The ink that runs to the navigation
  /// starts out with the same ones.
  static double inkRough(double x) => 1.6 * math.sin(x * 0.052);
  static double splashRough(double x) => 4 * math.sin(x * 0.031 - 6);
  static const splashLift = -6.0;
}

class _Bit {
  _Bit(double x, this.y, this.radius) : place = InkSpring(x, stiffness: 60, damping: 1);
  final InkSpring place;
  final double y;
  final double radius;
  double age = 0;
}

/// A rounded box of ink as two sides, the upper and the lower, each a row of points from its left end to its right end.
/// Every box has the same number of them, closer together where the corners are, so one can turn into another.
abstract final class _Sides {
  static const _count = 96;
  static final List<double> _along = [for (var i = 0; i <= _count; i++) (1 - math.cos(math.pi * i / _count)) / 2];

  /// The points of a box with clean edges: first those of the upper side, then those of the lower one.
  static List<Offset> clean(Rect box, double radius) {
    final r = math.min(radius, box.shortestSide / 2);
    final upper = <Offset>[], lower = <Offset>[];
    for (final u in _along) {
      final x = inkLerp(box.left, box.right, u), end = math.min(x - box.left, box.right - x);
      final round = end >= r ? 0.0 : r - math.sqrt(math.max(0, r * r - (r - end) * (r - end)));
      upper.add(Offset(x, box.top + round));
      lower.add(Offset(x, box.bottom - round));
    }
    return [...upper, ...lower];
  }

  /// How far [outline], the rough edge of the box, is from the clean one at each point.
  static List<Offset> roughness(List<Offset> outline, Rect box, double radius) {
    final (:upper, :lower) = inkSides(outline);
    final along = [for (final u in _along) inkLerp(upper.first.dx, upper.last.dx, u)], n = along.length, even = clean(box, radius);
    return [
      for (final (k, y) in [...inkHeights(upper, along), ...inkHeights(lower, along)].indexed) Offset(along[k % n], y) - even[k],
    ];
  }

  static bool isUpper(int i) => i <= _count;

  /// The closed line round it.
  static List<Offset> outline(List<Offset> sides) => [...sides.take(_count + 1), ...sides.skip(_count + 1).toList().reversed];
}

/// The end of the opening and of signing in: ink that covers the screen, or stands in a pool at its foot, runs together
/// into the navigation's island and from there into the mark of the chosen item. The navigation itself is already
/// there, under it. Where there is no island to run to, the ink drains away down the screen.
///
/// It is one shape all the way. It starts as the pool is, passes exactly over the island and ends exactly on the mark,
/// so nothing jumps where one turns into the next.
class InkLanding implements InkArrival {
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
  /// A whole screen of it comes to rest softly; a pool, which has a short way, swings a little.
  late final InkSpring _together = _whole ? InkSpring(0, stiffness: 118, damping: 1) : InkSpring(0, stiffness: 105, damping: 0.8);
  final InkSpring _home = InkSpring(0, stiffness: 30, damping: 1);

  /// The surface of ink that only drains.
  late final InkSpring _level = InkSpring(_from, stiffness: _whole ? 30 : 60, damping: 0.95);

  final InkDrops _drops = InkDrops(gravity: 1300);
  late final List<InkRunner> _hanging;
  final Set<InkRunner> _fed = {};

  /// Ink left behind on the way to the mark, that runs after it: where along the island, how big, how far down.
  final List<(double, double, double)> _toLeave = [(0.148, 5.2, 18), (0.377, 3.6, 9), (0.612, 4.4, 0)];
  final List<_Bit> _bits = [];

  static const _islandRadius = 30.0;
  static const _blot = Size(72, 54);
  static const _blotRadius = 22.0;

  /// The edges the island, the paint under it and the mark have by themselves.
  late final List<Offset> _islandEdge = _edgeOf(target!.box, 0);
  late final List<Offset> _splashEdge = _edgeOf(target!.box.shift(InkWetIsland.splashOffset), InkWetIsland.splashSeed);
  static List<Offset> _edgeOf(Rect box, double seed) =>
      _Sides.roughness(inkIslandOutline(box, _islandRadius, rough: InkWetIsland.rough, seed: seed), box, _islandRadius);
  static final _blotBox = Rect.fromCenter(center: Offset.zero, width: _blot.width, height: _blot.height);
  static final _blotLine = inkIslandOutline(_blotBox, _blotRadius, seed: 5, step: 9, steps: 4);
  static final _blotEdge = _Sides.roughness(_blotLine, _blotBox, _blotRadius);

  /// A little smaller than the mark, so the two edges do not lie on each other and show as a line.
  static final _blotPath = inkPolygon([for (final p in _blotLine) p * 0.95]);

  bool get _gathers => target?.island ?? false;

  /// The ink reaches the mark last from the far end of the island. Places on the way are worked out as if that were the
  /// left one ([_mark]) and turned round where it is not ([_place]).
  bool get _flipped => _gathers && target!.mark.dx < target!.box.center.dx;
  double _place(double x) => _flipped ? target!.box.left + target!.box.right - x : x;
  double get _mark => _place(target!.mark.dx);

  void _start() {
    _hanging = [
      if (_gathers)
        // The drips of the island: these hang over them, let a drop go, and are the same again.
        for (final d in InkWetIsland.navigationDrips)
          InkRunner(x: target!.box.left + target!.box.width * d.at, length: d.length, width: d.width, reach: 0.9),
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

  /// How far the two ends have come home: the near one runs, the far one follows.
  double get _near => inkEaseOut((_home.x * 2.2).clamp(0.0, 1.0));
  double get _far => inkSmooth(_home.x.clamp(0.0, 1.0));

  @override
  double get turned => _gathers ? inkSmooth(inkSegment(time, 0.1, 0.85)) : 0;

  @override
  bool step(double dt) {
    time += dt;
    _wave.step(dt);
    if (!_gathers) {
      _level.step(dt);
      return _level.x < screen.height + 24 && time < 3;
    }
    final box = target!.box;
    _together.step(dt);
    if (time > 0.56 && (_together.x - 1).abs() < 0.02) _home.to = 1;
    _home.step(dt);
    for (final (i, r) in _hanging.indexed) {
      if (time > 0.04 + i * 0.05 && _fed.add(r)) r.feed(seconds: 0.27);
      r.step(dt, (below, radius) => _drops.add(InkFlight(r.x, box.bottom - InkWetIsland.dripsFrom + below, radius, tail: 1.2)));
    }
    _drops.step(dt);
    final end = inkLerp(box.left, _mark - _blot.width / 2, _far);
    while (_toLeave.isNotEmpty && end + 6 > box.left + box.width * _toLeave.first.$1) {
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

  @override
  void paint(Canvas canvas, {required Color ink, required Color splash}) {
    if (!_gathers) return _drain(canvas, ink, splash);
    // From here on the chosen item shows through the mark: what is under the ink there is the same blot.
    final shown = inkSegment(time, 0.95, 1.2);
    if (shown <= 0) return _run(canvas, ink, splash);
    final spot = Rect.fromCenter(center: target!.mark, width: _blot.width + 4, height: _blot.height + 4);
    canvas
      ..save()
      ..clipRect(spot, clipOp: ClipOp.difference, doAntiAlias: false);
    _run(canvas, ink, splash);
    // Only this small spot needs a layer of its own, for the blot to be taken out of the ink.
    canvas
      ..restore()
      ..save()
      ..clipRect(spot, doAntiAlias: false)
      ..saveLayer(spot, Paint());
    _run(canvas, ink, splash);
    canvas
      ..drawPath(
        _blotPath.shift(target!.mark),
        Paint()
          ..blendMode = BlendMode.dstOut
          ..color = Color.fromRGBO(0, 0, 0, shown),
      )
      ..restore()
      ..restore();
  }

  void _run(Canvas canvas, Color ink, Color splash) {
    // Once the ink draws back, the island's own paint is there, and it is the same.
    if (_home.x <= 0) drawInkShape(canvas, _paintUnder(), splash);
    final fill = Paint()..color = ink, foot = _home.x > 0 ? target!.box.bottom : _box(0).bottom;
    for (final r in _hanging) {
      canvas.drawPath(r.path(foot - InkWetIsland.dripsFrom, root: 3), fill);
    }
    drawInkShape(canvas, _shape(), ink);
    for (final b in _bits) {
      final near = inkSmooth(inkSegment(b.place.x, target!.box.left + target!.box.width * 0.5, _mark));
      canvas.drawPath(
        inkFallingDrop(_place(b.place.x), inkLerp(b.y, target!.mark.dy, near), b.radius * inkEaseOut(inkSegment(b.age, -0.05, 0.12)), 0),
        fill,
      );
    }
    _drops.paint(canvas, ink);
  }

  /// How much of the way to the island is done. A spring's swing past its end would uncover the island's rim, so here
  /// it is a small swing back.
  double get _done => _together.x > 1 ? 1 - (_together.x - 1) * 0.3 : _together.x;

  /// The box the big shape has shrunk to, [lower] pixels further down.
  Rect _box(double lower) {
    final box = target!.box, p = _done;
    final from = _whole
        ? Rect.fromLTRB(-16, -30, screen.width + 16, screen.height + 26)
        : Rect.fromLTRB(-14, _from, screen.width + 14, screen.height + 24);
    return Rect.lerp(from, box, p)!.translate(0, lower);
  }

  double get _corner => math.max(2, _islandRadius * (_done * 1.15).clamp(0.0, 1.0));

  /// What the sloshing surface adds to a point of the upper side of [box]. Over the island it only swells: where it
  /// dipped, white would show.
  double _slosh(Offset p, Rect box) {
    final mid = box.top + math.min(box.height / 2, 60);
    if (p.dy >= mid) return 0;
    var high = _wave.at(p.dx.clamp(0, screen.width)) * inkSmooth(inkSegment(mid - p.dy, 0, 30));
    if (high < 0) high *= 1 - inkSmooth(inkSegment(_done, 0.5, 0.92));
    return high * (1 - inkSegment(_home.x, 0, 0.15));
  }

  /// The paint that shows from under the big shape.
  List<Offset> _paintUnder() {
    final s = inkSmooth((_done * 1.4).clamp(0.0, 1.0));
    final box = _box(inkLerp(InkPool.splashLift, InkWetIsland.splashOffset.dy, s)).translate(InkWetIsland.splashOffset.dx * s, 0);
    return _Sides.outline([
      for (final (i, p) in _Sides.clean(box, _corner).indexed)
        p + _splashEdge[i] * s - Offset(0, _Sides.isUpper(i) ? _slosh(p, box) - InkPool.splashRough(p.dx) * (1 - s) : 0),
    ]);
  }

  /// The ink itself: from the big shape to the island, and from there into the mark, its near end first, its far end
  /// through a thin waist.
  List<Offset> _shape() {
    final home = _home.x.clamp(0.0, 1.0), s = inkSmooth((_done * 1.4).clamp(0.0, 1.0));
    if (home <= 0) {
      final box = _box(0);
      return _Sides.outline([
        for (final (i, p) in _Sides.clean(box, _corner).indexed)
          p + _islandEdge[i] * s - Offset(0, _Sides.isUpper(i) ? _slosh(p, box) - InkPool.inkRough(p.dx) * (1 - s) : 0),
      ]);
    }
    final whole = _box(0), mark = target!.mark, k = inkEaseOut((home * 2).clamp(0.0, 1.0));
    final left = _flipped ? _near : _far, right = _flipped ? _far : _near;
    final box = Rect.fromLTRB(
      inkLerp(whole.left, mark.dx - _blot.width / 2, left),
      inkLerp(whole.top, mark.dy - _blot.height / 2, k),
      inkLerp(whole.right, mark.dx + _blot.width / 2, right),
      inkLerp(whole.bottom, mark.dy + _blot.height / 2, k),
    );
    final gap = math.max(0.0, box.width - _blot.width), pulled = inkSegment(home, 0.02, 0.3) * (gap / 90).clamp(0.0, 1.0), mid = box.center.dy;
    Offset bent(Offset p) {
      if (pulled <= 0) return p;
      final along = inkSmooth(((p.dx - box.left - _blot.width / 2) / math.max(1, gap)).clamp(0.0, 1.0)), u = _flipped ? 1 - along : along;
      final waist = 1 - pulled * (0.46 * math.pow(math.sin(math.pi * u), 1.2) + 0.3 * (1 - u));
      return Offset(p.dx, mid + (p.dy - mid) * waist + 1.6 * pulled * math.sin(u * 13 + time * 9) * (p.dy < mid ? 1 : 0.6));
    }

    return _Sides.outline([
      for (final (i, p) in _Sides.clean(box, inkLerp(_islandRadius, _blotRadius, k)).indexed)
        bent(p + Offset.lerp(_islandEdge[i], _blotEdge[i], k)!) - Offset(0, _Sides.isUpper(i) ? _slosh(p, box) : 0),
    ]);
  }

  void _drain(Canvas canvas, Color ink, Color splash) {
    final calm = ((_level.x / screen.height - 0.83) / 0.14).clamp(0.0, 1.0);
    void sea(Color color, double lift, double amount, double waves, double phase) => drawInkField(
      canvas,
      color,
      left: -2,
      right: screen.width + 2,
      foot: screen.height + 70,
      edge: (x) => _level.x - _wave.at(x) + lift + amount * math.sin(x * waves + phase) + amount * 0.5 * math.sin(x * waves * 2.3 + phase * 2),
    );

    sea(splash, inkLerp(-9, -3.4, calm), inkLerp(6, 1.7, calm), 0.021, 2);
    sea(ink, 0, inkLerp(3, 1.2, calm), 0.033, 0);
  }
}

/// Paints an [InkPool] or, once it is there, the [InkLanding] it turned into.
class InkArrivalPainter extends CustomPainter {
  InkArrivalPainter({required super.repaint, required this.pool, required this.landing, required this.ink, required this.splash});

  final InkPool? pool;
  final ValueGetter<InkArrival?> landing;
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

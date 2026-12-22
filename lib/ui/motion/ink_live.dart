import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'ink_island.dart';
import 'ink_spill.dart';

/// Ink that moves: springs, a surface that sloshes, drips that let real drops go, and a blot that flows from place to
/// place. The shapes are those of ink_spill.dart and ink_island.dart, so ink at rest looks exactly as it does where it
/// never moves.
///
/// Everything here is stepped by an [InkClock], which sleeps while the ink is still: ink at rest costs nothing.

/// Runs [step] every frame while the ink moves, and stops when [step] says it came to rest. Listeners repaint.
class InkClock extends ChangeNotifier {
  InkClock(TickerProvider vsync, this._step) {
    _ticker = vsync.createTicker(_tick);
  }

  /// Moves the ink by a number of seconds; false once nothing moves any more.
  final bool Function(double dt) _step;
  late final Ticker _ticker;
  Duration _last = Duration.zero;

  /// The longest stretch of time one step covers; a slow frame takes several.
  static const _stepSize = 1 / 60;

  /// What a stalled app catches up on at most, so ink never jumps to its end after a pause.
  static const _most = 0.1;

  bool get running => _ticker.isActive;

  void wake() {
    if (_ticker.isActive) return;
    _last = Duration.zero;
    _ticker.start();
  }

  void stop() => _ticker.stop();

  void _tick(Duration now) {
    var left = math.min((now - _last).inMicroseconds / Duration.microsecondsPerSecond, _most);
    _last = now;
    var moving = true;
    while (left > 0 && moving) {
      moving = _step(math.min(left, _stepSize));
      left -= _stepSize;
    }
    notifyListeners();
    if (!moving) _ticker.stop();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}

double inkLerp(double a, double b, double t) => a + (b - a) * t;

/// Where [t] is between [a] and [b], 0 to 1.
double inkSegment(double t, double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);

/// Slow at both ends.
double inkSmooth(double x) => x * x * (3 - 2 * x);

/// Fast at first, then settling.
double inkEaseOut(double x) => 1 - math.pow(1 - x, 4).toDouble();

/// Slow, fast, slow, steeper than [inkSmooth].
double inkEaseInOut(double x) => x < 0.5 ? 16 * math.pow(x, 5).toDouble() : 1 - math.pow(-2 * x + 2, 5) / 2;

/// Where a spring that started at 0 and pulls to 1 is after [t] seconds.
double inkSpringAt(double t, {double stiffness = 420, double damping = 0.8}) {
  if (t <= 0) return 0;
  final w = math.sqrt(stiffness), wd = w * math.sqrt(1 - damping * damping);
  return 1 - math.exp(-damping * w * t) * (math.cos(wd * t) + (damping * w / wd) * math.sin(wd * t));
}

/// A number that springs toward [to].
class InkSpring {
  InkSpring(double at, {this.stiffness = 420, this.damping = 0.8}) : x = at, to = at;

  double x;
  double to;
  double velocity = 0;
  double stiffness;
  double damping;

  void jump(double at) {
    x = to = at;
    velocity = 0;
  }

  void step(double dt) {
    final n = math.max(1, (dt / 0.004).ceil());
    final h = dt / n, c = 2 * damping * math.sqrt(stiffness);
    for (var i = 0; i < n; i++) {
      velocity += (stiffness * (to - x) - c * velocity) * h;
      x += velocity * h;
    }
  }

  bool get still => (to - x).abs() < 0.01 && velocity.abs() < 0.05;
}

/// A line of ink that can be hit and sloshes. It holds what is added to a resting edge at every place along its
/// [width]; more than 0 is outward.
class InkWave {
  InkWave(this.width, {this.points = 40, this.pull = 60, this.spread = 900, this.damping = 3.2, this.pinned = false})
    : height = Float64List(points + 1),
      speed = Float64List(points + 1);

  final double width;
  final int points;

  /// How hard it is drawn back to rest, how fast a wave runs along it, and how fast it dies.
  final double pull;
  final double spread;
  final double damping;

  /// The two ends stay where they are (an edge between two corners).
  final bool pinned;

  final Float64List height;
  final Float64List speed;

  void step(double dt) {
    final n = math.max(1, (dt / 0.006).ceil());
    final h = dt / n;
    for (var i = 0; i < n; i++) {
      for (var j = 0; j <= points; j++) {
        final left = j > 0 ? height[j - 1] : (pinned ? 0.0 : height[0]);
        final right = j < points ? height[j + 1] : (pinned ? 0.0 : height[points]);
        speed[j] += (-pull * height[j] + spread * (left + right - 2 * height[j]) - damping * speed[j]) * h;
      }
      for (var j = 0; j <= points; j++) {
        height[j] += speed[j] * h;
      }
    }
  }

  /// A knock at [x], [reach] wide: [amount] is the speed it gives the ink there.
  void hit(double x, double amount, [double reach = 14]) {
    for (var j = 0; j <= points; j++) {
      final d = (j * width / points - x) / reach;
      speed[j] += amount * math.exp(-d * d);
    }
  }

  /// Holds the ink [amount] out at [x], as a finger resting on it does.
  void hold(double x, double amount, [double reach = 40]) {
    for (var j = 0; j <= points; j++) {
      final d = (j * width / points - x) / reach;
      height[j] = inkLerp(height[j], amount * math.exp(-d * d), 0.35);
      speed[j] *= 0.6;
    }
  }

  double at(double x) {
    final u = (x / width).clamp(0.0, 1.0) * points;
    final j = math.min(points - 1, u.floor());
    return inkLerp(height[j], height[j + 1], inkSmooth(u - j));
  }

  bool get still {
    for (var j = 0; j <= points; j++) {
      if (height[j].abs() >= 0.03 || speed[j].abs() >= 0.3) return false;
    }
    return true;
  }

  void settle() {
    height.fillRange(0, points + 1, 0);
    speed.fillRange(0, points + 1, 0);
  }
}

enum _DripPhase { waiting, growing, letting }

/// A living drip. At rest it is a drip like any other. It takes on ink, hangs by a thread, lets a drop go and springs
/// back. With [every] it does so by itself, that many seconds apart; without, only when told to ([feed]).
class InkRunner {
  InkRunner({
    required this.x,
    required this.length,
    required this.width,
    this.every,
    double wait = 0,
    this.reach = 0.5,
    this.rest = 1,
    int seed = 7,
  }) : _random = math.Random(seed * 97 + x.round()),
       _until = wait,
       _long = InkSpring(rest, stiffness: 150, damping: 0.3);

  /// Where it hangs, how long and how wide it is.
  final double x;
  double length;
  final double width;

  /// Seconds between drops; null for none by itself.
  double? every;

  /// How much longer it gets before it lets go, and how long it is at rest (0: it is not there until it is fed), both
  /// as shares of [length].
  final double reach;
  double rest;

  final math.Random _random;
  final InkSpring _long;
  _DripPhase _phase = _DripPhase.waiting;
  double _time = 0;
  double _until;
  double _from = 1;
  bool _quick = false;

  double _bulb = 1;
  double _pinch = 0;

  /// How long it is now, and the shape of its end (see [InkDripSize]).
  double get current => math.max(0, length * _long.x);
  double get bulb => _bulb;
  double get pinch => _pinch;

  /// Lets it take on ink now and drop it. [seconds] is how long it takes to fill.
  void feed({double seconds = 0.42}) {
    if (_phase == _DripPhase.letting || (_phase == _DripPhase.growing && _quick)) return;
    _phase = _DripPhase.growing;
    _from = _long.x;
    _time = 0;
    _quick = true;
    _until = seconds;
  }

  /// Takes back what it was told to let go, if the drop still hangs.
  void withdraw() {
    if (_phase != _DripPhase.growing) return;
    _phase = _DripPhase.waiting;
    _quick = false;
    _long
      ..to = rest
      ..velocity = 0;
  }

  /// Gives it a small push: it bounces without letting go.
  void nudge(double speed) {
    if (_phase == _DripPhase.waiting) _long.velocity += speed;
  }

  /// [onDrop] gets how far below the drip's start the drop let go, and its radius.
  void step(double dt, [void Function(double below, double radius)? onDrop]) {
    _time += dt;
    switch (_phase) {
      case _DripPhase.waiting:
        _long.step(dt);
        _bulb += (1 - _bulb) * math.min(1, dt * 2.2);
        if (every != null && _time >= _until) {
          _phase = _DripPhase.growing;
          _time = 0;
          _from = _long.x;
          _until = math.max(0.9, every! * 0.45);
        }
      case _DripPhase.growing:
        final u = (_time / _until).clamp(0.0, 1.0), e = inkSmooth(u);
        _long
          ..x = inkLerp(_from, rest + reach, e)
          ..velocity = 0;
        _bulb = inkLerp(_bulb, 1.24, e * 0.2 + 0.02);
        if (u >= 1) {
          _phase = _DripPhase.letting;
          _time = 0;
        }
      case _DripPhase.letting:
        final u = (_time / 0.2).clamp(0.0, 1.0);
        _long.x = rest + reach + reach * 0.42 * u * u;
        _pinch = u * u;
        if (u < 1) return;
        final radius = width / 2 * _bulb, below = current;
        _phase = _DripPhase.waiting;
        _time = 0;
        _until = every == null ? 0 : every! * (0.4 + 0.3 * _random.nextDouble());
        _pinch = 0;
        _quick = false;
        // The drop is gone: what is left is shorter by it, and springs up.
        _long
          ..x = math.max(rest * 0.3, (below - radius * 2.3) / length)
          ..velocity = -5
          ..to = rest;
        _bulb = 0.7;
        onDrop?.call(below - radius, radius);
    }
  }

  /// The drip from [y] down, at [at] (its own [x] when null).
  Path path(double y, {double? at, double slope = 0, double root = 2, double more = 1}) =>
      inkDrip(at ?? x, y, current * more, width, slope: slope, root: root, bulb: _bulb, pinch: _pinch);

  bool get still => every == null && _phase == _DripPhase.waiting && (_long.still || rest == 0 && current < 0.4) && (_bulb - 1).abs() < 0.02;
}

/// A falling drop whose round part has radius [r] and its middle at ([x], [y]). [tail] 1.1 is the pointed drop of
/// [inkDrop], 0 a ball, less than 0 a ball pressed flat.
Path inkFallingDrop(double x, double y, double r, double tail) {
  if (r <= 0) return Path();
  final u = (tail / 1.1).clamp(0.0, 1.0);
  final top = y - r * (1 + tail);
  final across = r * (tail > 0 ? 1 - 0.1 * u : 1 - tail * 0.5);
  final shoulder = inkLerp(y - r * (1 + math.min(0, tail)), y - r * 1.25, u);
  final bend = across * inkLerp(0.55, 0.42, u);
  return Path()
    ..moveTo(x, top)
    ..cubicTo(x + bend, shoulder, x + across, y - r * 0.55, x + across, y)
    ..arcToPoint(Offset(x - across, y), radius: Radius.elliptical(across, r))
    ..cubicTo(x - across, y - r * 0.55, x - bend, shoulder, x, top)
    ..close();
}

/// One drop in the air.
class InkFlight {
  InkFlight(this.x, this.y, this.radius, {this.color, this.vx = 0, this.vy = 60, this.tail = 1.6, this.floor, this.onLand, this.dries, this.tiny = false}) : _from = y;

  double x;
  double y;
  final double radius;
  final Color? color;
  double vx;
  double vy;
  double tail;

  /// The height it lands at, by where it is; null for none, it falls out of sight.
  final double Function(double x)? floor;
  final void Function(InkFlight drop, double floor)? onLand;

  /// It gets smaller as it falls and is gone after this many pixels: ink that drips off a component, with nothing under
  /// it to land on.
  final double? dries;
  final bool tiny;
  final double _from;
  double _age = 0;

  double get _left => dries == null ? 1 : 1 - inkSmooth(((y - _from) / dries!).clamp(0.0, 1.0));

  Path get path => inkFallingDrop(x, y, radius * _left, tail);
}

class _Splat {
  _Splat(this.x, this.y, this.radius, this.color);
  final double x;
  final double y;
  final double radius;
  final Color? color;
  double age = 0;
  static const life = 0.55;
}

/// The drops in the air and the splashes they leave where they land. A drop with no colour of its own takes the
/// painter's.
class InkDrops {
  InkDrops({this.gravity = 1400});

  final double gravity;
  final List<InkFlight> flights = [];
  final List<_Splat> _splats = [];
  final math.Random _random = math.Random(31);

  void add(InkFlight drop) => flights.add(drop);

  /// The low splash of a drop that landed.
  void splat(double x, double y, double radius, {Color? color}) => _splats.add(_Splat(x, y, radius, color));

  /// The crown a drop throws up where it lands: [count] tiny drops to both sides.
  void spray(double x, double y, double radius, int count, {Color? color, double Function(double x)? floor, void Function(InkFlight, double)? onLand}) {
    for (var i = 0; i < count; i++) {
      final side = i.isOdd ? 1 : -1;
      flights.add(
        InkFlight(
          x + side * radius * 0.6,
          y,
          radius * (0.18 + _random.nextDouble() * 0.22),
          color: color,
          vx: side * (30 + _random.nextDouble() * 95),
          vy: -(110 + _random.nextDouble() * 170),
          tail: 0,
          floor: floor ?? (_) => y + 3,
          onLand: onLand,
          tiny: true,
        ),
      );
    }
  }

  void step(double dt) {
    final landed = <InkFlight>[];
    for (final d in List.of(flights)) {
      d
        .._age += dt
        ..vy += gravity * dt
        ..x += d.vx * dt
        ..y += d.vy * dt;
      if (d.tail != 0) {
        // The tail snaps in and the drop trembles, then stretches again with its speed.
        final aim = ((d.vy - 380) / 1400).clamp(0.0, 0.5) + math.exp(-d._age * 9) * 0.22 * math.sin(d._age * 46);
        d.tail += (aim - d.tail) * math.min(1, dt * 16);
      }
      final floor = d.floor?.call(d.x);
      if (floor != null && d.vy > 0 && d.y + d.radius * 0.6 >= floor) {
        landed.add(d);
        d.onLand?.call(d, floor);
      }
    }
    flights.removeWhere((d) => landed.contains(d) || d._age > 2.5 || d._left <= 0.02);
    for (final s in _splats) {
      s.age += dt;
    }
    _splats.removeWhere((s) => s.age >= _Splat.life);
  }

  void paint(Canvas canvas, Color color) {
    final fill = Paint();
    for (final d in flights) {
      canvas.drawPath(d.path, fill..color = d.color ?? color);
    }
    for (final s in _splats) {
      final u = s.age / _Splat.life, out = inkEaseOut((u * 2.4).clamp(0.0, 1.0));
      final w = s.radius * (1 + 2.1 * out) * (1 - 0.55 * inkSmooth(inkSegment(u, 0.45, 1)));
      final h = s.radius * inkLerp(1.1, 0.42, out) * (1 - inkSmooth(inkSegment(u, 0.4, 1)));
      if (h < 0.15) continue;
      final y = s.y + 0.4;
      canvas.drawPath(
        Path()
          ..moveTo(s.x - w, y)
          ..cubicTo(s.x - w * 0.72, y - h * 0.1, s.x - w * 0.6, y - h, s.x, y - h)
          ..cubicTo(s.x + w * 0.6, y - h, s.x + w * 0.72, y - h * 0.1, s.x + w, y)
          ..close(),
        fill..color = s.color ?? color,
      );
    }
  }

  void clear() {
    flights.clear();
    _splats.clear();
  }

  bool get still => flights.isEmpty && _splats.isEmpty;
}

/// The outline of an island as points close enough together to be bent: [inkIslandPath] as a list.
List<Offset> inkIslandOutline(Rect box, double radius, {double rough = 1.2, double seed = 0, double step = 12, int steps = 3}) {
  final edge = inkIslandCorners(box, radius, rough: rough, seed: seed, step: step);
  final n = edge.length;
  final out = <Offset>[];
  for (var i = 0; i < n; i++) {
    final at = edge[i], from = (edge[(i + n - 1) % n] + at) / 2, to = (at + edge[(i + 1) % n]) / 2;
    for (var k = 0; k < steps; k++) {
      final t = k / steps;
      out.add(from * ((1 - t) * (1 - t)) + at * (2 * t * (1 - t)) + to * (t * t));
    }
  }
  return out;
}

/// The outline of a plain rounded box as points, with the way out of the box at each: buttons, sheets, dialogs.
List<(Offset, Offset)> inkBoxOutline(Rect box, double radius, {double step = 4}) {
  final r = math.min(radius, box.shortestSide / 2);
  final out = <(Offset, Offset)>[];
  void line(Offset a, Offset b, Offset way) {
    final n = math.max(1, ((b - a).distance / step).round());
    for (var i = 0; i < n; i++) {
      out.add((Offset.lerp(a, b, i / n)!, way));
    }
  }

  void corner(Offset centre, double from) {
    final n = math.max(6, (r * math.pi / 4).round());
    for (var i = 0; i < n; i++) {
      final a = from + i / n * math.pi / 2;
      final way = Offset(math.cos(a), math.sin(a));
      out.add((centre + way * r, way));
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
  return out;
}

/// A closed line through [points].
Path inkPolygon(Iterable<Offset> points) => Path()..addPolygon(points is List<Offset> ? points : points.toList(), true);

/// The mark of a chosen item that flows to the next one: its head runs ahead, its tail follows through a thin waist,
/// and it wobbles once whole again. At rest it is the blot of [InkBlotPainter].
///
/// Positions are the middle of the blot along its row, in pixels.
class InkFlow {
  InkFlow({required this.size, required double radius, double rough = 1.2, double seed = 5, double at = 0, this.sheds = false})
    : head = at,
      _tail = InkSpring(at, stiffness: 230, damping: 0.82),
      _outline = inkIslandOutline(Rect.fromCenter(center: Offset.zero, width: size.width, height: size.height), radius, rough: rough, seed: seed, step: 9, steps: 4);

  final Size size;

  /// On a long way it leaves a drop behind that runs after it.
  final bool sheds;
  final List<Offset> _outline;

  /// Where the head is; whoever moves the mark sets it (a finger, a spring).
  double head;
  final InkSpring _tail;
  final InkSpring _flat = InkSpring(0, stiffness: 260, damping: 0.42);
  InkSpring? _left;
  double _leftFor = 0;

  void jump(double x) {
    head = x;
    _tail.jump(x);
    _flat.jump(0);
    _left = null;
  }

  /// Tells it that it is about to go to [x].
  void sendOff(double x) {
    if (sheds && (x - head).abs() > size.width * 0.5) {
      _left = InkSpring(_tail.x, stiffness: 130, damping: 0.95);
      _leftFor = 0;
    }
  }

  /// A knock that makes it wobble in its place.
  void wobble([double speed = 5]) => _flat.velocity += speed;

  void step(double dt) {
    final was = (head - _tail.x).abs();
    _tail
      ..to = head
      ..step(dt);
    if (was > 6 && (head - _tail.x).abs() <= 6) _flat.velocity = 5;
    _flat.step(dt);
    final left = _left;
    if (left != null) {
      _leftFor += dt;
      if (_leftFor > 0.1) {
        left
          ..to = _tail.x
          ..step(dt);
      }
      if (_leftFor > 0.12 && (left.x - _tail.x).abs() < size.width * 0.42) {
        _left = null;
        _flat.velocity += 3;
      }
    }
  }

  /// The blot with its row's middle at [y].
  Path path(double y) {
    final gap = (head - _tail.x).abs();
    final k = (gap / size.width).clamp(0.0, 1.0), forward = head >= _tail.x, flat = _flat.x * 0.06;
    final low = math.min(head, _tail.x), high = math.max(head, _tail.x);
    final body = inkPolygon([
      for (final p in _outline)
        () {
          final u = inkSmooth((p.dx / size.width + 0.5).clamp(0.0, 1.0));
          final toHead = forward ? u : 1 - u;
          final waist = 1 - 0.52 * k * math.pow(math.sin(math.pi * (toHead * 1.06).clamp(0.0, 1.0)), 1.2) - 0.34 * k * (1 - toHead);
          return Offset(inkLerp(low, high, u) + p.dx * (1 + flat), y + p.dy * waist * (1 - flat));
        }(),
    ]);
    final left = _left;
    return left == null ? body : (body..addPath(inkFallingDrop(left.x, y + size.height * 0.2, size.height * 0.11, 0), Offset.zero));
  }

  bool get still => _tail.still && _flat.still && _left == null && (head - _tail.x).abs() < 0.05;
}

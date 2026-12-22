import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../motion/ink_live.dart';
import '../motion/ink_spill.dart';
import 'ink_curtain.dart';
import 'logo_mark.dart';

/// The colours a [LivingCurtain] is painted in.
typedef InkCurtainColors = ({Color ink, Color splash, Color logo, Color logoSplash});

/// The ink that hangs over a sign-in page when it lives: its edge breathes, the drips let drops go, drops fall out of
/// the logo into the ink, and a finger can pull it. In the lively look everything happens more often and splashes, and
/// after signing in the ink pours over the screen ([paint]'s `pour`).
///
/// The page steps it, tells it where things are ([place]) and paints it under its words. It comes to rest by itself
/// when nobody touched it for a while, so a page left open does not keep the device awake.
class LivingCurtain {
  /// [arrived]: the drips have already run down when it is first seen.
  LivingCurtain({required this.lively, bool arrived = false}) : _logo = InkLogoDrips(lively: lively), _time = arrived ? _run : 0;

  final bool lively;

  /// How long the ink is alive after the last touch.
  static const _alive = 26.0;

  /// When the drips have run down on opening, and start to live.
  static const _run = 1.4;

  double _time;
  double _until = _alive;
  double _width = 0;
  double _edge = 0;
  Rect? _logoBox;
  Rect? _button;

  late InkWave _front;
  late InkWave _back;
  List<InkCurtainDrip> _drips = const [];
  List<InkRunner> _runners = const [];
  List<({double x, double below, double radius})> _fallen = const [];
  final InkLogoDrips _logo;
  final InkDrops _drops = InkDrops(gravity: 1350);
  final InkDrops _white = InkDrops(gravity: 900);
  final List<({double x, double y, double at})> _rings = [];
  final List<(double, void Function())> _later = [];
  double _nextKnock = 2;
  ({double x, double amount, double left})? _finger;

  /// Where the ink ends, the logo's box and the top button's, all in the page's coordinates and [width] wide.
  void place({required double width, required double edge, required Rect logo, Rect? button}) {
    _edge = edge;
    _logoBox = logo;
    _button = button;
    if (width == _width) return;
    _width = width;
    final points = (width / 7.5).round().clamp(24, 220);
    _front = InkWave(width, points: points, pull: 26, spread: 620, damping: lively ? 1.25 : 1.6);
    _back = InkWave(width, points: (points * 0.77).round(), pull: 14, spread: 380, damping: 1.1);
    _drips = InkCurtainShape.drips(width);
    _fallen = InkCurtainShape.fallen(width);
    final every = lively ? const [3.4, 4.6, 5.2, 3.9] : const [7.4, 9.5, 11.0, 8.6];
    final wait = lively ? const [1.5, 2.6, 3.4, 2.1] : const [2.6, 5.4, 7.4, 4.2];
    const reach = [0.42, 0.6, 0.7, 0.5];
    _runners = [
      for (final (i, d) in _drips.indexed)
        InkRunner(
          x: d.x,
          length: d.length,
          width: d.width,
          every: every[i % 4] + i ~/ 4 * 0.7,
          wait: wait[i % 4] + i ~/ 4 * 0.9,
          reach: reach[i % 4],
          seed: 3 + i,
        ),
    ];
  }

  double _inkAt(double x) => _edge + InkCurtainShape.inkAt(x) + _front.at(x);

  void _wake() {
    if (_time > _until) {
      for (final (i, r) in _runners.indexed) {
        r.every = (lively ? 3.6 : 8.0) + i % 4;
      }
    }
    _until = _time + _alive;
  }

  void touch(Offset at) {
    if (_width == 0) return;
    _wake();
    if (at.dy > _edge + 60) return;
    _front.hit(at.dx, lively ? 170 : 80, 26);
    _ring(at.dx, math.min(at.dy, _inkAt(at.dx) - 14));
    if (lively) _nearest(at.dx).feed();
  }

  void drag(Offset at) {
    if (_width == 0) return;
    final from = _edge + InkCurtainShape.rest;
    if ((at.dy - from).abs() > 90) return;
    _wake();
    _finger = (x: at.dx, amount: ((at.dy - from) * 0.45).clamp(-16.0, 30.0) * (lively ? 1 : 0.5), left: 0.12);
  }

  InkRunner _nearest(double x) => _runners.reduce((a, b) => (b.x - x).abs() < (a.x - x).abs() ? b : a);

  void _ring(double x, double y) => _rings.add((x: x, y: y, at: _time));

  /// Everything shakes at once: the ink is about to pour.
  void gather() {
    if (_width == 0) return;
    _front.hit(_width / 2, 260, 90);
    _drops.clear();
    _fallen = const [];
    for (final r in _runners) {
      r.feed();
    }
  }

  /// False once it has come to rest.
  bool step(double dt) {
    if (_width == 0) return true;
    final was = _time;
    _time += dt;
    final awake = _time < _until;
    if (!awake && was < _until) {
      for (final r in _runners) {
        r.every = null;
      }
      _logo.rest();
    }
    _front.step(dt);
    _back.step(dt);
    final finger = _finger;
    if (finger != null) {
      _front.hold(finger.x, finger.amount, lively ? 40 : 55);
      _back.hold(finger.x, finger.amount * 0.4, 60);
      _finger = finger.left > dt ? (x: finger.x, amount: finger.amount, left: finger.left - dt) : null;
    }
    if (awake && (_nextKnock -= dt) < 0) {
      _nextKnock = lively ? 1.7 : 2.3;
      final x = _width * 0.1 + (_time * 137) % (_width * 0.8);
      _front.hit(x, lively ? 34 : 22, 60);
      _back.hit(_width - x, lively ? 30 : 22, 70);
    }
    if (_time > _run + 0.05) {
      for (final r in _runners) {
        r.step(dt, (below, radius) {
          final y = _inkAt(r.x) + below;
          _front.hit(r.x, -46, 20);
          _drops.add(InkFlight(r.x, y, radius, tail: 1.5, floor: _floorUnder(r.x), onLand: _onButton));
        });
      }
    }
    if (was <= 1.9 && _time > 1.9) {
      // The two drops that hung in the air fall on.
      for (final d in _fallen) {
        _drops.add(InkFlight(d.x, _edge + InkCurtainShape.inkAt(d.x) + d.below, d.radius, tail: 0, vy: 0, floor: _floorUnder(d.x), onLand: _onButton));
      }
      _fallen = const [];
    }
    _logo.life = awake ? inkSegment(_time, 0.8, 2.4) : math.max(0, _logo.life - dt * 0.6);
    final logo = _logoBox;
    if (logo != null && _time > 0.8) _logo.step(dt, logo, _fromLogo);
    _drops.step(dt);
    _white.step(dt);
    _rings.removeWhere((r) => _time - r.at > _ringLife);
    for (final (at, run) in List.of(_later)) {
      if (_time >= at) run();
    }
    _later.removeWhere((l) => _time >= l.$1);
    return awake ||
        !(_front.still && _back.still && _drops.still && _white.still && _rings.isEmpty && _logo.still && _logo.life == 0 && _runners.every((r) => r.still));
  }

  static const _ringLife = 0.8;

  /// Drops fall on the top button when it is under them, and out of sight where it is not.
  double Function(double)? _floorUnder(double x) {
    final button = _button;
    if (button == null || x < button.left - 4 || x > button.right + 4) return null;
    return (_) => _button?.top ?? button.top;
  }

  void _onButton(InkFlight drop, double floor) {
    final button = _button;
    if (button == null) return;
    final x = drop.x.clamp(button.left + 24, math.max(button.left + 24, button.right - 24)).toDouble();
    _drops.splat(x, floor + 0.5, drop.radius * 0.8);
    if (lively) _drops.spray(x, floor - 1, drop.radius, 3);
  }

  /// A drop from the logo falls into the ink.
  void _fromLogo(Offset at, double radius) {
    _white.add(
      InkFlight(
        at.dx,
        at.dy,
        radius,
        tail: 1.4,
        floor: (x) => _inkAt(x) - 16,
        onLand: (drop, y) {
          _ring(drop.x, y);
          _front.hit(drop.x, lively ? 165 : 70, lively ? 20 : 24);
          if (!lively) return;
          _white.spray(drop.x, y, drop.radius, 3);
          final long = drop.x < _width / 2 ? 0 : 3, short = drop.x < _width / 2 ? 1 : 2;
          _later
            ..add((_time + 0.55, _runners[long].feed))
            ..add((_time + 0.4, _runners[short].feed));
        },
      ),
    );
  }

  /// Paints the ink on a page [size] big. [pour] 0 to 1: it runs down over everything.
  void paint(Canvas canvas, Size size, InkCurtainColors colors, {double pour = 0}) {
    if (_width == 0) return;
    final run = _time >= _run ? 1.0 : Curves.easeOutExpo.transform(_time / _run);
    final grown = 0.25 + 0.75 * run, drop = pour * (size.height - _edge + 103);
    final ink = Paint()..color = colors.ink, paint = Paint()..color = colors.splash;
    double inkAt(double x) => _inkAt(x) + drop * (1 + 0.1 * math.sin(x * 0.035 + 1));
    double splashAt(double x) =>
        _edge + InkCurtainShape.splashAt(x) + _back.at(x) + _front.at(x) * 0.35 + math.min(1, pour * 1.25) * (size.height - _edge + 113);

    InkCurtainShape.paintField(canvas, _width, splashAt, colors.splash);
    for (final (x, length) in InkCurtainShape.splashDrips(_width)) {
      canvas.drawPath(inkDrip(x, splashAt(x), length * grown * (1 + pour), 10, root: 16), paint);
    }
    InkCurtainShape.paintField(canvas, _width, inkAt, colors.ink);
    for (final (i, d) in _drips.indexed) {
      final r = _runners[i], long = (_time > _run + 0.05 ? r.current : d.length * grown) * (1 + pour * 1.1);
      final slope = (inkAt(d.x + 1) - inkAt(d.x - 1)) / 2;
      canvas.drawPath(inkDrip(d.x, inkAt(d.x), long, d.width, slope: slope, root: 16, bulb: r.bulb, pinch: r.pinch), ink);
    }
    final landed = ((run - 0.6) / 0.4).clamp(0.0, 1.0);
    if (landed > 0 && pour == 0) {
      final fallen = Paint()..color = colors.ink.withValues(alpha: colors.ink.a * landed);
      for (final d in _fallen) {
        canvas.drawCircle(Offset(d.x, _edge + InkCurtainShape.inkAt(d.x) + d.below), d.radius, fallen);
      }
    }
    _drops.paint(canvas, colors.ink);
    for (final r in _rings) {
      final k = ((_time - r.at) / _ringLife).clamp(0.0, 1.0), wide = 8 + 44 * inkEaseOut(k);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(r.x, r.y), width: wide * 2, height: wide * 0.52),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = colors.logoSplash.withValues(alpha: 0.55 * (1 - k)),
      );
    }
    final logo = _logoBox;
    if (logo != null) paintLogoMark(canvas, logo, color: colors.logo, splash: colors.logoSplash, ground: colors.ink, drips: _logo);
    _white.paint(canvas, colors.logo);
  }
}

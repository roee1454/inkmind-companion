import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'ink_live.dart';

/// Ink on its way out of an island that stands on end, the computer's side navigation: the last part of the opening and
/// of signing in. What it leaves behind is the white island, wet along its lower edge.
///
/// Heights are measured from the island's upper edge.
class InkColumn {
  /// The island stands full of ink, and the ink sinks in it. [speed] is how fast it came in, so its surface swings.
  InkColumn.sinking(this.size, {double speed = 0}) : _runs = false, _from = Offset.zero, _level = InkSpring(-14, stiffness: 46, damping: 1) {
    _wave
      ..hit(size.width * 0.3, 60 + speed, 40)
      ..hit(size.width * 0.8, -40 - speed * 0.6, 36);
  }

  /// There is no island yet but where the logo landed: it opens out to the sides from [from], the logo's lower edge, and
  /// the ink runs down from there, building the rest on the way.
  InkColumn.running(this.size, {required Offset from}) : _runs = true, _from = from, _level = InkSpring(from.dy, stiffness: 30, damping: 1) {
    _level
      ..to = size.height + 150
      ..velocity = 420;
  }

  final Size size;
  final bool _runs;
  final Offset _from;
  final InkSpring _level;
  late final InkWave _wave = InkWave(size.width, points: 30, pull: 90, spread: 500, damping: 3);
  double _time = 0;
  bool _landed = false;

  /// The surface comes to rest inside the wet edge of the island.
  double get _foot => size.height - 5;

  /// Sinking ink waits this long, so the island is seen full.
  static const _wait = 0.14;

  /// False once there is only the island left. [onFoot] is called when the ink reaches its lower edge.
  bool step(double dt, {VoidCallback? onFoot}) {
    _time += dt;
    _wave.step(dt);
    if (_runs) {
      _level.step(dt);
    } else if (_time > _wait) {
      _level
        ..to = _foot
        ..step(dt);
    }
    if (!_landed && _level.x > (_runs ? size.height + 2 : _foot - 46)) {
      _landed = true;
      onFoot?.call();
    }
    return _runs ? _level.x < size.height + 16 : _level.x < _foot - 0.6 || !_wave.still;
  }

  /// How much of what is written on the ink can be read.
  double get written => _runs ? 1 : inkSmooth(inkSegment(_time, 0.02, 0.24));

  /// The ink's surface at [x]: over it the island is dry.
  double top(double x) {
    if (!_runs) return _level.x - _wave.at(x.clamp(0, size.width)) + 2.2 * math.sin(x * 0.05 + _time * 5) * inkSegment(size.height - _level.x, 0, 80);
    // The ink runs thin on the way down, and never over the logo it came from.
    return math.max(_from.dy + 3 * math.sin(x * 0.09), front(x) - inkLerp(150, 9, inkSmooth(inkSegment(_level.x, 184, size.height))));
  }

  /// How far down there is an island at [x]; all of it when the ink only sinks.
  double front(double x) {
    if (!_runs) return double.infinity;
    // Furthest under the logo, and less and less far behind at the sides.
    final aside = (x - _from.dx) / (44 + 1500 * math.pow(_time, 1.5));
    return _level.x - 110 * aside * aside + 3 * math.sin(x * 0.07 + _time * 7) + 2 * math.sin(x * 0.19 + 1);
  }

  /// Whether the ink has run past [y] all the way across.
  bool past(double y) => !_runs || math.min(front(0), front(size.width)) > y;

  /// Whether the island is still being built.
  bool get builds => _runs;

  /// The part of the island that is there, as a shape.
  Path get built => inkPolygon([
    const Offset(-60, -60),
    Offset(size.width + 60, -60),
    for (var x = size.width + 60; x >= -60; x -= 4) Offset(x, math.min(front(x), size.height + 60)),
  ]);

  /// The ink as a shape, to cut what is written on it to. Its sides are outside the island.
  Path get path {
    final along = [for (var x = -12.0; x <= size.width + 12; x += 4) x];
    return inkPolygon([
      for (final x in along) Offset(x, top(x)),
      for (final x in along.reversed) Offset(x, math.max(top(x), math.min(front(x), size.height + 40))),
    ]);
  }
}

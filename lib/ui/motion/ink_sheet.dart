import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../brand/ink_curtain.dart';
import 'ink_live.dart';
import 'ink_mesh.dart';

/// The surface of a bottom sheet in the looks that flow: its top edge is a surface of ink that bulges with the speed of
/// the sheet and sloshes when it stops. Ink shows behind the edge while it moves; in the lively look the ink comes up
/// first and the sheet rises out of it. At rest it is the plain sheet.
///
/// [controller] is the sheet's openness (0 closed, 1 open), as in `ElasticSheetWrapper`, which moves this widget.
class InkSheetSurface extends StatefulWidget {
  const InkSheetSurface({super.key, required this.controller, required this.color, required this.radius, required this.child});

  final AnimationController controller;
  final Color color;
  final double radius;
  final Widget child;

  @override
  State<InkSheetSurface> createState() => _InkSheetSurfaceState();
}

class _InkSheetSurfaceState extends State<InkSheetSurface> with SingleTickerProviderStateMixin {
  late final _clock = InkClock(this, _step);
  _SheetInk? _ink;
  bool _lively = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_moved);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _lively = DisplayScope.of(context).components == InkLook.lively;
  }

  @override
  void didUpdateWidget(InkSheetSurface old) {
    super.didUpdateWidget(old);
    if (old.controller == widget.controller) return;
    old.controller.removeListener(_moved);
    widget.controller.addListener(_moved);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_moved);
    _clock.dispose();
    super.dispose();
  }

  void _moved() => _clock.wake();

  bool _step(double dt) {
    final size = context.size;
    if (size == null) return false;
    final ink = _ink ??= _SheetInk(size.width);
    return ink.step(dt, y: (1 - widget.controller.value) * size.height, height: size.height, lively: _lively) || widget.controller.isAnimating;
  }

  @override
  Widget build(BuildContext context) {
    final curtain = inkCurtainColors(context);
    return CustomPaint(
      painter: _SheetPainter(this, color: widget.color, ink: curtain.ink, splash: curtain.splash, radius: widget.radius),
      child: Material(type: MaterialType.transparency, child: widget.child),
    );
  }
}

class _SheetInk {
  _SheetInk(this.width) : top = InkWave(width, points: 44, pull: 90, spread: 1000, damping: 3.4);

  final double width;
  final InkWave top;

  /// The bulge of the edge from the sheet's speed.
  final dome = InkSpring(0, stiffness: 260, damping: 0.5);

  /// Where the two layers of ink are, in pixels below the open sheet's edge.
  InkSpring? navy;
  InkSpring? azure;
  final drops = InkDrops(gravity: 1500);

  double y = 0;
  double speed = 0;
  double _since = 0;
  double? _was;
  bool _opening = false;
  bool _sprayed = false;

  bool step(double dt, {required double y, required double height, required bool lively}) {
    final was = _was;
    if (was == null || (was >= height - 1 && y < was)) {
      // It starts to rise.
      _opening = true;
      _sprayed = false;
      _since = 0;
      navy = InkSpring(height + 40, damping: 0.7);
      azure = InkSpring(height + 40, damping: 0.64);
      top
        ..hit(width * 0.18, 240, 44)
        ..hit(width * 0.77, 190, 50)
        ..hit(width * 0.49, -200, 60);
    }
    this.y = y;
    speed = was == null || dt <= 0 ? 0 : (y - was) / dt;
    _was = y;
    _since += dt;
    dome
      ..to = (-speed * 0.016).clamp(-14.0, 26.0)
      ..step(dt);
    top.step(dt);
    final n = navy, z = azure;
    if (lively && n != null && z != null) {
      // First the ink rises, a little higher than the sheet will stand; then it stays behind the sheet's edge.
      final leads = _opening && _since < 0.2;
      n
        ..stiffness = leads ? 320 : 1300
        ..damping = leads ? 0.7 : 0.8
        ..to = leads ? -16 : y + 34
        ..step(dt);
      z
        ..stiffness = leads ? 360 : 950
        ..damping = leads ? 0.64 : 0.76
        ..to = leads ? -30 : y + 34
        ..step(dt);
      if (_opening && !_sprayed && _since > 0.2) {
        _sprayed = true;
        for (final at in const [0.17, 0.43, 0.8]) {
          drops.spray(width * at, n.x - y - 6, 8, 3, floor: (x) => -lift(x) + 4);
        }
      }
    }
    if (speed.abs() < 2 && _since > 0.3) _opening = false;
    drops.step(dt);
    return !still;
  }

  double lift(double x) {
    final u = x / width * 2 - 1;
    return dome.x * (1 - u * u) + top.at(x) * 0.9;
  }

  bool get still => top.still && dome.x.abs() < 0.05 && dome.velocity.abs() < 0.5 && drops.still && speed.abs() < 1;
}

class _SheetPainter extends CustomPainter {
  _SheetPainter(this.state, {required this.color, required this.ink, required this.splash, required this.radius}) : super(repaint: state._clock);

  final _InkSheetSurfaceState state;
  final Color color;
  final Color ink;
  final Color splash;
  final double radius;

  // How far the surface goes on below the sheet, for a pull past fully open.
  static const _below = 240.0;

  @override
  void paint(Canvas canvas, Size size) {
    final i = state._ink;
    if (i == null || i.still || i.width != size.width) {
      canvas.drawRRect(
        RRect.fromLTRBAndCorners(0, 0, size.width, size.height + _below, topLeft: Radius.circular(radius), topRight: Radius.circular(radius)),
        Paint()..color = color,
      );
      return;
    }
    void body(Color color, double y, double k) {
      double edge(double x) => y - i.lift(x) * k;
      final w = size.width, r = radius, foot = size.height + _below;
      // From the side of the sheet up to its edge, bent towards its corner.
      List<Offset> corner(double side, double inner, double bend) => [
        for (var n = 0; n <= 10; n++)
          () {
            final t = n / 10;
            return Offset(side, y + r) * ((1 - t) * (1 - t)) + Offset(side, edge(bend) + 2) * (2 * t * (1 - t)) + Offset(inner, edge(inner)) * (t * t);
          }(),
      ];
      drawInkShape(canvas, [
        Offset(0, foot),
        ...corner(0, r, r * 0.42),
        for (var x = r + 6; x < w - r; x += 6) Offset(x, edge(x)),
        ...corner(w, w - r, w - r * 0.42).reversed,
        Offset(w, foot),
      ], color);
    }

    if (state._lively) {
      final n = i.navy, z = i.azure;
      if (n != null && z != null) {
        body(splash, z.x - i.y, 1.35);
        body(ink, n.x - i.y, 1.15);
      }
    } else {
      final k = math.min(1.0, i.speed.abs() / 900);
      if (k > 0.02) {
        body(splash, -12 * k, 1.2);
        body(ink, -7 * k, 1.1);
      }
    }
    body(color, 0, 1);
    i.drops.paint(canvas, ink);
  }

  @override
  bool shouldRepaint(_SheetPainter old) => old.color != color || old.ink != ink || old.splash != splash || old.radius != radius;
}

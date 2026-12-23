import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../app_glyph.dart';
import 'ink_live.dart';
import 'ink_mesh.dart';
import 'ink_soft.dart';

/// A box on the app's surface that swells out of the button that opened it, with a rim of ink around it and paint from
/// under it, both gone once it has its size. In the looks that hold still, and with less motion, it is only the box: the
/// route it is on brings it in.
class InkSwell extends StatefulWidget {
  const InkSwell({super.key, required this.color, required this.radius, required this.child, this.from});

  final Color color;
  final double radius;

  /// Where on the screen it was asked for; the middle of the box when null.
  final Offset? from;
  final Widget child;

  /// How a route that shows one comes in: the box does that itself, so the route is there at once. It still fades out.
  static AnimationStyle? routeStyle(BuildContext context) => inkFlows(context)
      ? const AnimationStyle(duration: Duration(milliseconds: 160), curve: Threshold(0), reverseCurve: Curves.easeIn)
      : null;

  @override
  State<InkSwell> createState() => _InkSwellState();
}

class _InkSwellState extends State<InkSwell> with SingleTickerProviderStateMixin {
  late final _clock = InkClock(this, _step);
  InkSpring? _grown;
  bool _done = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_grown != null || _done) return;
    if (!inkFlows(context)) {
      _done = true;
      return;
    }
    final lively = DisplayScope.of(context).components == InkLook.lively;
    _grown = InkSpring(0, stiffness: lively ? 210 : 230, damping: lively ? 0.78 : 1)..to = 1;
    _clock.wake();
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  bool _step(double dt) {
    final grown = _grown!..step(dt);
    if ((grown.x - 1).abs() > 0.002 || grown.velocity.abs() > 0.05) return true;
    _done = true;
    return false;
  }

  /// How much of what is in the box can be read, and how far its shadow is there.
  double get _written => _done ? 1 : inkSegment(_grown!.x, 0.3, 0.8);
  double get _stands => _done ? 1 : inkSegment(_grown!.x, 0.6, 1);

  /// The box as far as it has grown: a round drop at first, then rounder than the box, [wider] on every side.
  List<Offset> _outline(Size size, {double wider = 0, Offset off = Offset.zero}) {
    final now = _now(size, wider);
    return [for (final (p, _) in inkBoxOutline(now.outerRect.shift(off), now.tlRadiusX)) p];
  }

  RRect _now(Size size, [double wider = 0]) {
    if (_done) return RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(widget.radius));
    final box = context.findRenderObject()! as RenderBox, part = _grown!.x;
    final from = widget.from == null ? size.center(Offset.zero) : box.globalToLocal(widget.from!);
    final now = Rect.lerp(Rect.fromCircle(center: from, radius: 14), Offset.zero & size, part)!.inflate(wider), half = now.shortestSide / 2;
    final round = half * (1 - inkSmooth(inkSegment(part, 0, 0.9)));
    return RRect.fromRectAndRadius(now, Radius.circular(math.max(round, math.min(widget.radius + wider, half))));
  }

  @override
  Widget build(BuildContext context) {
    final ink = context.colors.textBrand;
    return CustomPaint(
      painter: _SwellPainter(this, ink: ink, splash: AppGlyphIcon.splashFor(ink)),
      child: ClipPath(
        clipper: _SwellClipper(this),
        child: AnimatedBuilder(
          animation: _clock,
          builder: (_, child) => Opacity(opacity: _written, alwaysIncludeSemantics: true, child: child),
          child: Material(
            color: widget.color,
            borderRadius: Radii.circular(widget.radius),
            clipBehavior: Clip.antiAlias,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class _SwellClipper extends CustomClipper<Path> {
  _SwellClipper(this.state) : super(reclip: state._clock);

  final _InkSwellState state;

  @override
  Path getClip(Size size) => state._done
      ? (Path()..addRRect(state._now(size)))
      : inkPolygon(state._outline(size));

  @override
  bool shouldReclip(_SwellClipper old) => false;
}

class _SwellPainter extends CustomPainter {
  _SwellPainter(this.state, {required this.ink, required this.splash}) : super(repaint: state._clock);

  final _InkSwellState state;
  final Color ink;
  final Color splash;

  @override
  void paint(Canvas canvas, Size size) {
    final box = state._now(size), stands = state._stands;
    for (final shadow in kElevationToShadow[12]!) {
      canvas.drawRRect(
        box.inflate(shadow.spreadRadius).shift(shadow.offset),
        shadow.toPaint()..color = shadow.color.withValues(alpha: shadow.color.a * stands),
      );
    }
    if (state._done) return;
    // The ink draws back under the box as it comes to rest.
    final left = 1 - inkSmooth(inkSegment(state._grown!.x, 0.55, 1));
    drawInkShape(canvas, state._outline(size, wider: 5 * left - 1, off: const Offset(4, 7) * left), splash);
    drawInkShape(canvas, state._outline(size, wider: 5 * left - 1), ink);
    drawInkShape(canvas, state._outline(size), state.widget.color);
  }

  @override
  bool shouldRepaint(_SwellPainter old) => old.ink != ink || old.splash != splash;
}

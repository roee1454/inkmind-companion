import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import 'ink_live.dart';
import 'ink_mesh.dart';

/// Lets an [InkToastCard] be told to leave.
class InkToastController {
  bool Function()? _leave;

  /// Sends it off as a drop, in the lively look; false when it has no way out of its own.
  bool leave() => _leave?.call() ?? false;
}

/// A toast in the looks that flow: a drop swells down from the top edge of the screen and spreads into the message. In
/// the lively look it drips once, and leaves the way it came, gathered into a drop. At rest it is the plain toast.
class InkToastCard extends StatefulWidget {
  const InkToastCard({super.key, required this.color, required this.radius, required this.shadow, required this.child, this.controller, this.onGone, this.above, this.fromBelow = false});

  final Color color;
  final double radius;
  final BoxShadow shadow;
  final Widget child;
  final InkToastController? controller;
  final VoidCallback? onGone;

  /// How far above the card the edge is that the ink comes from; by default the top of the screen.
  final double? above;

  /// The edge is the bottom of the screen, and the ink comes up from it. Nothing hangs then, so nothing drips.
  final bool fromBelow;

  @override
  State<InkToastCard> createState() => _InkToastCardState();
}

class _InkToastCardState extends State<InkToastCard> with SingleTickerProviderStateMixin {
  late final _clock = InkClock(this, _step);
  double _since = 0;
  double? _left;
  bool _lively = false;
  double _above = 60;
  InkWave? _low;
  InkRunner? _drip;
  final _drops = InkDrops(gravity: 1500);
  bool _knocked = false;
  bool _fell = false;

  static const _come = 0.95;

  @override
  void initState() {
    super.initState();
    widget.controller?._leave = _leave;
    _clock.wake();
  }

  @override
  void didUpdateWidget(InkToastCard old) {
    super.didUpdateWidget(old);
    widget.controller?._leave = _leave;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _lively = DisplayScope.of(context).components == InkLook.lively;
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  bool _leave() {
    if (!_lively || !mounted) return false;
    _left ??= 0;
    _clock.wake();
    return true;
  }

  bool _step(double dt) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return true;
    final size = box.size;
    if (_low == null) {
      _low = InkWave(size.width, points: 36, pull: 120, damping: 4, pinned: true);
      final top = box.localToGlobal(Offset.zero).dy;
      _above = widget.above ?? (widget.fromBelow ? MediaQuery.sizeOf(context).height - top - size.height : top);
    }
    final low = _low!, was = _since;
    _since += dt;
    if (!_knocked && _since > 0.22) {
      _knocked = true;
      low.hit(size.width / 2, _lively ? 200 : 110, 40);
    }
    if (_lively && !widget.fromBelow && was <= 0.5 && _since > 0.5) {
      _drip = InkRunner(x: size.width * 0.29, length: 15, width: 9, reach: 1, rest: 0)..feed();
    }
    final drip = _drip;
    drip?.step(dt, (below, radius) {
      _drops.add(InkFlight(drip.x, size.height + below, radius, dries: 130));
      low.hit(drip.x, -50);
    });
    low.step(dt);
    _drops.step(dt);
    if (_left != null) {
      final gone = _left = _left! + dt;
      if (gone > 0.24 && !_fell) {
        _fell = true;
        _drops.add(InkFlight(size.width / 2, size.height / 2, 13, tail: 0.3, vy: 40, dries: 240));
      }
      if (_fell && _drops.still) {
        widget.onGone?.call();
        return false;
      }
      return true;
    }
    return _since < _come || !low.still || !_drops.still || !(drip?.still ?? true);
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _ToastPainter(this, color: widget.color, radius: widget.radius, shadow: widget.shadow),
    child: AnimatedBuilder(
      animation: _clock,
      child: widget.child,
      builder: (_, child) => Opacity(
        opacity: inkSegment(_since, 0.32, 0.46) * (_left == null ? 1 : 1 - inkSegment(_left!, 0, 0.1)),
        child: IgnorePointer(ignoring: _left != null, child: child),
      ),
    ),
  );
}

class _ToastPainter extends CustomPainter {
  _ToastPainter(this.state, {required this.color, required this.radius, required this.shadow}) : super(repaint: state._clock);

  final _InkToastCardState state;
  final Color color;
  final double radius;
  final BoxShadow shadow;

  @override
  void paint(Canvas canvas, Size size) {
    final s = state._since, left = state._left, low = state._low;
    final fill = Paint()..color = color;
    final card = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius));

    if (low == null) return;
    final up = state.widget.fromBelow;
    canvas.save();
    if (up) {
      canvas
        ..translate(0, size.height)
        ..scale(1, -1);
    }
    final c = size.center(Offset.zero);
    final offset = Offset(shadow.offset.dx, up ? -shadow.offset.dy : shadow.offset.dy);
    if (left == null && s < 0.9) {
      // The drop that comes down from the edge, lets go and springs back.
      final fall = inkSegment(s, 0, 0.2), back = inkEaseOut(inkSegment(s, 0.2, 0.5)), after = inkSegment(s, 0.28, 0.9);
      final long = (state._above + c.dy - 6) * fall * fall * (1 - back) + (back > 0 ? 6 * math.sin(after * 14) * (1 - after) : 0);
      if (long > 0.5) canvas.drawPath(_neck(c.dx, -state._above, long, 30 - 10 * back, inkSegment(s, 0.14, 0.24) * (1 - back)), fill);
    }
    var p = s > 0.19 ? inkSpringAt(s - 0.19, stiffness: 300, damping: 0.66) : -1.0;
    if (left != null) p = math.min(p, 1 - inkSmooth(inkSegment(left, 0, 0.24)));
    if (p >= 0 && !state._fell) {
      final still = left == null && s > _InkToastCardState._come && low.still;
      // Sideways it hardly passes its place, so it does not run over the edges of the screen.
      final wide = p > 1 ? 1 + (p - 1) * 0.3 : p;
      final lifted = left == null ? inkSegment(p, 0.7, 1) : 0.0;
      if (lifted > 0) {
        final under = Rect.fromCenter(center: c + offset, width: size.width * math.min(wide, 1), height: size.height * math.min(p, 1));
        canvas.drawRRect(
          RRect.fromRectAndRadius(under, Radius.circular(radius)),
          shadow.toPaint()..color = shadow.color.withValues(alpha: shadow.color.a * lifted),
        );
      }
      if (still) {
        canvas.drawRRect(card, fill);
      } else {
        drawInkShape(canvas, [
          for (final (q, _) in inkBoxOutline(Offset.zero & size, radius))
            () {
              final angle = math.atan2((q.dy - c.dy) / size.height, (q.dx - c.dx) / size.width);
              final from = Offset(c.dx, c.dy - 4) + Offset.fromDirection(angle, 15);
              final at = Offset(inkLerp(from.dx, q.dx, wide), inkLerp(from.dy, q.dy, p));
              return at.dy > c.dy ? at + Offset(0, low.at(q.dx) * inkSmooth(inkSegment(q.dy, c.dy, c.dy + 24))) : at;
            }(),
        ], color);
      }
      final drip = state._drip;
      if (drip != null && left == null && drip.current > 0.5) {
        canvas.drawPath(drip.path(size.height + low.at(drip.x) - 1, root: 5), fill);
      }
    }
    canvas.restore();
    state._drops.paint(canvas, color);
  }

  /// Ink hanging [long] down from an edge at [top], its drop [width] wide; [pinch] is how far its neck has closed.
  static Path _neck(double x, double top, double long, double width, double pinch) {
    final drop = math.min(width / 2, long * 0.45), at = top + long - drop;
    final root = drop * 2.1, neck = drop * inkLerp(0.8, 0.1, pinch), thin = top + (at - top) * 0.55;
    return Path()
      ..moveTo(x - root, top)
      ..cubicTo(x - root * 0.45, top, x - neck, top + (thin - top) * 0.4, x - neck, thin)
      ..cubicTo(x - neck, thin + (at - thin) * 0.5, x - drop, at - (at - thin) * 0.55, x - drop, at)
      ..arcToPoint(Offset(x + drop, at), radius: Radius.circular(drop), clockwise: false)
      ..cubicTo(x + drop, at - (at - thin) * 0.55, x + neck, thin + (at - thin) * 0.5, x + neck, thin)
      ..cubicTo(x + neck, top + (thin - top) * 0.4, x + root * 0.45, top, x + root, top)
      ..close();
  }

  @override
  bool shouldRepaint(_ToastPainter old) => old.color != color || old.radius != radius;
}

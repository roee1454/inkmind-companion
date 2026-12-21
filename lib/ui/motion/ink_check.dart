import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import 'ink_squiggle.dart' show partOf;

/// The design system's check-in-a-circle glyph, written by hand when an action that matters is done (a payment
/// recorded, a session closed): the colour plate grows from the centre and slides into register, then the circle and the
/// tick are written. Every stage settles on the app's spring, not on a straight line. When the device asks for less
/// motion it fades in whole.
///
/// It plays once when it first appears; give it a new [key] to play it again.
class InkCheck extends StatefulWidget {
  const InkCheck({super.key, this.size = 22, this.color});

  final double size;

  /// The ink; the plate is the same colour at 22%, as in every glyph. The icon colour of the theme when null.
  final Color? color;

  /// How long the whole drawing takes to settle.
  static const duration = Duration(milliseconds: 900);

  @override
  State<InkCheck> createState() => _InkCheckState();
}

class _InkCheckState extends State<InkCheck> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this, duration: InkCheck.duration)..forward();

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? IconTheme.of(context).color ?? context.colors.iconPrimary;
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final painter = CustomPaint(
      size: Size.square(widget.size),
      painter: _CheckPainter(_t, color, reduced),
    );
    if (!reduced) return painter;
    return FadeTransition(opacity: CurvedAnimation(parent: _t, curve: const Interval(0, 0.35)), child: painter);
  }
}

/// A damped spring from 0 to 1, [x] seconds after it starts: the app's balanced feel unless told otherwise.
double inkSpring(double x, {double stiffness = 420, double dampingRatio = 0.8}) {
  if (x <= 0) return 0;
  final w = math.sqrt(stiffness);
  final wd = w * math.sqrt(1 - dampingRatio * dampingRatio);
  return 1 - math.exp(-dampingRatio * w * x) * (math.cos(wd * x) + (dampingRatio * w / wd) * math.sin(wd * x));
}

// The checkCircle glyph (assets/icons/checkCircle.svg) in its 24 box.
final Path _circle = Path()
  ..moveTo(3, 12)
  ..arcToPoint(const Offset(21, 12.1), radius: const Radius.elliptical(9, 9.12), largeArc: true, clockwise: false)
  ..arcToPoint(const Offset(3, 12), radius: const Radius.elliptical(9.12, 9), largeArc: true, clockwise: false)
  ..close();
final Path _tick = Path()
  ..moveTo(8, 12.4)
  ..lineTo(11, 15.2)
  ..lineTo(16.2, 9);

class _CheckPainter extends CustomPainter {
  _CheckPainter(this.t, this.color, this.reduced) : super(repaint: t);

  final Animation<double> t;
  final Color color;
  final bool reduced;

  @override
  void paint(Canvas canvas, Size size) {
    final s = t.value * InkCheck.duration.inMilliseconds / 1000;
    final plate = reduced ? 1.0 : inkSpring(s);
    final ring = reduced ? 1.0 : inkSpring(s - 0.08).clamp(0.0, 1.0);
    final tick = reduced ? 1.0 : inkSpring(s - 0.2, stiffness: 300, dampingRatio: 0.85).clamp(0.0, 1.0);
    canvas.scale(size.width / 24);
    // Plate: grows from the centre and slides into its (1.1, 1.1) offset with the same spring (it may overshoot a hair).
    canvas.save();
    canvas.translate(12 + 1.1 * plate, 12 + 1.1 * plate);
    canvas.scale(math.max(0, plate));
    canvas.translate(-12, -12);
    canvas.drawPath(_circle, Paint()..color = color.withValues(alpha: color.a * 0.22));
    canvas.restore();
    final ink = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(partOf(_circle, 0, ring), ink);
    canvas.drawPath(partOf(_tick, 0, tick), ink);
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.color != color || old.reduced != reduced;
}

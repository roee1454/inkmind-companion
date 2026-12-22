import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../app_glyph.dart';
import '../app_icons.dart';
import 'ink_spill.dart';
import 'ink_squiggle.dart' show partOf;

/// The design system's check-in-a-circle glyph, played when an action that matters is done (a payment recorded, a
/// session closed): the paint splash lands, the ink blot spreads over it, the tick is written into the blot, and the
/// ink starts to drip. Every stage settles on the app's spring, not on a straight line. When the device asks for less
/// motion it fades in whole.
///
/// In the look without ink it is the glyph as it is, with nothing to play.
///
/// It plays once when it first appears; give it a new [key] to play it again.
class InkCheck extends StatefulWidget {
  const InkCheck({super.key, this.size = 22, this.color});

  final double size;

  /// The ink; the splash follows it as in every glyph ([AppGlyphIcon.splashFor]). The icon colour of the theme when
  /// null.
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
    if (!DisplayScope.of(context).components.hasInk) return AppGlyphIcon(AppIcons.check, size: widget.size, color: color);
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

// The checkCircle glyph (assets/icons/checkCircle.svg) in its 24 box: the splash, the ink blot with its two drips, and
// the tick cut out of the blot. Keep in step with tool/icons/build.js.
const Offset _centre = Offset(12, 10.8);
const double _radius = 8.5;
final Path _splash = Path()
  ..addPolygon(const [
    Offset(22.3, 8.83), Offset(22.37, 9.69), Offset(21.94, 10.75), Offset(21.48, 11.82), Offset(21.45, 12.71),
    Offset(21.4, 13.49), Offset(20.86, 14.23), Offset(20.6, 14.74), Offset(20.59, 15.53), Offset(20.84, 16.6),
    Offset(21.34, 17.95), Offset(21.74, 19.17), Offset(21.68, 19.85), Offset(21.16, 19.97), Offset(20.19, 19.54),
    Offset(18.14, 18.42), Offset(16.82, 17.89), Offset(15.02, 17.8), Offset(13.34, 18.15), Offset(12.54, 18.25),
    Offset(11.86, 18.11), Offset(10.22, 17.84), Offset(9.35, 17.6), Offset(8.75, 16.91), Offset(8.09, 16.18),
    Offset(7.03, 15.79), Offset(6.14, 15.29), Offset(5.97, 14.23), Offset(5.95, 13.14), Offset(5.51, 12.51),
    Offset(4.91, 11.96), Offset(4.42, 11.11), Offset(4.19, 10.13), Offset(4.38, 9.21), Offset(5.55, 7.45),
    Offset(6.08, 6.51), Offset(6.13, 5.42), Offset(6.16, 4.4), Offset(6.66, 3.65), Offset(7.16, 2.81),
    Offset(7.21, 1.51), Offset(7.26, 0.91), Offset(7.59, 0.66), Offset(8.2, 0.76), Offset(9.1, 1.21),
    Offset(10.05, 1.73), Offset(10.8, 2.06), Offset(11.35, 2.18), Offset(11.71, 2.11), Offset(12.35, 1.85),
    Offset(13.22, 1.77), Offset(15.25, 1.85), Offset(16.4, 1.71), Offset(17.74, 1.12), Offset(18.37, 0.85),
    Offset(18.83, 0.85), Offset(19.12, 1.13), Offset(19.23, 1.68), Offset(19.49, 4.08), Offset(19.94, 5.02),
    Offset(20.9, 5.82), Offset(21.79, 6.56), Offset(22.04, 7.3),
  ], true);
final Path _tick = Path()
  ..moveTo(8.4, 11)
  ..lineTo(11, 13.6)
  ..lineTo(15.8, 8.2);

/// The blot's two drips as the icon has them: x, the height of the tip, width.
const _drips = [(8.6, 22.4, 2.175), (14.6, 21.2, 1.74)];

/// How far below the blot's middle a drip starts when it has only begun to run.
double _edgeUnder(double x) => _centre.dy + math.sqrt(_radius * _radius - (x - _centre.dx) * (x - _centre.dx));

class _CheckPainter extends CustomPainter {
  _CheckPainter(this.t, this.color, this.reduced) : super(repaint: t);

  final Animation<double> t;
  final Color color;
  final bool reduced;

  @override
  void paint(Canvas canvas, Size size) {
    final s = t.value * InkCheck.duration.inMilliseconds / 1000;
    final splash = reduced ? 1.0 : inkSpring(s);
    final blot = reduced ? 1.0 : inkSpring(s - 0.08);
    final tick = reduced ? 1.0 : inkSpring(s - 0.2, stiffness: 300, dampingRatio: 0.85).clamp(0.0, 1.0);
    final drips = reduced ? 1.0 : inkSpring(s - 0.32, stiffness: 180, dampingRatio: 0.9).clamp(0.0, 1.0);
    canvas.scale(size.width / 24);

    void grown(double by, VoidCallback draw) {
      canvas.save();
      canvas.translate(_centre.dx, _centre.dy);
      canvas.scale(math.max(0, by));
      canvas.translate(-_centre.dx, -_centre.dy);
      draw();
      canvas.restore();
    }

    // The splash lands first, growing from the centre (it may overshoot a hair).
    grown(splash, () => canvas.drawPath(_splash, Paint()..color = AppGlyphIcon.splashFor(color)));

    // The ink on its own layer, so the tick can be cut out of it and show the splash through.
    final ink = Paint()..color = color;
    canvas.saveLayer(const Rect.fromLTWH(0, 0, 24, 24), Paint());
    grown(blot, () => canvas.drawCircle(_centre, _radius, ink));
    if (drips > 0.08) {
      for (final (x, tip, width) in _drips) {
        final edge = _edgeUnder(x);
        canvas.drawPath(inkDripOffDisc(_centre, _radius, x, edge + (tip - edge) * drips, width), ink);
      }
    }
    canvas.drawPath(
      partOf(_tick, 0, tick),
      Paint()
        ..blendMode = BlendMode.clear
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.color != color || old.reduced != reduced;
}

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../app_glyph.dart';
import 'ink_spill.dart';

/// The app's loading mark: a short heavy wave of ink with a copy in paint a little off under it. While it is written,
/// ink gathers where the line starts and in its dip and runs down in two drips.
///
/// It writes itself from the start, then wipes away from the start, and again (1.6 s a round). The paint follows the
/// ink a moment late. With [drawn] set it does not run: it shows that fraction of the line written (pull to refresh
/// draws it by the distance pulled). When the device asks for less motion the whole line stays and only breathes.
///
/// In the look without ink it is a turning ring of about the same size.
class InkSquiggle extends StatefulWidget {
  const InkSquiggle({super.key, this.width = 40, this.color, this.plateColor, this.drawn, this.strokeWidth, this.inked});

  final double width;

  /// The ink; the brand ink when null.
  final Color? color;

  /// The paint under the ink; the splash that goes with the ink when null ([AppGlyphIcon.splashFor]).
  final Color? plateColor;

  /// 0 to 1: draw this much of the line and hold still.
  final double? drawn;

  /// Ink width in logical pixels; scales with [width] when null.
  final double? strokeWidth;

  /// Whether it is ink; by default as the shared components are. The loading screen has a look of its own.
  final bool? inked;

  /// Width over height of the drawing.
  static const aspect = 40 / 24;

  static const period = Duration(milliseconds: 1600);

  @override
  State<InkSquiggle> createState() => _InkSquiggleState();
}

class _InkSquiggleState extends State<InkSquiggle> with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(vsync: this, duration: InkSquiggle.period);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(InkSquiggle old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final runs = widget.drawn == null;
    if (runs && !_clock.isAnimating) {
      // Every line that runs reads the same wall clock, so two that wait on one page write together.
      final ms = InkSquiggle.period.inMilliseconds;
      _clock
        ..value = (DateTime.now().millisecondsSinceEpoch % ms) / ms
        ..repeat();
    } else if (!runs && _clock.isAnimating) {
      _clock.stop();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ink = widget.color ?? context.colors.textBrand;
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!(widget.inked ?? DisplayScope.of(context).components.hasInk)) {
      return SizedBox.square(
        dimension: widget.width * 0.75,
        child: CircularProgressIndicator(
          value: widget.drawn,
          strokeWidth: widget.strokeWidth ?? 2.5,
          color: ink,
          semanticsLabel: '',
        ),
      );
    }
    return SizedBox(
      width: widget.width,
      height: widget.width / InkSquiggle.aspect,
      child: CustomPaint(
        painter: _SquigglePainter(
          clock: _clock,
          drawn: widget.drawn,
          reduced: reduced,
          ink: ink,
          plate: widget.plateColor ?? AppGlyphIcon.splashFor(ink),
          strokeWidth: widget.strokeWidth,
        ),
      ),
    );
  }
}

/// The wave, in a 40 by 24 box: M4 15 Q9 3 14 13 T24 12 T36 10.
Path _wave() => Path()
  ..moveTo(4, 15)
  ..quadraticBezierTo(9, 3, 14, 13)
  ..quadraticBezierTo(19, 23, 24, 12)
  ..quadraticBezierTo(29, 1, 36, 10);

final Path _wavePath = _wave();

/// The wave's dip (its lowest point is 19, 17.75) bends like a circle of this radius round this middle.
const Offset _dip = Offset(19, 14.85);
const double _dipBend = 2.9;

/// The part of [path] between fractions [from] and [to] of its length.
Path partOf(Path path, double from, double to) {
  final out = Path();
  if (to <= from) return out;
  for (final m in path.computeMetrics()) {
    out.addPath(m.extractPath(m.length * from.clamp(0, 1), m.length * to.clamp(0, 1)), Offset.zero);
  }
  return out;
}

class _SquigglePainter extends CustomPainter {
  _SquigglePainter({
    required this.clock,
    required this.drawn,
    required this.reduced,
    required this.ink,
    required this.plate,
    required this.strokeWidth,
  }) : super(repaint: clock);

  final Animation<double> clock;
  final double? drawn;
  final bool reduced;
  final Color ink;
  final Color plate;
  final double? strokeWidth;

  static double _seg(double t, double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);
  static double _ease(double x) => 1 - math.pow(1 - x, 3).toDouble();

  /// The written span at time [t] (0 to 1 of a round): writes over the first half, wipes away from the start over
  /// the second, each easing out.
  static (double, double) span(double t) => (_ease(_seg(t, 0.55, 1)), _ease(_seg(t, 0, 0.5)));

  /// How far the two drips have run at time [t] (0 to 1 each): they grow while the line is written and are wiped
  /// away with it.
  static (double, double) drips(double t) {
    final (from, _) = span(t);
    return (
      _ease(_seg(t, 0.05, 0.5) * (1 - _seg(from, 0, 0.12))),
      _ease(_seg(t, 0.26, 0.62) * (1 - _seg(from, 0.34, 0.5))),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 40;
    canvas.save();
    canvas.scale(scale);
    final inkWidth = (strokeWidth ?? math.max(2.0, 3 * scale)) / scale;
    Paint stroke(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = inkWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    var inkColor = ink, plateColor = plate;

    Path inkPart;
    Path platePart;
    double first, second;
    final d = drawn;
    if (d != null) {
      inkPart = partOf(_wavePath, 0, d);
      platePart = inkPart;
      first = _ease(_seg(d, 0.1, 0.6));
      second = _ease(_seg(d, 0.5, 1));
    } else if (reduced) {
      final a = 0.55 + 0.45 * (0.5 + 0.5 * math.cos(clock.value * 2 * math.pi));
      inkColor = ink.withValues(alpha: ink.a * a);
      plateColor = plate.withValues(alpha: plate.a * a);
      inkPart = _wavePath;
      platePart = _wavePath;
      first = 1;
      second = 1;
    } else {
      final (a, b) = span(clock.value);
      // The paint is written 100 ms (a sixteenth of the round) behind the ink.
      inkPart = partOf(_wavePath, a, b);
      platePart = partOf(_wavePath, a, math.max(a, b - 0.06));
      (first, second) = drips(clock.value);
    }
    canvas.save();
    canvas.translate(1.6, 1.6);
    canvas.drawPath(platePart, stroke(plateColor));
    canvas.restore();
    canvas.drawPath(inkPart, stroke(inkColor));
    // Ink gathers at the start of the line and in its dip, and runs.
    final fill = Paint()..color = inkColor;
    final dripWidth = inkWidth * 0.9;
    // The first hangs from the round start of the line; the second flows out of the lower edge of the dip, which
    // is close to a disc there.
    final dipEdge = _dip.dy + _dipBend + inkWidth / 2;
    canvas
      ..drawPath(inkDrip(4.3, 15.2, 8.2 * first, dripWidth, flow: 0, root: 1), fill)
      ..drawPath(
        inkDripOffDisc(_dip, _dipBend + inkWidth / 2, 19, dipEdge + (23.7 - dipEdge) * second, dripWidth),
        fill,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_SquigglePainter old) =>
      old.drawn != drawn || old.reduced != reduced || old.ink != ink || old.plate != plate || old.strokeWidth != strokeWidth;
}

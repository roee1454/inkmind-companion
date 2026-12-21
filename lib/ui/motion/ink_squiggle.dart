import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';

/// The app's loading mark: a short hand-drawn wave in ink, with its colour plate printed a little off register under it.
///
/// It writes itself from the start, then erases from the start, and again (1.6 s a round). The plate follows the ink a
/// moment late. With [drawn] set it does not run: it shows that fraction of the line written (pull to refresh draws
/// it by the distance pulled). When the device asks for less motion the whole line stays and only breathes.
class InkSquiggle extends StatefulWidget {
  const InkSquiggle({super.key, this.width = 40, this.color, this.plateColor, this.drawn, this.strokeWidth});

  final double width;

  /// The ink; the brand ink when null.
  final Color? color;

  /// The plate; the brand plate when null.
  final Color? plateColor;

  /// 0 to 1: draw this much of the line and hold still.
  final double? drawn;

  /// Ink width in logical pixels; scales with [width] when null.
  final double? strokeWidth;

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
      _clock.repeat();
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
    final c = context.colors;
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return SizedBox(
      width: widget.width,
      height: widget.width / InkSquiggle.aspect,
      child: CustomPaint(
        painter: _SquigglePainter(
          clock: _clock,
          drawn: widget.drawn,
          reduced: reduced,
          ink: widget.color ?? c.textBrand,
          plate: widget.plateColor ?? c.brandPlate,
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

  /// The written span at time [t] (0 to 1 of a round): writes on the first half, erases on the second, eased.
  static (double, double) span(double t) {
    final e = Curves.easeInOut.transform(t);
    // CSS dashoffset 1 -> 0 -> -1 over the round: shown is [max(0, -o), min(1, 1 - o)].
    final o = 1 - 2 * e;
    return (math.max(0, -o), math.min(1, 1 - o));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 40;
    canvas.save();
    canvas.scale(scale);
    final inkWidth = (strokeWidth ?? math.max(2.0, 2.6 * scale)) / scale;
    Paint stroke(Color color, double w) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final inkPaint = stroke(ink, inkWidth);
    final platePaint = stroke(plate, inkWidth * 1.9);

    Path inkPart;
    Path platePart;
    final d = drawn;
    if (d != null) {
      inkPart = partOf(_wavePath, 0, d);
      platePart = partOf(_wavePath, 0, d);
    } else if (reduced) {
      final a = 0.55 + 0.45 * (0.5 + 0.5 * math.cos(clock.value * 2 * math.pi));
      inkPaint.color = ink.withValues(alpha: ink.a * a);
      platePaint.color = plate.withValues(alpha: plate.a * a);
      inkPart = _wavePath;
      platePart = _wavePath;
    } else {
      final (a, b) = span(clock.value);
      // The plate runs 80 ms (a twentieth of the round) behind the ink.
      final (pa, pb) = span((clock.value - 0.05) % 1);
      inkPart = partOf(_wavePath, a, b);
      platePart = partOf(_wavePath, pa, pb);
    }
    canvas.save();
    canvas.translate(1.2, 1.6);
    canvas.drawPath(platePart, platePaint);
    canvas.restore();
    canvas.drawPath(inkPart, inkPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SquigglePainter old) =>
      old.drawn != drawn || old.reduced != reduced || old.ink != ink || old.plate != plate || old.strokeWidth != strokeWidth;
}

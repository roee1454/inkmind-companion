import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../motion/ink_spill.dart';

/// The colours of the ink that hangs over the sign-in pages: the brand ink with the paint of the icons under it. In
/// the dark theme the brand ink is light, and half a screen of it would glare, so the curtain is a deep navy there.
({Color ink, Color splash, Color logo}) inkCurtainColors(BuildContext context) {
  final c = context.colors;
  final dark = Theme.of(context).brightness == Brightness.dark;
  return dark
      ? (ink: Palette.navy800, splash: Palette.azure600, logo: c.textBrand)
      : (ink: c.bgInverse, splash: Palette.azure300, logo: c.textOnPrimary);
}

/// One drip of the curtain: where it hangs, how far and how wide.
typedef _Drip = ({double x, double length, double width});

/// The lower edge of a field of ink, drawn over the top of what sits under it: a rough line with paint showing below
/// it, drips, and two drops that already fell. The long drips hang near the sides, so a centred title that keeps
/// [sideClear] from each side can start [textTop] below the top of this widget and sit between them.
///
/// The drips run down once when the page opens; with less motion asked for they are simply there.
class InkCurtainEdge extends StatefulWidget {
  const InkCurtainEdge({super.key, required this.ink, required this.splash});

  final Color ink;
  final Color splash;

  /// How far the longest drip and its fallen drop reach below the top of the widget.
  static const height = 132.0;

  /// Where text between the long drips can start.
  static const textTop = 64.0;

  /// How far from each side that text has to stay (the long drips hang a fixed distance from the sides).
  static const sideClear = 40.0;

  /// Where the long drips hang, from the left and from the right side.
  static const _longLeft = 26.0;
  static const _longRight = 28.0;

  @override
  State<InkCurtainEdge> createState() => _InkCurtainEdgeState();
}

class _InkCurtainEdgeState extends State<InkCurtainEdge> with SingleTickerProviderStateMixin {
  late final AnimationController _run = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _run.value = 1;
    } else if (!_run.isAnimating && _run.value == 0) {
      _run.forward();
    }
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: SizedBox(
          height: InkCurtainEdge.height,
          child: AnimatedBuilder(
            animation: _run,
            builder: (context, _) => CustomPaint(
              size: Size.infinite,
              painter: _EdgePainter(widget.ink, widget.splash, Curves.easeOutExpo.transform(_run.value)),
            ),
          ),
        ),
      ),
    );
  }
}

class _EdgePainter extends CustomPainter {
  _EdgePainter(this.ink, this.splash, this.run);

  final Color ink;
  final Color splash;

  /// 0 to 1: how far the drips have run.
  final double run;

  /// Where the edge rests, below the top of the widget.
  static const _rest = 22.0;

  /// The height of a rough edge at [x]: two slow waves, the same on every device.
  static double _wave(double x, double amp, double waves, double phase) {
    final t = x / 390;
    return amp * (0.62 * math.sin(t * waves * 2 + phase) + 0.38 * math.sin(t * waves * 5.3 + phase * 1.7));
  }

  double _inkAt(double x) => _rest + _wave(x, 6, 2.3, 0.9);
  double _splashAt(double x) => _rest + 7 + _wave(x, 13, 1.4, 4.1);

  Path _field(double width, double Function(double) edge) {
    final out = Path()
      ..moveTo(0, -1)
      ..lineTo(0, edge(0));
    for (var x = 6.0; x < width; x += 6) {
      out.lineTo(x, edge(x));
    }
    return out
      ..lineTo(width, edge(width))
      ..lineTo(width, -1)
      ..close();
  }

  /// The long drips hang a fixed distance from the sides and the short ones next to them; a wide window gets more of
  /// them between, kept short where the words are.
  List<_Drip> _drips(double width) {
    final out = <_Drip>[
      (x: InkCurtainEdge._longLeft, length: 84, width: 16),
      (x: 78, length: 34, width: 10),
      (x: width - 92, length: 26, width: 9),
      (x: width - InkCurtainEdge._longRight, length: 62, width: 13),
    ];
    const lengths = [58.0, 104.0, 30.0, 76.0, 40.0, 92.0];
    const gaps = [96.0, 152.0, 118.0, 174.0, 104.0, 138.0];
    var i = 0;
    for (var x = 206.0; x < width - 190; x += gaps[i % gaps.length], i++) {
      final overWords = (x - width / 2).abs() < 250;
      final length = overWords ? 24.0 + (i % 3) * 5 : lengths[i % lengths.length];
      out.add((x: x, length: length, width: 8 + length * 0.11));
    }
    return out;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final inkPaint = Paint()..color = ink;
    final splashPaint = Paint()..color = splash;
    final grown = 0.25 + 0.75 * run;
    final drips = _drips(w);

    canvas.drawPath(_field(w, _splashAt), splashPaint);
    for (final (x, length) in [(drips.first.x + 26, 24.0), (drips[3].x - 30, 30.0)]) {
      canvas.drawPath(inkDrip(x, _splashAt(x), length * grown, 10, root: 16), splashPaint);
    }
    canvas.drawPath(_field(w, _inkAt), inkPaint);
    for (final d in drips) {
      final slope = (_inkAt(d.x + 1) - _inkAt(d.x - 1)) / 2;
      canvas.drawPath(inkDrip(d.x, _inkAt(d.x), d.length * grown, d.width, slope: slope, root: 16), inkPaint);
    }
    // The drops that fell from the two long drips land once the drips have run.
    final landed = ((run - 0.6) / 0.4).clamp(0.0, 1.0);
    if (landed > 0) {
      final fallen = Paint()..color = ink.withValues(alpha: ink.a * landed);
      canvas
        ..drawCircle(Offset(drips.first.x, _inkAt(drips.first.x) + drips.first.length + 13), 3.6, fallen)
        ..drawCircle(Offset(drips[3].x, _inkAt(drips[3].x) + drips[3].length + 20), 3, fallen);
    }
  }

  @override
  bool shouldRepaint(_EdgePainter old) => old.ink != ink || old.splash != splash || old.run != run;
}

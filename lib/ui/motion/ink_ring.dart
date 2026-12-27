import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The app's spinner: a stroke of ink that runs round a pale track, a wet round head in front and a tail that dries out
/// behind it. One turn takes [period].
///
/// Every ring on the screen is at the same place in its turn, because they all read the same wall clock: two parts of a
/// page that wait together turn together. When the device asks for less motion the stroke stands still and breathes.
class InkRing extends StatefulWidget {
  const InkRing({super.key, required this.size, required this.stroke, required this.ink, required this.track});

  /// Across the whole ring, its head included.
  final double size;

  /// How wide the ink is behind the head. The head is a touch wider, the tail runs out to nothing.
  final double stroke;
  final Color ink;
  final Color track;

  static const period = Duration(milliseconds: 1100);

  @override
  State<InkRing> createState() => _InkRingState();
}

class _InkRingState extends State<InkRing> with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(vsync: this, duration: InkRing.period);

  @override
  void initState() {
    super.initState();
    final ms = InkRing.period.inMilliseconds;
    _clock
      ..value = (DateTime.now().millisecondsSinceEpoch % ms) / ms
      ..repeat();
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: widget.size,
    child: CustomPaint(
      painter: InkRingPainter(
        clock: _clock,
        stroke: widget.stroke,
        ink: widget.ink,
        track: widget.track,
        still: MediaQuery.maybeDisableAnimationsOf(context) ?? false,
      ),
    ),
  );
}

class InkRingPainter extends CustomPainter {
  InkRingPainter({required this.clock, required this.stroke, required this.ink, required this.track, required this.still}) : super(repaint: clock);

  final Animation<double> clock;
  final double stroke;
  final Color ink;
  final Color track;

  /// The stroke stands and breathes instead of turning.
  final bool still;

  /// How far round the stroke reaches, and how much wider than the stroke its head is.
  static const reach = 1.5 * math.pi;
  static const head = 1.22;

  /// The stroke in a ring of [radius] round the origin, its head at the top and its tail behind it. It is the same in
  /// every frame: only the canvas turns.
  static Path strokeOf(double radius, double width) {
    const steps = 40;
    // Half the width of the ink at [t], 0 at the tail to 1 at the head: it swells fast and then keeps its width.
    double half(double t) => width / 2 * (1 - math.pow(1 - t, 2.2).toDouble());
    Offset at(double t, double r) => Offset.fromDirection(-math.pi / 2 - reach * (1 - t), r);
    return Path()
      ..addPolygon([
        for (var i = 0; i <= steps; i++) at(i / steps, radius + half(i / steps)),
        for (var i = steps; i >= 0; i--) at(i / steps, radius - half(i / steps)),
      ], true)
      ..addOval(Rect.fromCircle(center: at(1, radius), radius: width * head / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final radius = (size.shortestSide - stroke * head) / 2;
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..drawCircle(
        Offset.zero,
        radius,
        Paint()
          ..color = track
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke * 0.72,
      );
    final breath = still ? 0.55 + 0.45 * (0.5 + 0.5 * math.cos(clock.value * 2 * math.pi)) : 1.0;
    if (!still) canvas.rotate(clock.value * 2 * math.pi);
    canvas
      ..drawPath(strokeOf(radius, stroke), Paint()..color = ink.withValues(alpha: ink.a * breath))
      ..restore();
  }

  @override
  bool shouldRepaint(InkRingPainter old) => old.stroke != stroke || old.ink != ink || old.track != track || old.still != still;
}

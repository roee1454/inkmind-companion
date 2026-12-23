import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../motion/ink_live.dart';
import '../motion/ink_mesh.dart';
import '../motion/ink_spill.dart';

/// The studio's round badge the way the opening video leaves it: cut out of a big blot of ink, with a splash of paint
/// peeking from behind, ink running from the blot's lower edge and a few spatters around. The lettering and the mark
/// are the original drawing (assets/splash/badge.svg), shown in the colour of the [ground] they sit on.
///
/// Everything is drawn in the opening video's own coordinates (a 720 by 1560 frame with the badge at its centre) and
/// with the video's numbers, so at [life] 0 this is exactly the video's last frame. As [life] rises to 1 the blot's
/// edge breathes, the splash drifts round, and the drips grow heavy and let drops go as [time] (seconds) runs.
class InkBadge extends StatelessWidget {
  const InkBadge({
    super.key,
    required this.scale,
    required this.ink,
    required this.splash,
    required this.ground,
    this.time = 0,
    this.life = 0,
    this.drips,
    this.spread = 1,
  });

  /// Screen pixels per unit of the video's frame.
  final double scale;
  final Color ink;
  final Color splash;
  final Color ground;
  final double time;
  final double life;

  /// The drips when they live on their own ([livingDrips]); null for the round they run by [time].
  final List<InkRunner>? drips;

  /// How far the drips and the spatters are out of the blot: 1 at rest, 0 when the badge has gathered to travel.
  final double spread;

  /// Drips that let real drops go, in the video's frame, one for each drip of the badge. At rest they are where the
  /// video leaves them.
  static List<InkRunner> livingDrips({required bool lively}) => [
    for (final (i, (x, tip, width, _, _)) in _dripMarks.indexed)
      InkRunner(
        x: x,
        length: tip - dripBase(i),
        width: width,
        every: (lively ? const [2.9, 3.6, 2.5, 3.3, 4.4] : const [5.2, 6.2, 4.6, 6.8, 7.4])[i],
        wait: (lively ? const [0.9, 1.7, 0.1, 1.2, 2.3] : const [0.7, 2.4, 0.1, 1.5, 3.1])[i],
        reach: i == _shortest ? 6 : 0.55,
        seed: i + 2,
      ),
  ];

  /// The height in the frame that the lengths of [livingDrips] are measured from.
  static double dripBase(int i) => i == _shortest ? 1072 : _dripFrom;

  /// The badge's box in the video's frame (the SVG's viewBox) and its centre there.
  static const box = Size(580, 610);
  static const centre = Offset(359, 779);

  /// How far below the badge's centre ink can reach (the longest drip at its heaviest, and its drop), in frame units.
  static const reachBelow = 614.0;

  static const asset = 'assets/splash/badge.svg';

  @override
  Widget build(BuildContext context) {
    final w = box.width * scale, h = box.height * scale;
    return Semantics(
      label: 'INK MIND TATTOO',
      image: true,
      child: SizedBox(
        width: w,
        height: h,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _BlotPainter(scale: scale, ink: ink, splash: splash, time: time, life: life, drips: drips, spread: spread)),
            ),
            RepaintBoundary(
              child: SvgPicture.asset(
                asset,
                width: w,
                height: h,
                theme: SvgTheme(currentColor: ground),
                excludeFromSemantics: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final _blot = InkBlob(359, 779, 322, 23, points: 60, rough: 0.028, spikes: 5, spikeLength: 0.1);
final _splash = InkBlob(380, 802, 338, 11, points: 52, rough: 0.06, spikes: 8, spikeLength: 0.2);

/// Where ink runs from the blot's lower edge: x, the height its tip rests at, width, seconds a round, where in its
/// round it starts. A drip grows heavy by a share of its length below [_dripFrom], about where the blot ends.
const _dripFrom = 1086.0;
const _dripMarks = [
  (452.0, 1170.0, 30.0, 5.0, 0.1),
  (384.0, 1138.0, 22.0, 4.0, 0.55),
  (300.0, 1218.0, 34.0, 5.8, 0.35),
  (226.0, 1126.0, 24.0, 4.5, 0.8),
  (522.0, 1080.0, 19.0, 3.8, 0.25),
];

/// This one ends above the line the others are measured from.
const _shortest = 4;

/// Spatters round the blot: x, y, radius. Every second one is paint, the rest ink.
const _dots = [
  (690.0, 640.0, 9.0),
  (712.0, 716.0, 5.0),
  (22.0, 640.0, 7.0),
  (10.0, 900.0, 5.0),
  (700.0, 960.0, 7.0),
  (40.0, 1040.0, 6.0),
  (610.0, 1170.0, 6.0),
  (130.0, 1160.0, 5.0),
  (676.0, 540.0, 4.0),
  (60.0, 520.0, 4.5),
];

class _BlotPainter extends CustomPainter {
  _BlotPainter({required this.scale, required this.ink, required this.splash, required this.time, required this.life, this.drips, this.spread = 1});

  final double scale;
  final Color ink;
  final Color splash;
  final double time;
  final double life;
  final List<InkRunner>? drips;
  final double spread;

  /// How far the splash drifts from its place, how much the edges breathe, how long a round of the drift takes, and
  /// how far a drop falls before it is gone (frame units).
  static const drift = 9.0;
  static const breath = 0.028;
  static const round = 5.2;
  static const fall = 90.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale)
      ..translate(-InkBadge.centre.dx, -InkBadge.centre.dy);
    final inkPaint = Paint()..color = ink;
    final splashPaint = Paint()..color = splash;
    final a = time * 2 * math.pi / round;
    final shift = Offset(math.cos(a), math.sin(a)) * (drift * life);
    drawInkStar(canvas, Offset(_splash.cx, _splash.cy) + shift, _splash.outline(time: time, wobble: breath * life, shift: shift), splash);
    // The drips are fitted to the blot's edge as it is in this frame, so they stay joined to it while it breathes.
    final edge = _blot.outline(time: time, wobble: breath * 0.45 * life);
    drawInkStar(canvas, Offset(_blot.cx, _blot.cy), edge, ink);
    for (final (i, (x, tip, width, seconds, start)) in _dripMarks.indexed) {
      if (spread < 0.02) break;
      final living = drips?[i];
      if (living != null) {
        final end = InkBadge.dripBase(i) + living.current;
        canvas.drawPath(
          inkDripOffEdge(edge, x, _dripFrom + (end - _dripFrom) * spread, width, bulb: living.bulb, pinch: living.pinch),
          inkPaint,
        );
        continue;
      }
      final (grown, drop) = inkDripCycle((time / seconds + start) % 1);
      final length = tip - _dripFrom;
      canvas.drawPath(inkDripOffEdge(edge, x, _dripFrom + length * (1 + (grown - 1) * life) * spread, width), inkPaint);
      if (drop != null && life >= 1) {
        final top = _dripFrom + length * 1.55 + width * 0.3;
        canvas.drawPath(inkDrop(x, top + drop * drop * fall, width * 0.42 * (1 - drop)), inkPaint);
      }
    }
    for (var i = 0; i < _dots.length; i++) {
      final (x, y, r) = _dots[i];
      canvas.drawCircle(Offset(x, y), r * spread, i.isOdd ? splashPaint : inkPaint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BlotPainter old) =>
      drips != null || old.spread != spread || old.time != time || old.life != life || old.scale != scale || old.ink != ink || old.splash != splash;
}

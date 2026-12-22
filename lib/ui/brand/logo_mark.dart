import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../app_glyph.dart';
import '../motion/ink_live.dart';
import '../motion/ink_mesh.dart';
import '../motion/ink_spill.dart';
import 'logo_path.dart';

Path? _cached;

/// The logo outline in logo coordinates (see logo_path.dart), parsed once.
Path _logoPath() {
  if (_cached != null) return _cached!;
  final path = Path()..fillType = PathFillType.evenOdd;
  final tokens = RegExp(r'([MLZ])|(-?\d+(?:\.\d+)?)').allMatches(logoPathData).map((m) => m[0]!).toList();
  var i = 0;
  while (i < tokens.length) {
    switch (tokens[i]) {
      case 'M':
        path.moveTo(double.parse(tokens[i + 1]), double.parse(tokens[i + 2]));
        i += 3;
      case 'L':
        path.lineTo(double.parse(tokens[i + 1]), double.parse(tokens[i + 2]));
        i += 3;
      case 'Z':
        path.close();
        i += 1;
      default:
        // Implicit repeat of the previous command (coordinate pairs after L).
        path.lineTo(double.parse(tokens[i]), double.parse(tokens[i + 1]));
        i += 2;
    }
  }
  return _cached = path;
}

Matrix4 _fit(Size size) {
  final scale = math.min(size.width / logoWidth, size.height / logoHeight);
  final dx = (size.width - logoWidth * scale) / 2 - logoLeft * scale;
  final dy = (size.height - logoHeight * scale) / 2 - logoTop * scale;
  return Matrix4.identity()
    ..translateByDouble(dx, dy, 0, 1)
    ..scaleByDouble(scale, scale, 1, 1);
}

// The small logo's blot and the splash behind it, in logo coordinates (the logo's centre is 255.8, 255.8).
final _markBlot = InkBlob(255.8, 255.8, 285, 23, points: 52, rough: 0.03, spikes: 5, spikeLength: 0.1);
final _markSplash = InkBlob(275, 275, 299, 11, points: 46, rough: 0.06, spikes: 7, spikeLength: 0.2);

/// Ink running from the blot's lower edge: x, the height of its tip, width.
const _markDripMarks = [(196.0, 624.0, 38.0), (288.0, 582.0, 26.0), (362.0, 590.0, 30.0)];

/// About where the blot ends above its drips.
const _markDripFrom = 541.0;

/// The blot's outline, for fitting the drips to it.
final _markEdge = _markBlot.outline();

final _mark = InkStamp<Color>((canvas, color) => canvas.drawPath(_logoPath(), Paint()..color = color));
final _blot = InkStamp<Color>((canvas, color) => canvas.drawPath(_markBlot.path(), Paint()..color = color));

/// The whole logo in its ink as it is at rest.
final _stillMark = InkStamp<({Color ink, Color splash})>((canvas, colors) {
  final ink = Paint()..color = colors.ink;
  canvas
    ..drawPath(_withoutLogo(_markSplash.path()), Paint()..color = colors.splash)
    ..drawPath(_withoutLogo(_markBlot.path()), ink);
  for (final (x, tip, width) in _markDripMarks) {
    canvas.drawPath(inkDripOffEdge(_markEdge, x, tip, width), ink);
  }
});

/// [shape] with the logo cut out of it. The logo lies wholly inside the blot and the splash, so where the rule is
/// even-odd, adding it takes it out.
Path _withoutLogo(Path shape) => Path()
  ..fillType = PathFillType.evenOdd
  ..addPath(shape, Offset.zero)
  ..addPath(_logoPath(), Offset.zero);

/// The drips of a logo whose ink is wet: now and then one lets a drop go. The page around it steps them and says where
/// the drops fall ([place]).
class InkLogoDrips {
  InkLogoDrips({required bool lively})
    : runners = [
        for (final (i, (x, tip, width)) in _markDripMarks.indexed)
          InkRunner(
            x: x,
            length: tip - _markDripFrom,
            width: width,
            every: (lively ? const [3.0, 4.4, 3.7] : const [6.6, 9.0, 8.0])[i],
            wait: (lively ? const [0.9, 2.9, 1.9] : const [1.8, 6.4, 4.2])[i],
            reach: 0.62,
            seed: 11 + i,
          ),
      ];

  final List<InkRunner> runners;

  /// Seconds the ink has moved, and how much the paint behind the logo drifts, 0 to 1.
  double time = 0;
  double life = 0;

  /// [onDrop] gets where in [box] (the logo's own) the drop let go, and its radius there.
  void step(double dt, Rect box, void Function(Offset at, double radius) onDrop) {
    time += dt;
    final scale = math.min(box.width / logoWidth, box.height / logoHeight);
    for (final r in runners) {
      r.step(
        dt,
        (below, radius) => onDrop(
          box.center + Offset(r.x - logoLeft - logoWidth / 2, _markDripFrom + below - logoTop - logoHeight / 2) * scale,
          radius * scale * 1.12,
        ),
      );
    }
  }

  void rest() {
    for (final r in runners) {
      r.every = null;
    }
  }

  bool get still => runners.every((r) => r.still);
}

/// Paints the logo into [box]: cut out of a blot of ink with a splash of paint behind it, or, without a [splash], the
/// mark alone, as it was before the ink, with [light] over it.
///
/// Wet ink ([drips]) changes every frame. To cut the logo out of that would take a layer of its own each time, so there
/// the logo is painted over it in the colour it stands on, the [ground].
void paintLogoMark(Canvas canvas, Rect box, {required Color color, Color? splash, Color? ground, InkLogoDrips? drips, Shader? light}) {
  assert(drips == null || ground != null);
  final fit = _fit(box.size).storage;
  canvas
    ..save()
    ..translate(box.left, box.top)
    ..save()
    ..transform(fit);
  if (splash == null) {
    _mark.draw(canvas, color);
  } else if (drips == null) {
    _stillMark.draw(canvas, (ink: color, splash: splash));
  } else {
    final wobble = 0.02 * drips.life, turn = drips.time * math.pi / 3;
    final shift = Offset(math.cos(turn), math.sin(turn)) * (wobble * 250);
    drawInkStar(
      canvas,
      Offset(_markSplash.cx, _markSplash.cy) + shift,
      _markSplash.outline(time: drips.time, wobble: wobble, shift: shift),
      splash,
    );
    _blot.draw(canvas, color);
    final ink = Paint()..color = color;
    for (final (i, (x, _, width)) in _markDripMarks.indexed) {
      final r = drips.runners[i];
      canvas.drawPath(inkDripOffEdge(_markEdge, x, _markDripFrom + r.current, width, bulb: r.bulb, pinch: r.pinch), ink);
    }
    _mark.draw(canvas, ground!);
  }
  canvas.restore();
  if (light != null) canvas.drawPath(_logoPath().transform(fit), Paint()..shader = light);
  canvas.restore();
}

class _LogoPainter extends CustomPainter {
  _LogoPainter(this.color, this.splash);

  final Color color;
  final Color? splash;

  @override
  void paint(Canvas canvas, Size size) => paintLogoMark(canvas, Offset.zero & size, color: color, splash: splash);

  @override
  bool shouldRepaint(_LogoPainter old) => old.color != color || old.splash != splash;
}

/// The Inkmind logo cut out of a blot of ink with a splash of paint behind it, as on the loading screen's badge.
/// [height] is the height of the logo itself: the blot, the splash and the drips spill a little past the box.
///
/// In the look without ink it is the mark alone.
class LogoMark extends StatelessWidget {
  const LogoMark({super.key, this.height = 32, this.color, this.inked});

  final double height;

  /// The ink of the blot; the brand ink when null. The splash follows it ([AppGlyphIcon.splashFor]).
  final Color? color;

  /// Whether it stands in ink; by default as the shared components do. The sign-in screens have a look of their own.
  final bool? inked;

  /// How far the drips hang below the box, as a share of [height]: leave this much room for what sits right under.
  static const spillBelow = 0.3;

  static Size sizeFor(double height) => Size(height * logoWidth / logoHeight, height);

  @override
  Widget build(BuildContext context) {
    final ink = color ?? context.colors.textBrand;
    final inked = this.inked ?? DisplayScope.of(context).components.hasInk;
    return SizedBox.fromSize(
      size: sizeFor(height),
      child: CustomPaint(painter: _LogoPainter(ink, inked ? AppGlyphIcon.splashFor(ink) : null)),
    );
  }
}

/// Mark plus the INK MIND wordmark, as in the navigation bars.
class BrandLockup extends StatelessWidget {
  const BrandLockup({super.key, this.markHeight = 32, this.color});

  final double markHeight;

  /// The ink of the mark and the wordmark; the brand ink when null. Set it where the lockup stands on ink.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        LogoMark(height: markHeight, color: color),
        const SizedBox(width: Space.md),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'INK MIND',
              textDirection: TextDirection.ltr,
              style: AppText.titleMedium.copyWith(color: color ?? c.textBrand, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}

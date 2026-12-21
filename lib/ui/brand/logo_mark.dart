import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../motion/ink_squiggle.dart';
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

class _LogoPainter extends CustomPainter {
  _LogoPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(_logoPath().transform(_fit(size).storage), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_LogoPainter old) => old.color != color;
}

/// The Inkmind brain-and-face mark, drawn as a single colour.
class LogoMark extends StatelessWidget {
  const LogoMark({super.key, this.height = 32, this.color});

  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: height * logoWidth / logoHeight,
      height: height,
      child: CustomPaint(painter: _LogoPainter(color ?? context.colors.textBrand)),
    );
  }
}

/// Mark plus the INK MIND wordmark, as in the navigation bars.
class BrandLockup extends StatelessWidget {
  const BrandLockup({super.key, this.markHeight = 32});

  final double markHeight;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        LogoMark(height: markHeight),
        const SizedBox(width: Space.md),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'INK MIND',
              textDirection: TextDirection.ltr,
              style: AppText.titleMedium.copyWith(color: c.textBrand, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}

/// Full-screen loading state, after the opening video: the full round badge in ink exactly where the video left it, its
/// colour plate drifting slowly around it off register, and the squiggle under the words. When the device asks for
/// less motion the plate stays in register.
class AppLoader extends StatefulWidget {
  const AppLoader({super.key, this.title = 'טוענים את הסטודיו', this.subtitle});

  final String title;
  final String? subtitle;

  /// The opening video's frame (assets/splash), and the badge's box in it (assets/splash/badge.svg's viewBox).
  static const videoSize = Size(720, 1560);
  static const badgeSize = Size(580, 610);

  /// Where the plate rests in the video's last frame, and how far it wanders from there, in video pixels.
  static const plateRest = 8.0;
  static const plateWander = 11.0;
  static const orbit = Duration(milliseconds: 3200);

  @override
  State<AppLoader> createState() => _AppLoaderState();
}

class _AppLoaderState extends State<AppLoader> with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController.unbounded(vsync: this);

  @override
  void initState() {
    super.initState();
    // Seconds since the loader appeared, without end.
    _clock.animateWith(_Clock());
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
    // Runs before any Scaffold exists (the splash route), so it brings its own Material: without one the page is
    // black and Text falls back to the yellow-underlined debug style.
    return Material(
      color: c.bgCanvas,
      child: LayoutBuilder(
        builder: (context, box) {
          final bounded = box.hasBoundedHeight && box.hasBoundedWidth;
          // The video fills the screen (cover), so this scale puts the badge on the pixels the video's last frame had
          // it on. A computer's window has no video and would blow it up: it stops at 360 wide.
          final cover = bounded
              ? math.max(box.maxWidth / AppLoader.videoSize.width, box.maxHeight / AppLoader.videoSize.height)
              : 0.4;
          final scale = math.min(cover, 360 / AppLoader.badgeSize.width);
          final badge = AnimatedBuilder(
            animation: _clock,
            builder: (context, _) {
              final t = _clock.value;
              final a = t * 2 * math.pi * 1000 / AppLoader.orbit.inMilliseconds;
              // The wander grows in from rest, so the first frame matches the video's last.
              final wander = reduced ? 0.0 : AppLoader.plateWander * Curves.easeInOut.transform((t / 0.8).clamp(0, 1));
              final plate = Offset(
                AppLoader.plateRest + wander * math.cos(a),
                AppLoader.plateRest + wander * math.sin(a),
              );
              return _Badge(scale: scale, plate: plate * scale, ink: c.textBrand, plateColor: c.brandPlate);
            },
          );
          final texts = Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(widget.title, textAlign: TextAlign.center, style: AppText.titleMedium.copyWith(color: c.textPrimary)),
              if (widget.subtitle != null) ...[
                const SizedBox(height: Space.xs),
                Text(widget.subtitle!, textAlign: TextAlign.center, style: AppText.bodyMedium.copyWith(color: c.textSecondary)),
              ],
              const SizedBox(height: Space.md),
              const InkSquiggle(width: 54),
            ],
          );
          if (!box.hasBoundedHeight) {
            return Padding(
              padding: const EdgeInsets.all(Space.xl),
              child: Column(mainAxisSize: MainAxisSize.min, children: [badge, const SizedBox(height: Space.xl), texts]),
            );
          }
          final badgeBottom = box.maxHeight / 2 + AppLoader.badgeSize.height * scale / 2;
          return Stack(
            children: [
              Center(child: badge),
              Positioned(
                left: Space.xl,
                right: Space.xl,
                // Three quarters down a phone, and never on the badge.
                top: math.max(box.maxHeight * 0.75, badgeBottom + Space.xl),
                child: texts,
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Seconds since start, for ever.
class _Clock extends Simulation {
  @override
  double x(double time) => time;

  @override
  double dx(double time) => 1;

  @override
  bool isDone(double time) => false;
}

class _Badge extends StatelessWidget {
  const _Badge({required this.scale, required this.plate, required this.ink, required this.plateColor});

  final double scale;
  final Offset plate;
  final Color ink;
  final Color plateColor;

  static const asset = 'assets/splash/badge.svg';

  @override
  Widget build(BuildContext context) {
    final w = AppLoader.badgeSize.width * scale;
    final h = AppLoader.badgeSize.height * scale;
    Widget layer(Color color) => SvgPicture.asset(
      asset,
      width: w,
      height: h,
      theme: SvgTheme(currentColor: color),
      excludeFromSemantics: true,
    );
    return Semantics(
      label: 'INK MIND TATTOO',
      image: true,
      child: SizedBox(
        width: w,
        height: h,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Transform.translate(offset: plate, child: RepaintBoundary(child: layer(plateColor))),
            RepaintBoundary(child: layer(ink)),
          ],
        ),
      ),
    );
  }
}

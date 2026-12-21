import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../motion/ink_check.dart' show inkSpring;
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

/// Full-screen loading state, after the opening video: the full round badge in ink with its colour plate drifting
/// slowly around it off register, the words and the squiggle under it. When the device asks for less motion the
/// plate stays in register.
///
/// With [fromVideo] it starts on the exact pixels where the video's last frame left the badge (the video fills the
/// screen), and once [entered] (the video has started to leave) it springs down to its own size and the words come in.
class AppLoader extends StatefulWidget {
  const AppLoader({
    super.key,
    this.title = 'טוענים את הסטודיו',
    this.subtitle,
    this.settle = false,
    this.fromVideo = false,
    this.entered = true,
  });

  final String title;
  final String? subtitle;

  /// The app is ready: the plate springs back into register under the ink (and the screen is about to fade).
  final bool settle;

  final bool fromVideo;
  final bool entered;

  /// The opening video's frame (assets/splash), and the badge's box in it (assets/splash/badge.svg's viewBox).
  static const videoSize = Size(720, 1560);
  static const badgeSize = Size(580, 610);

  /// The badge's own width: a little over half a phone's, never more than this.
  static const badgeWidth = 220.0;
  static const badgeWidthFraction = 0.56;

  /// Where the plate rests in the video's last frame, and how far it wanders from there, in badge pixels.
  static const plateRest = 8.0;
  static const plateWander = 11.0;
  static const orbit = Duration(milliseconds: 3200);

  @override
  State<AppLoader> createState() => _AppLoaderState();
}

class _AppLoaderState extends State<AppLoader> with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController.unbounded(vsync: this);

  /// When the loader came into view (clock seconds): at once, or when the video started to leave.
  double? _enteredAt;

  /// When the settle began (clock seconds) and where the plate was then.
  double? _settleAt;
  Offset _settleFrom = Offset.zero;
  Offset _plate = const Offset(AppLoader.plateRest, AppLoader.plateRest);

  @override
  void initState() {
    super.initState();
    // Seconds since the loader was built, without end.
    _clock.animateWith(_Clock());
    if (!widget.fromVideo || widget.entered) _enteredAt = 0;
  }

  @override
  void didUpdateWidget(AppLoader old) {
    super.didUpdateWidget(old);
    if (widget.entered && _enteredAt == null) _enteredAt = _clock.value;
    if (widget.settle && !old.settle) {
      _settleAt = _clock.value;
      _settleFrom = _plate;
    } else if (!widget.settle) {
      _settleAt = null;
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  /// Seconds since the loader came into view; 0 while the video still covers it.
  double get _since => _enteredAt == null ? 0 : math.max(0, _clock.value - _enteredAt!);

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
          final width = box.hasBoundedWidth ? box.maxWidth : 390.0;
          final rest = math.min(AppLoader.badgeWidth, width * AppLoader.badgeWidthFraction) / AppLoader.badgeSize.width;
          // The video fills the screen (cover): this scale puts the badge where the video's last frame had it.
          final video = bounded
              ? math.max(box.maxWidth / AppLoader.videoSize.width, box.maxHeight / AppLoader.videoSize.height)
              : rest;
          // After the video's own fade (0.4 s), the badge springs down to its size.
          double shrink() => widget.fromVideo ? (reduced ? 1.0 : inkSpring(_since - 0.35)) : 1.0;
          double scaleNow() => widget.fromVideo && _enteredAt == null ? video : video + (rest - video) * shrink();

          final badge = AnimatedBuilder(
            animation: _clock,
            builder: (context, _) {
              final t = _since;
              final scale = scaleNow();
              final a = t * 2 * math.pi * 1000 / AppLoader.orbit.inMilliseconds;
              // The wander grows in from rest, so the first frame matches the video's last.
              final wander = reduced ? 0.0 : AppLoader.plateWander * Curves.easeInOut.transform((t / 0.8).clamp(0, 1));
              const home = Offset(AppLoader.plateRest, AppLoader.plateRest);
              var plate = Offset(AppLoader.plateRest + wander * math.cos(a), AppLoader.plateRest + wander * math.sin(a));
              final settleAt = _settleAt;
              if (settleAt != null) {
                // Locks into register on the app's spring.
                plate = Offset.lerp(_settleFrom, home, inkSpring(_clock.value - settleAt))!;
              } else {
                _plate = plate;
              }
              return _Badge(scale: scale, plate: plate * scale, ink: c.textBrand, plateColor: c.brandPlate);
            },
          );
          final texts = AnimatedBuilder(
            animation: _clock,
            builder: (context, child) => Opacity(
              opacity: widget.fromVideo ? ((_since - 0.45) / 0.3).clamp(0.0, 1.0) : 1.0,
              child: child,
            ),
            child: Column(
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
            ),
          );
          if (!box.hasBoundedHeight) {
            return Padding(
              padding: const EdgeInsets.all(Space.xl),
              child: Column(mainAxisSize: MainAxisSize.min, children: [badge, const SizedBox(height: Space.xl), texts]),
            );
          }
          // The badge keeps the screen's centre (where the video has it); the words hang under its own size.
          return Stack(
            children: [
              Center(child: badge),
              Positioned(
                left: Space.xl,
                right: Space.xl,
                top: box.maxHeight / 2 + AppLoader.badgeSize.height * rest / 2 + Space.xl,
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

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../app_glyph.dart';
import '../motion/ink_check.dart' show inkSpring;
import '../motion/ink_spill.dart';
import '../motion/ink_squiggle.dart';
import 'ink_badge.dart';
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

/// The blot's outline, for fitting the drips to it.
final _markEdge = _markBlot.outline();

class _LogoPainter extends CustomPainter {
  _LogoPainter(this.color, this.splash);

  final Color color;
  final Color splash;

  @override
  void paint(Canvas canvas, Size size) {
    final fit = _fit(size).storage;
    // Everything on a layer of its own, so the logo can be cut out of the ink and the paint and show what is behind.
    canvas.saveLayer(null, Paint());
    canvas.drawPath(_markSplash.path().transform(fit), Paint()..color = splash);
    final ink = Paint()..color = color;
    canvas.drawPath(_markBlot.path().transform(fit), ink);
    for (final (x, tip, width) in _markDripMarks) {
      canvas.drawPath(inkDripOffEdge(_markEdge, x, tip, width).transform(fit), ink);
    }
    canvas
      ..drawPath(_logoPath().transform(fit), Paint()..blendMode = BlendMode.clear)
      ..restore();
  }

  @override
  bool shouldRepaint(_LogoPainter old) => old.color != color || old.splash != splash;
}

/// The Inkmind logo cut out of a blot of ink with a splash of paint behind it, as on the loading screen's badge.
/// [height] is the height of the logo itself: the blot, the splash and the drips spill a little past the box.
class LogoMark extends StatelessWidget {
  const LogoMark({super.key, this.height = 32, this.color});

  final double height;

  /// The ink of the blot; the brand ink when null. The splash follows it ([AppGlyphIcon.splashFor]).
  final Color? color;

  /// How far the drips hang below the box, as a share of [height]: leave this much room for what sits right under.
  static const spillBelow = 0.3;

  @override
  Widget build(BuildContext context) {
    final ink = color ?? context.colors.textBrand;
    return SizedBox(
      width: height * logoWidth / logoHeight,
      height: height,
      child: CustomPaint(painter: _LogoPainter(ink, AppGlyphIcon.splashFor(ink))),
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

/// Full-screen loading state, after the opening video: the round badge cut out of a blot of ink ([InkBadge]), alive
/// while the app loads (the blot breathes, the splash behind it drifts, the ink drips), with the words and the
/// loading mark under it. When the device asks for less motion the badge stands still.
///
/// On a phone the badge has exactly the size and place the opening video ends on (the video fills the screen and ends
/// with the badge at [videoEndScale]), so the loader reads as the video going on. With [fromVideo] the words come in
/// once [entered] (the video has started to leave).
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

  /// The app is ready: the ink comes to rest on the app's spring (and the screen is about to fade).
  final bool settle;

  final bool fromVideo;
  final bool entered;

  /// The opening video's frame (assets/splash), and the badge's box in it (assets/splash/badge.svg's viewBox).
  static const videoSize = Size(720, 1560);
  static const badgeSize = Size(580, 610);

  /// The badge's size at the end of the opening video, relative to its full size in the video's frame.
  static const videoEndScale = 0.7;

  /// Where there is no video (a computer's window, 768 px and wider) the badge is at most this wide.
  static const badgeWidth = 220.0;

  /// How long the ink takes to come alive once the loader is in view.
  static const wake = Duration(milliseconds: 1200);

  @override
  State<AppLoader> createState() => _AppLoaderState();
}

class _AppLoaderState extends State<AppLoader> with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController.unbounded(vsync: this);

  /// When the loader came into view (clock seconds): at once, or when the video started to leave.
  double? _enteredAt;

  /// When the settle began (clock seconds) and how alive the ink was then.
  double? _settleAt;
  double _settleFrom = 0;
  double _life = 0;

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
      _settleFrom = _life;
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
          // The video fills the screen (cover) and ends with the badge at videoEndScale: the same pixels here.
          final cover = bounded
              ? math.max(box.maxWidth / AppLoader.videoSize.width, box.maxHeight / AppLoader.videoSize.height)
              : 390 / AppLoader.videoSize.width;
          final wide = box.hasBoundedWidth && box.maxWidth >= 768;
          final rest = wide ? AppLoader.badgeWidth / AppLoader.badgeSize.width : cover * AppLoader.videoEndScale;

          final badge = AnimatedBuilder(
            animation: _clock,
            builder: (context, _) {
              final t = _since;
              // The ink wakes from rest, so the first frame matches the video's last.
              var life = reduced ? 0.0 : Curves.easeInOut.transform((t * 1000 / AppLoader.wake.inMilliseconds).clamp(0, 1));
              final settleAt = _settleAt;
              if (settleAt != null) {
                life = _settleFrom * (1 - inkSpring(_clock.value - settleAt));
              } else {
                _life = life;
              }
              return InkBadge(
                scale: rest,
                time: t,
                life: life.clamp(0, 1),
                ink: c.textBrand,
                splash: AppGlyphIcon.splashFor(c.textBrand),
                ground: c.bgCanvas,
              );
            },
          );
          // From the badge's centre down to where the words start: past everything the ink can reach.
          final below = InkBadge.reachBelow * rest + Space.md;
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
              child: Column(mainAxisSize: MainAxisSize.min, children: [badge, SizedBox(height: below - InkBadge.box.height * rest / 2), texts]),
            );
          }
          // The badge keeps the screen's centre (where the video has it); the words sit under the longest drip.
          return Stack(
            children: [
              Center(child: badge),
              Positioned(
                left: Space.xl,
                right: Space.xl,
                top: box.maxHeight / 2 + below,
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

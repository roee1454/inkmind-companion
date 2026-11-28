import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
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
  _LogoPainter(this.color, {this.sweep, this.sweepColor, super.repaint});

  final Color color;

  /// 0 to 1 position of a light band moving across the mark, or null.
  final Animation<double>? sweep;
  final Color? sweepColor;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _logoPath().transform(_fit(size).storage);
    canvas.drawPath(path, Paint()..color = color);
    if (sweep != null && sweepColor != null) {
      final t = sweep!.value * 2 - 1; // -1 .. 1
      final shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [sweepColor!.withValues(alpha: 0), sweepColor!, sweepColor!.withValues(alpha: 0)],
        stops: const [0.3, 0.5, 0.7],
        transform: _Slide(t),
      ).createShader(Offset.zero & size);
      canvas.drawPath(path, Paint()..shader = shader);
    }
  }

  @override
  bool shouldRepaint(_LogoPainter old) => old.color != color || old.sweepColor != sweepColor;
}

class _Slide extends GradientTransform {
  const _Slide(this.t);

  final double t;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * t, bounds.height * t, 0);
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

/// Full-screen loading state: the mark with a light streak running over it.
class AppLoader extends StatefulWidget {
  const AppLoader({super.key, this.title = 'טוענים את הסטודיו', this.subtitle = 'זה ייקח רק רגע'});

  final String title;
  final String subtitle;

  @override
  State<AppLoader> createState() => _AppLoaderState();
}

class _AppLoaderState extends State<AppLoader> with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  /// The mark's size is also the one the native launch screens draw (android res/drawable, ios LaunchImage), so the
  /// hand-over from the system splash to this loader does not move it.
  static const double _markWidth = 160;
  static const double _markHeight = _markWidth * logoHeight / logoWidth;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final mark = SizedBox(
      width: _markWidth,
      height: _markHeight,
      child: CustomPaint(
        painter: _LogoPainter(c.borderDefault, sweep: _anim, sweepColor: c.borderFocus, repaint: _anim),
      ),
    );
    final texts = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.title, textAlign: TextAlign.center, style: AppText.titleMedium.copyWith(color: c.textPrimary)),
        const SizedBox(height: Space.xs),
        Text(widget.subtitle, textAlign: TextAlign.center, style: AppText.bodyMedium.copyWith(color: c.textSecondary)),
      ],
    );
    // Runs before any Scaffold exists (the splash route), so it brings its own Material: without one the page is
    // black and Text falls back to the yellow-underlined debug style.
    return Material(
      color: c.bgCanvas,
      child: LayoutBuilder(
        builder: (context, box) {
          if (!box.hasBoundedHeight) {
            return Padding(
              padding: const EdgeInsets.all(Space.xl),
              child: Column(mainAxisSize: MainAxisSize.min, children: [mark, const SizedBox(height: Space.xl), texts]),
            );
          }
          // The mark stays on the screen's centre, like the native launch screen; the text hangs below it.
          return Stack(
            children: [
              Center(child: mark),
              Positioned(
                left: Space.xl,
                right: Space.xl,
                top: box.maxHeight / 2 + _markHeight / 2 + Space.xl,
                child: texts,
              ),
            ],
          );
        },
      ),
    );
  }
}

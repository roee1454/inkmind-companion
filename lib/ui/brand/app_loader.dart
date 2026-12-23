import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../app_glyph.dart';
import '../motion/ink_check.dart' show inkSpring;
import '../motion/ink_live.dart';
import '../motion/ink_squiggle.dart';
import 'ink_badge.dart';
import 'ink_landing.dart';
import 'logo_mark.dart';

/// Full-screen loading state, after the opening video: the round badge cut out of a blot of ink ([InkBadge]), alive
/// while the app loads (the blot breathes, the splash behind it drifts, the ink drips), with the words and the
/// loading mark under it. With less motion asked for the badge stands still.
///
/// It follows [DisplayLook.signIn]. In the looks that flow the drips let real drops fall; in the lively one the drops
/// collect in a pool at the foot of the screen ([InkPool]). Without ink it is the mark with a light running over it.
///
/// On a phone the badge has exactly the size and place the opening video ends on (the video fills the screen and ends
/// with the badge at [videoEndScale]), so the loader reads as the video going on. With [fromVideo] the words come in
/// once [entered] (the video has started to leave). A computer has a video of its own shape, with the same end.
/// There the badge can go home at the end ([flyTo]): it flies to the logo at the head of the navigation and turns into it.
class AppLoader extends StatefulWidget {
  const AppLoader({
    super.key,
    this.title = 'טוענים את הסטודיו',
    this.subtitle,
    this.settle = false,
    this.fromVideo = false,
    this.entered = true,
    this.pool,
    this.flyTo,
    this.onLanded,
  });

  final String title;
  final String? subtitle;

  /// The app is ready: the ink comes to rest on the app's spring (and the screen is about to fade).
  final bool settle;

  final bool fromVideo;
  final bool entered;

  /// Where the drops of the lively look collect, painted by whoever gave it; one of its own when null.
  final InkPool? pool;

  /// Where the badge flies to once this is set, in this screen's coordinates: the box of the logo. The rest of the screen
  /// goes on the way, and [onLanded] is called when it is there.
  final Rect? flyTo;
  final VoidCallback? onLanded;

  /// The opening video's frame (assets/splash), and the badge's box in it (assets/splash/badge.svg's viewBox).
  static const videoSize = Size(720, 1560);
  static const badgeSize = Size(580, 610);

  /// The badge's size at the end of the opening video, relative to its full size in the video's frame.
  static const videoEndScale = 0.7;

  /// The same for the video a computer's window gets.
  static const wideVideoSize = Size(1600, 1000);
  static const wideEndScale = 0.575;

  /// How long the badge flies ([flyTo]), in seconds.
  static const flight = 0.85;

  /// Where there is no video (a tablet, 768 px and wider) the badge is this wide.
  static const badgeWidth = 220.0;

  /// How long the ink takes to come alive once the loader is in view.
  static const wake = Duration(milliseconds: 1200);

  @override
  State<AppLoader> createState() => _AppLoaderState();
}

/// The loading screen as a page of the app, while the app finds out where to go. As long as one is [shown], the loading
/// screen of the opening stays over it.
class AppLoadingPage extends StatefulWidget {
  const AppLoadingPage({super.key, this.title});

  final String? title;

  static int _shown = 0;
  static bool get shown => _shown > 0;

  @override
  State<AppLoadingPage> createState() => _AppLoadingPageState();
}

class _AppLoadingPageState extends State<AppLoadingPage> {
  @override
  void initState() {
    super.initState();
    AppLoadingPage._shown++;
  }

  @override
  void dispose() {
    AppLoadingPage._shown--;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TickerMode(
    enabled: !AppLoaderCover.of(context),
    child: SignInMotion(child: widget.title == null ? const AppLoader() : AppLoader(title: widget.title!)),
  );
}

/// Says that the loading screen of the opening covers everything in [child] until the app has loaded. A second one under
/// it stands still then: the two would cost twice as much, and only one is seen.
class AppLoaderCover extends InheritedWidget {
  const AppLoaderCover({super.key, required this.covered, required super.child});

  final bool covered;

  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppLoaderCover>()?.covered ?? false;

  @override
  bool updateShouldNotify(AppLoaderCover old) => old.covered != covered;
}

class _AppLoaderState extends State<AppLoader> with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController.unbounded(vsync: this);

  /// When the loader came into view (clock seconds): at once, or when the video started to leave.
  double? _enteredAt;

  /// When the settle began (clock seconds) and how alive the ink was then.
  double? _settleAt;
  double _settleFrom = 0;
  double _life = 0;

  /// When the badge took off (clock seconds).
  double? _flyAt;
  bool _landed = false;
  double get _flown => _flyAt == null ? 0 : math.max(0, _clock.value - _flyAt!);

  _FallingInk? _falling;
  double _stepped = 0;

  @override
  void initState() {
    super.initState();
    _clock.addListener(_step);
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
      _falling?.rest();
    } else if (!widget.settle) {
      _settleAt = null;
    }
    if (widget.flyTo != null && _flyAt == null) _flyAt = _clock.value;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final look = DisplayScope.of(context).signIn;
    final falls = look.flows && !(MediaQuery.maybeDisableAnimationsOf(context) ?? false), wide = AppMotion.isWide(context);
    if (!falls) {
      _falling = null;
    } else if (_falling?.lively != (look == InkLook.lively) || _falling?.wide != wide) {
      _falling = _FallingInk(lively: look == InkLook.lively, wide: wide, pool: widget.pool);
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  /// Seconds since the loader came into view; 0 while the video still covers it.
  double get _since => _enteredAt == null ? 0 : math.max(0, _clock.value - _enteredAt!);

  void _step() {
    final now = _since, falling = _falling;
    var left = math.min(now - _stepped, 0.1);
    _stepped = now;
    for (; falling != null && left > 0; left -= 1 / 60) {
      falling.step(math.min(left, 1 / 60));
    }
    if (!_landed && _flown >= AppLoader.flight) {
      _landed = true;
      widget.onLanded?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // Runs before any Scaffold exists (the splash route), so it brings its own Material: without one the page is
    // black and Text falls back to the yellow-underlined debug style.
    if (!DisplayScope.of(context).signIn.hasInk) {
      return Material(color: c.bgCanvas, child: _PlainLoader(title: widget.title, subtitle: widget.subtitle ?? 'זה ייקח רק רגע'));
    }
    return Material(
      type: MaterialType.transparency,
      child: AnimatedBuilder(
        animation: _clock,
        // The app shows under the badge once it is on its way.
        builder: (_, child) => ColoredBox(color: c.bgCanvas.withValues(alpha: 1 - _uncovered), child: child),
        child: LayoutBuilder(builder: _inked),
      ),
    );
  }

  double get _uncovered => inkSmooth(inkSegment(_flown, 0.12, 0.5));

  Widget _words({required Color ink, required Color secondary, Color? mark}) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(widget.title, textAlign: TextAlign.center, style: AppText.titleMedium.copyWith(color: ink)),
      if (widget.subtitle != null) ...[
        const SizedBox(height: Space.xs),
        Text(widget.subtitle!, textAlign: TextAlign.center, style: AppText.bodyMedium.copyWith(color: secondary)),
      ],
      const SizedBox(height: Space.md),
      InkSquiggle(width: 54, inked: true, color: mark),
    ],
  );

  /// The room the words and the loading mark need at the foot of a low window.
  static const _wordsHeight = 84.0;

  Widget _inked(BuildContext context, BoxConstraints box) {
    final c = context.colors;
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final bounded = box.hasBoundedHeight && box.hasBoundedWidth;
    // The video fills the screen (cover) and ends with the badge at videoEndScale: the same pixels here.
    final cover = bounded
        ? math.max(box.maxWidth / AppLoader.videoSize.width, box.maxHeight / AppLoader.videoSize.height)
        : 390 / AppLoader.videoSize.width;
    final width = box.hasBoundedWidth ? box.maxWidth : 0;
    final rest = width >= Breakpoints.desktop && bounded
        ? math.max(box.maxWidth / AppLoader.wideVideoSize.width, box.maxHeight / AppLoader.wideVideoSize.height) * AppLoader.wideEndScale
        : width >= 768
        ? AppLoader.badgeWidth / AppLoader.badgeSize.width
        : cover * AppLoader.videoEndScale;
    final falling = bounded ? (_falling?..measure(box.biggest, rest)) : null;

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
          drips: falling?.drips,
          spread: 1 - inkSegment(_flown, 0, AppLoader.flight * 0.35),
        );
      },
    );
    // From the badge's centre down to where the words start: past everything the ink can reach.
    final below = InkBadge.reachBelow * rest + Space.md;
    final words = AnimatedBuilder(
      animation: _clock,
      builder: (context, child) => Opacity(
        opacity: (widget.fromVideo ? ((_since - 0.45) / 0.3).clamp(0.0, 1.0) : 1.0) * (1 - inkSegment(_flown, 0, 0.2)),
        child: child,
      ),
      child: _words(ink: c.textPrimary, secondary: c.textSecondary),
    );
    if (!box.hasBoundedHeight) {
      return Padding(
        padding: const EdgeInsets.all(Space.xl),
        child: Column(mainAxisSize: MainAxisSize.min, children: [badge, SizedBox(height: below - InkBadge.box.height * rest / 2), words]),
      );
    }
    // The badge keeps the screen's centre (where the video has it); the words sit under the longest drip.
    final top = width >= Breakpoints.desktop ? math.min(box.maxHeight / 2 + below, box.maxHeight - _wordsHeight) : box.maxHeight / 2 + below;
    return Stack(
      children: [
        Center(child: _Flight(clock: _clock, flown: () => _flown, from: box.biggest, scale: rest, to: widget.flyTo, child: badge)),
        Positioned(left: Space.xl, right: Space.xl, top: top, child: words),
        if (falling != null) ...[
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _FallingPainter(falling, _clock, ink: c.textBrand, splash: AppGlyphIcon.splashFor(c.textBrand))),
            ),
          ),
          // Where wet ink passes over the words they turn light, so they can always be read.
          AnimatedBuilder(
            animation: _clock,
            builder: (context, child) => falling.over(top) ? child! : const SizedBox.shrink(),
            child: Positioned.fill(
              child: ExcludeSemantics(
                child: ClipPath(
                  clipper: _FallingClipper(falling, _clock),
                  child: Stack(
                    children: [
                      Positioned(
                        left: Space.xl,
                        right: Space.xl,
                        top: top,
                        child: _words(ink: c.textOnPrimary, secondary: c.textOnPrimary, mark: c.textOnPrimary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// The badge on its way from the middle of the screen to the logo's box ([to]), in a low arc; there it is the logo. It
/// stands still as long as there is nowhere to go.
class _Flight extends StatelessWidget {
  const _Flight({required this.clock, required this.flown, required this.from, required this.scale, required this.to, required this.child});

  final Listenable clock;
  final ValueGetter<double> flown;

  /// The screen it flies over, and the badge's size in the middle of it.
  final Size from;
  final double scale;
  final Rect? to;
  final Widget child;

  /// How wide the badge's blot is, in its own units, and the logo's beside its box.
  static const _blot = 644.0;
  static const _logoBlot = 1.21;

  @override
  Widget build(BuildContext context) {
    final to = this.to, end = to == null ? 1.0 : to.height * _logoBlot / (_blot * scale);
    final way = to == null ? Offset.zero : to.center - from.center(Offset.zero);
    return AnimatedBuilder(
      animation: clock,
      child: child,
      builder: (_, child) {
        final u = inkSegment(flown(), 0.05, AppLoader.flight), across = inkEaseInOut(u);
        final up = math.pow(inkSmooth(u), 2).toDouble(), size = inkLerp(1, end, across), turned = inkSmooth(inkSegment(u, 0.62, 0.96));
        return Transform.translate(
          offset: Offset(way.dx * across, way.dy * up),
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Opacity(
                opacity: 1 - turned,
                child: Transform.scale(scale: size, child: child),
              ),
              if (to != null && turned > 0)
                Opacity(
                  opacity: turned,
                  child: Transform.scale(scale: size / end, child: LogoMark(height: to.height)),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// The drops that fall off the badge while the app loads.
class _FallingInk {
  _FallingInk({required this.lively, required this.wide, InkPool? pool}) : drips = InkBadge.livingDrips(lively: lively), _given = pool;

  final bool lively;

  /// In a computer's window the drops only splash on its lower edge, unless they were given a pool: the ink does not
  /// run home from there.
  final bool wide;
  final List<InkRunner> drips;
  final InkPool? _given;
  final InkDrops drops = InkDrops(gravity: 1450);

  /// The pool nobody else paints.
  late final InkPool? own = lively && !wide && _given == null ? InkPool() : null;
  InkPool? get _pool => lively ? _given ?? own : null;

  Size _size = Size.zero;
  double _scale = 1;
  double _time = 0;

  /// The first drops of the lively look come one after the other, so the pool is there when the app is.
  static const _first = [(0.05, 2), (0.35, 0), (0.65, 1), (0.92, 3)];

  void measure(Size size, double scale) {
    _size = size;
    _scale = scale;
    _pool?.size = size;
  }

  void rest() {
    for (final d in drips) {
      d
        ..every = null
        ..withdraw();
    }
  }

  void step(double dt) {
    if (_size.isEmpty) return;
    final pool = _pool, was = _time;
    _time += dt;
    if (lively) {
      for (final (at, i) in _first) {
        if (was < at && _time >= at && drips[i].every != null) drips[i].feed(seconds: 0.34);
      }
    }
    for (final (i, d) in drips.indexed) {
      d.step(dt, (below, radius) {
        final at = _size.center(Offset.zero) + (Offset(d.x, InkBadge.dripBase(i) + below) - InkBadge.centre) * _scale;
        drops.add(InkFlight(at.dx, at.dy, radius * _scale * 1.08, tail: 1.5, floor: pool?.top ?? (wide ? (_) => _size.height : null), onLand: _land));
      });
    }
    drops.step(dt);
    // A pool that was given is moved on by its owner, also when this screen is gone.
    own?.step(dt);
  }

  void _land(InkFlight drop, double floor) {
    final pool = _pool;
    if (pool == null) {
      drops.splat(drop.x, floor, drop.radius);
      if (lively) drops.spray(drop.x, floor - 2, drop.radius, 3);
      return;
    }
    pool.catchDrop(drop.x, drop.radius);
    drops.spray(drop.x, floor - 2, drop.radius, 4, floor: pool.top, onLand: (d, _) => pool.ripple(d.x));
  }

  /// Whether a drop is passing the words, which start at [top].
  bool over(double top) => drops.flights.any((d) => !d.tiny && d.y + d.radius > top - 8 && d.y - d.radius * 3 < top + 80);
}

class _FallingPainter extends CustomPainter {
  _FallingPainter(this.falling, Listenable clock, {required this.ink, required this.splash}) : super(repaint: clock);

  final _FallingInk falling;
  final Color ink;
  final Color splash;

  @override
  void paint(Canvas canvas, Size size) {
    falling.drops.paint(canvas, ink);
    falling.own?.paint(canvas, ink: ink, splash: splash);
  }

  @override
  bool shouldRepaint(_FallingPainter old) => true;
}

class _FallingClipper extends CustomClipper<Path> {
  _FallingClipper(this.falling, Listenable clock) : super(reclip: clock);

  final _FallingInk falling;

  @override
  Path getClip(Size size) {
    final path = Path();
    for (final d in falling.drops.flights) {
      path.addPath(d.path, Offset.zero);
    }
    return path;
  }

  @override
  bool shouldReclip(_FallingClipper old) => true;
}

/// The loading screen from before the ink: the mark with a streak of light running over it.
class _PlainLoader extends StatefulWidget {
  const _PlainLoader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  State<_PlainLoader> createState() => _PlainLoaderState();
}

class _PlainLoaderState extends State<_PlainLoader> with SingleTickerProviderStateMixin {
  late final _light = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  /// The size the native launch screens draw the mark in, so the hand-over does not move it.
  static const _markWidth = 160.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _light.value = 0;
    } else if (!_light.isAnimating) {
      _light.repeat();
    }
  }

  @override
  void dispose() {
    _light.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final size = LogoMark.sizeFor(1) * (_markWidth / LogoMark.sizeFor(1).width);
    final mark = CustomPaint(size: size, painter: _LightPainter(_light, mark: c.borderDefault, light: c.borderFocus));
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.title, textAlign: TextAlign.center, style: AppText.titleMedium.copyWith(color: c.textPrimary)),
        const SizedBox(height: Space.xs),
        Text(widget.subtitle, textAlign: TextAlign.center, style: AppText.bodyMedium.copyWith(color: c.textSecondary)),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) {
        if (!box.hasBoundedHeight) {
          return Padding(
            padding: const EdgeInsets.all(Space.xl),
            child: Column(mainAxisSize: MainAxisSize.min, children: [mark, const SizedBox(height: Space.xl), words]),
          );
        }
        // The mark stays on the screen's centre; the words hang below it.
        return Stack(
          children: [
            Center(child: mark),
            Positioned(left: Space.xl, right: Space.xl, top: box.maxHeight / 2 + size.height / 2 + Space.xl, child: words),
          ],
        );
      },
    );
  }
}

class _LightPainter extends CustomPainter {
  _LightPainter(this.run, {required this.mark, required this.light}) : super(repaint: run);

  final Animation<double> run;
  final Color mark;
  final Color light;

  @override
  void paint(Canvas canvas, Size size) {
    final streak = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [light.withValues(alpha: 0), light, light.withValues(alpha: 0)],
      stops: const [0.3, 0.5, 0.7],
      transform: _Slide(run.value * 2 - 1),
    );
    paintLogoMark(canvas, Offset.zero & size, color: mark, light: streak.createShader(Offset.zero & size));
  }

  @override
  bool shouldRepaint(_LightPainter old) => old.mark != mark || old.light != light;
}

class _Slide extends GradientTransform {
  const _Slide(this.by);

  final double by;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * by, bounds.height * by, 0);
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

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../ui/ui.dart';
import 'opening_animation.dart';

/// The loading screen's moment after the opening video, every launch: the badge stays exactly where and as big as the
/// video left it, the words come in, its ink comes alive for a beat, comes to rest on the app's spring,
/// and the screen fades into the app. If the app is still loading by then, the splash page under it
/// shows the same loader, so nothing jumps.
///
/// It follows [DisplayLook.signIn]. In the looks that flow it stays until the app has loaded, because its drops are in
/// the air; in the lively one the drops collect at the foot of the screen, and that ink runs into the navigation
/// ([InkLanding]). On a computer the badge itself goes home instead: it flies to the head of the side navigation, and
/// the ink runs down from there ([InkVessel]). Without ink there is no such moment: the video fades into the app. When the whole app stands still
/// the badge shows briefly.
class LaunchLoader extends StatefulWidget {
  const LaunchLoader({super.key, required this.child, this.videoDone, this.loading, this.target = navigationPlace, this.onGone});

  final Widget child;

  /// When the opening video starts to leave; the app's own by default. The rest is for showing it again on the display
  /// page: whether what comes after it is still loading, where the ink runs to, and its end.
  final ValueListenable<bool>? videoDone;
  final ValueGetter<bool>? loading;
  final InkTarget? Function(RenderBox space) target;
  final VoidCallback? onGone;

  /// How long the ink is alive after the video, how long it takes to come to rest, and the fade.
  static const hold = Duration(milliseconds: 1300);
  static const lock = Duration(milliseconds: 380);
  static const fade = Duration(milliseconds: 320);

  /// The lively look takes its time, so a few drops can fall; standing still there is little to see.
  static const livelyHold = Duration(milliseconds: 2100);
  static const calmHold = Duration(milliseconds: 600);

  /// How long the badge gathers itself before it flies.
  static const gather = Duration(milliseconds: 160);

  /// How long the pool fills up before it runs to the navigation.
  static const flood = Duration(milliseconds: 260);

  /// Nothing may keep the app covered for ever (the web page's own cap is 20 s).
  static const cap = Duration(seconds: 21);

  @override
  State<LaunchLoader> createState() => _LaunchLoaderState();
}

enum _Phase { waiting, holding, settling, flying, fading, gone }

class _LaunchLoaderState extends State<LaunchLoader> with SingleTickerProviderStateMixin {
  _Phase _phase = _Phase.waiting;
  final List<Timer> _timers = [];
  Timer? _poll;

  /// The look it started with: a change while it runs is for the next time.
  DisplayLook? _look;
  bool get _calm => _look!.signInCalm;
  bool get _pours => _look!.signIn == InkLook.lively && !_calm;

  /// The badge flies home, on a computer with the ink navigation; nothing collects at the foot of the screen then.
  bool _flies = false;
  Rect? _flyTo;
  InkVessel? _vessel;

  late final _clock = InkClock(this, _step);
  InkPool? _pool;
  InkLanding? _landing;
  final _space = GlobalKey();

  ValueListenable<bool> get _video => widget.videoDone ?? OpeningAnimation.videoDone;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_look != null) return;
    final look = _look = DisplayScope.of(context);
    if (!look.signIn.hasInk) {
      _phase = _Phase.gone;
      if (widget.onGone != null) _video.addListener(_plainGone);
      return;
    }
    _flies = _pours && AppMotion.isWide(context) && look.navigation == NavLook.ink;
    if (_pours && !_flies) {
      _pool = InkPool();
      _clock.wake();
    }
    _video.addListener(_onVideo);
    _timers.add(Timer(LaunchLoader.cap, _give));
    _onVideo();
  }

  void _plainGone() {
    if (_video.value) widget.onGone?.call();
  }

  void _onVideo() {
    if (!_video.value || _phase != _Phase.waiting) return;
    if (_calm) {
      _go(_Phase.holding);
      _timers.add(Timer(LaunchLoader.calmHold, () => _go(_Phase.fading)));
      return;
    }
    _go(_Phase.holding);
    if (!_look!.signIn.flows) {
      _timers
        ..add(Timer(LaunchLoader.hold, () => _go(_Phase.settling)))
        ..add(Timer(LaunchLoader.hold + LaunchLoader.lock, () => _go(_Phase.fading)));
      return;
    }
    _timers.add(Timer(_pours ? LaunchLoader.livelyHold : LaunchLoader.hold, _whenLoaded));
  }

  void _whenLoaded() {
    if (!mounted || _phase != _Phase.holding) return;
    if (widget.loading?.call() ?? AppLoadingPage.shown) {
      _poll ??= Timer.periodic(const Duration(milliseconds: 80), (_) => _whenLoaded());
      return;
    }
    _poll?.cancel();
    _go(_Phase.settling);
    if (_flies) {
      _timers.add(Timer(LaunchLoader.gather, _fly));
      return;
    }
    if (!_pours) {
      _timers.add(
        Timer(LaunchLoader.lock, () {
          if (!mounted) return;
          if (_look!.signIn.flows) _place()?.vessel?.rise();
          _go(_Phase.fading);
        }),
      );
      return;
    }
    _pool!.flood();
    _timers.add(
      Timer(LaunchLoader.flood, () {
        if (!mounted) return;
        final space = _space.currentContext?.findRenderObject();
        if (space is RenderBox && space.hasSize) {
          final target = _place();
          // A pool has no way into a navigation that stands on end: it drains away.
          _landing = InkLanding.pool(_pool!, screen: space.size, target: target?.vessel == null ? target : null);
          _clock.wake();
        }
        _go(_Phase.fading);
      }),
    );
  }

  InkTarget? _place() {
    final space = _space.currentContext?.findRenderObject();
    return space is RenderBox && space.hasSize ? widget.target(space) : null;
  }

  /// The badge goes home; where there is no navigation (someone has to sign in first) the screen only fades.
  void _fly() {
    if (!mounted) return;
    final vessel = _place()?.vessel;
    if (vessel == null) return _go(_Phase.fading);
    _vessel = vessel..hold();
    _flyTo = vessel.logoIn(_space.currentContext!.findRenderObject()! as RenderBox);
    _go(_Phase.flying);
  }

  void _landedHome() {
    // Told in the middle of a frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => _arrive());
  }

  void _arrive() {
    _vessel?.runDown();
    _vessel = null;
    _go(_Phase.gone);
  }

  bool _step(double dt) {
    final landing = _landing;
    if (landing == null) {
      _pool?.step(dt);
      return _pool != null;
    }
    if (landing.step(dt)) return true;
    _landing = null;
    _pool = null;
    WidgetsBinding.instance.addPostFrameCallback((_) => _finish());
    return false;
  }

  /// The app took too long: whatever is on the screen goes.
  void _give() {
    _landing = null;
    _pool = null;
    _clock.stop();
    _arrive();
  }

  void _go(_Phase p) {
    if (!mounted || p.index <= _phase.index) return;
    if (p == _Phase.gone) _cancel();
    setState(() => _phase = p);
    if (p == _Phase.gone && _pool == null) widget.onGone?.call();
  }

  /// The ink has landed.
  void _finish() {
    if (!mounted) return;
    setState(() {});
    if (_phase == _Phase.gone) widget.onGone?.call();
  }

  void _cancel() {
    _poll?.cancel();
    for (final t in _timers) {
      t.cancel();
    }
  }

  @override
  void dispose() {
    _video
      ..removeListener(_onVideo)
      ..removeListener(_plainGone);
    _cancel();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pool = _pool;
    // The same place in the tree in every phase, so the app under it is never built again.
    final c = context.colors;
    return Stack(
      key: _space,
      fit: StackFit.expand,
      children: [
        // In the looks that flow this one stays until the app has loaded, so the app's own loader is never seen.
        AppLoaderCover(covered: _phase.index < _Phase.settling.index && _look!.signIn.flows, child: widget.child),
        if (_phase != _Phase.gone)
          Positioned.fill(
            child: AnimatedOpacity(
              opacity: _phase == _Phase.fading ? 0 : 1,
              duration: LaunchLoader.fade,
              curve: Curves.easeOut,
              onEnd: () => _go(_Phase.gone),
              child: SignInMotion(
                child: AppLoader(
                  fromVideo: true,
                  entered: _phase.index >= _Phase.holding.index,
                  settle: _phase.index >= _Phase.settling.index,
                  pool: pool,
                  flyTo: _flyTo,
                  onLanded: _landedHome,
                ),
              ),
            ),
          ),
        if (pool != null)
          Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: ClipRect(
                  child: CustomPaint(
                    painter: InkArrivalPainter(
                      repaint: _clock,
                      pool: pool,
                      landing: () => _landing,
                      ink: c.textBrand,
                      splash: AppGlyphIcon.splashFor(c.textBrand),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

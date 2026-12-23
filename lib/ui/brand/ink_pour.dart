import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../app_glyph.dart';
import '../motion/ink_live.dart';
import 'ink_curtain.dart';
import 'ink_landing.dart';
import 'ink_wipe.dart';
import 'living_curtain.dart';

/// Mixes the ink of a page into the ink of the components. In the dark theme they are far apart (a deep navy, almost
/// white), so the way goes through a blue.
Color inkTurning(Color from, Color to, double t) {
  if (from == to) return to;
  const between = Color(0xFF3E86D8);
  return t < 0.5 ? Color.lerp(from, between, t * 2)! : Color.lerp(between, to, t * 2 - 1)!;
}

/// Lets the ink of a sign-in page pour over the screen and run into the navigation of the page that comes after it.
///
/// The page with the ink offers its [LivingCurtain] ([InkPourState.offer]). When that page is about to be replaced,
/// call [InkPourState.pour]: the last picture of it stays up, the ink runs down over it, and by the time the screen is
/// covered the next page is there. When it is not ([ready]) the ink waits for it, but not for long: after [patience] it
/// drains away and shows whatever is there, a loading screen for one. On a computer it does not run into the navigation
/// but is wiped aside into it ([InkWipe]).
///
/// The quiet way for a computer is [InkPourState.lift]: the page fades, the ink that hung over it goes up and out of the
/// window, and the navigation comes up.
class InkPour extends StatefulWidget {
  const InkPour({super.key, required this.child, required this.target, this.ready, this.onCovered, this.onDone});

  /// Everything that is on the screen, the page before and the page after.
  final Widget child;

  /// Where the ink runs to on the new page, in [RenderBox]'s coordinates; asked once the screen is covered.
  final InkTarget? Function(RenderBox space) target;

  /// Whether the page the ink runs into is there; always, by default.
  final ValueGetter<bool>? ready;
  final VoidCallback? onCovered;
  final VoidCallback? onDone;

  static InkPourState? maybeOf(BuildContext context) => context.getInheritedWidgetOfExactType<_PourScope>()?.pour;

  /// The ink covers the screen after this many seconds.
  static const covered = 0.74;

  /// How long it keeps the screen covered for a page that is still loading, in seconds.
  static const patience = 1.4;

  /// The quiet way: when the page is gone and the next one may show, and when the ink is out of the window, in seconds.
  static const _uncovers = 0.22;
  static const _lifted = 0.95;

  @override
  State<InkPour> createState() => InkPourState();
}

class InkPourState extends State<InkPour> with SingleTickerProviderStateMixin {
  late final _clock = InkClock(this, _step);
  final _page = GlobalKey();
  LivingCurtain? _offered;
  RenderBox? Function()? _offeredGround;

  LivingCurtain? _curtain;
  Offset _at = Offset.zero;
  Size _ground = Size.zero;
  ui.Image? _picture;
  double _since = 0;
  InkArrival? _landing;

  /// The quiet way: how long it has been on, without the wait for the next page. Null in the other one.
  double? _lift;
  double get _pictureLeft => _lift == null ? 1 : 1 - inkSegment(_lift!, 0, InkPour._uncovers);
  double get _coverLeft => _lift == null ? 0 : 1 - inkSmooth(inkSegment(_lift!, InkPour._uncovers, 0.62));

  /// A page with living ink is on the screen; [ground] finds the box it is painted on.
  void offer(LivingCurtain curtain, RenderBox? Function() ground) {
    _offered = curtain;
    _offeredGround = ground;
  }

  void withdraw(LivingCurtain curtain) {
    if (_offered != curtain) return;
    _offered = null;
    _offeredGround = null;
  }

  bool get running => _curtain != null || _landing != null;

  /// Starts to pour, over the page as it was last painted. False when there is no ink to pour: the pages then change as
  /// they do anywhere.
  bool pour() {
    if (!_take()) return false;
    _curtain!.gather();
    return true;
  }

  /// The same change of pages without a flood.
  bool lift() {
    if (!_take()) return false;
    _lift = 0;
    return true;
  }

  bool _take() {
    final curtain = _offered, ground = _offeredGround?.call(), page = _page.currentContext?.findRenderObject();
    if (running || curtain == null || ground == null || !ground.hasSize || page is! RenderRepaintBoundary || !page.hasSize) return false;
    var painted = true;
    assert(() {
      painted = !page.debugNeedsPaint;
      return true;
    }());
    if (!painted || page.size.isEmpty) return false;
    try {
      _picture = page.toImageSync(pixelRatio: math.min(MediaQuery.devicePixelRatioOf(context), 3));
    } catch (_) {
      return false;
    }
    _at = ground.localToGlobal(Offset.zero, ancestor: page);
    _ground = ground.size;
    _since = 0;
    _lift = null;
    setState(() => _curtain = curtain);
    _clock.wake();
    return true;
  }

  bool _step(double dt) {
    _since += dt;
    final curtain = _curtain, landing = _landing;
    if (curtain != null) {
      curtain.step(dt);
      if (_lift != null) return _lifting(dt);
      if (_since < InkPour.covered) return true;
      if (_since < InkPour.covered + InkPour.patience && !(widget.ready?.call() ?? true)) return true;
      final page = _page.currentContext!.findRenderObject()! as RenderBox;
      setState(() {
        _curtain = null;
        _drop();
        final target = widget.target(page);
        _landing = target?.vessel == null ? InkLanding.whole(screen: page.size, target: target) : InkWipe(screen: page.size, target: target!);
      });
      widget.onCovered?.call();
      return true;
    }
    if (landing == null) return false;
    if (landing.step(dt)) return true;
    setState(() => _landing = null);
    widget.onDone?.call();
    return false;
  }

  bool _lifting(double dt) {
    final was = _lift!;
    if (was + dt >= InkPour._uncovers && was < InkPour._uncovers) {
      // The page is gone; the next one has to be there before it shows.
      if (_since < InkPour._uncovers + InkPour.patience && !(widget.ready?.call() ?? true)) {
        _lift = InkPour._uncovers - 0.0001;
        return true;
      }
      widget.target(_page.currentContext!.findRenderObject()! as RenderBox)?.vessel?.rise();
      setState(_drop);
      widget.onCovered?.call();
    }
    _lift = was + dt;
    if (_lift! < InkPour._lifted) return true;
    setState(() {
      _curtain = null;
      _lift = null;
    });
    widget.onDone?.call();
    return false;
  }

  void _drop() {
    _picture?.dispose();
    _picture = null;
  }

  @override
  void dispose() {
    _drop();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final picture = _picture, c = context.colors;
    return _PourScope(
      pour: this,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          RepaintBoundary(key: _page, child: widget.child),
          if (_lift != null)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _clock,
                  builder: (_, _) => ColoredBox(color: c.bgCanvas.withValues(alpha: _coverLeft)),
                ),
              ),
            ),
          if (picture != null)
            // The page is gone: nothing on it can be touched any more, and nothing under it yet.
            Positioned.fill(child: AbsorbPointer(
                child: AnimatedBuilder(
                  animation: _clock,
                  builder: (_, child) => Opacity(opacity: _pictureLeft, child: child),
                  child: RawImage(image: picture, fit: BoxFit.fill),
                ),
              ),
            ),
          if (running)
            Positioned.fill(
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: ClipRect(
                    child: CustomPaint(
                      painter: _PourPainter(this, curtain: inkCurtainColors(context), ink: c.textBrand, splash: AppGlyphIcon.splashFor(c.textBrand)),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PourPainter extends CustomPainter {
  _PourPainter(this.state, {required this.curtain, required this.ink, required this.splash}) : super(repaint: state._clock);

  final InkPourState state;
  final ({Color ink, Color splash, Color logo}) curtain;

  /// The ink of the navigation it runs into.
  final Color ink;
  final Color splash;

  @override
  void paint(Canvas canvas, Size size) {
    final pouring = state._curtain;
    if (pouring != null) {
      canvas
        ..save()
        ..translate(state._at.dx, state._at.dy);
      if (state._lift case final lift?) {
        final up = inkSegment(lift, 0.1, InkPour._lifted);
        canvas.translate(0, -(state._ground.height + 60) * up * up * (3 - 2 * up));
      }
      pouring.paint(
        canvas,
        Size(state._ground.width, size.height - state._at.dy),
        (ink: curtain.ink, splash: curtain.splash, logo: curtain.logo, logoSplash: AppGlyphIcon.splashFor(curtain.logo)),
        pour: state._lift != null ? 0 : inkEaseInOut(inkSegment(state._since, 0.02, 0.8)),
      );
      canvas.restore();
      return;
    }
    final landing = state._landing;
    if (landing == null) return;
    final turned = landing.turned;
    landing.paint(canvas, ink: inkTurning(curtain.ink, ink, turned), splash: Color.lerp(curtain.splash, splash, turned)!);
  }

  @override
  bool shouldRepaint(_PourPainter old) => true;
}

class _PourScope extends InheritedWidget {
  const _PourScope({required this.pour, required super.child});

  final InkPourState pour;

  @override
  bool updateShouldNotify(_PourScope old) => false;
}

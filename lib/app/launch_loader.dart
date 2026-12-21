import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../ui/ui.dart';
import 'opening_animation.dart';

/// The loading screen's moment after the opening video, every launch: the badge starts where the video left it and
/// springs down to its own size, the words come in, its colour plate drifts for a beat, locks back into register on
/// the app's spring, and the screen fades into the app. If the app is still loading by then, the splash page under it
/// shows the same loader, so nothing jumps.
class LaunchLoader extends StatefulWidget {
  const LaunchLoader({super.key, required this.child});

  final Widget child;

  /// How long the plate drifts after the video, how long it takes to lock, and the fade.
  static const hold = Duration(milliseconds: 1300);
  static const lock = Duration(milliseconds: 380);
  static const fade = Duration(milliseconds: 320);

  /// Nothing may keep the app covered for ever (the web page's own cap is 20 s).
  static const cap = Duration(seconds: 21);

  @override
  State<LaunchLoader> createState() => _LaunchLoaderState();
}

enum _Phase { waiting, holding, settling, fading, gone }

class _LaunchLoaderState extends State<LaunchLoader> {
  _Phase _phase = _Phase.waiting;
  final List<Timer> _timers = [];

  @override
  void initState() {
    super.initState();
    OpeningAnimation.videoDone.addListener(_onVideo);
    _timers.add(Timer(LaunchLoader.cap, () => _go(_Phase.gone)));
    _onVideo();
  }

  void _onVideo() {
    if (!OpeningAnimation.videoDone.value || _phase != _Phase.waiting) return;
    _go(_Phase.holding);
    _timers
      ..add(Timer(LaunchLoader.hold, () => _go(_Phase.settling)))
      ..add(Timer(LaunchLoader.hold + LaunchLoader.lock, () => _go(_Phase.fading)));
  }

  void _go(_Phase p) {
    if (!mounted || p.index <= _phase.index) return;
    if (p == _Phase.gone) {
      for (final t in _timers) {
        t.cancel();
      }
    }
    setState(() => _phase = p);
  }

  @override
  void dispose() {
    OpeningAnimation.videoDone.removeListener(_onVideo);
    for (final t in _timers) {
      t.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_phase == _Phase.gone) return widget.child;
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        Positioned.fill(
          child: AnimatedOpacity(
            opacity: _phase == _Phase.fading ? 0 : 1,
            duration: LaunchLoader.fade,
            curve: Curves.easeOut,
            onEnd: () => _go(_Phase.gone),
            child: AppLoader(
              fromVideo: true,
              entered: _phase.index >= _Phase.holding.index,
              settle: _phase.index >= _Phase.settling.index,
            ),
          ),
        ),
      ],
    );
  }
}

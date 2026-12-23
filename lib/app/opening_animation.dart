import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../theme/app_theme.dart';
import 'web_splash.dart';

/// Plays the brand opening animation (assets/splash, the day or night version) over the app when it starts, to the end,
/// even if the app is ready sooner, then fades out. The web app does the same in web/index.html, so this does nothing there.
/// Any failure (no player on this platform, a broken file) drops the overlay at once: the app never waits for it.
///
/// [DisplayLook.signIn] says which video it is, the one in ink or the one from before it; when the whole app stands
/// still there is none. The one in ink also comes in the shape of a computer's window.
class OpeningAnimation extends StatefulWidget {
  const OpeningAnimation({super.key, required this.child, this.preview});

  final Widget child;

  /// Set by the display page to show the opening again: this turns true when the video starts to leave, and the video
  /// plays here on the web too.
  final ValueNotifier<bool>? preview;

  /// True once the opening video starts to leave (or failed, or there is none): the loading screen under it
  /// ([LaunchLoader]) starts its moment then. On the web the page's own video sets it (web/index.html).
  static final ValueNotifier<bool> videoDone = ValueNotifier(false);

  @override
  State<OpeningAnimation> createState() => _OpeningAnimationState();
}

class _OpeningAnimationState extends State<OpeningAnimation> {
  static const _fade = Duration(milliseconds: 400);

  VideoPlayerController? _controller;
  Timer? _cap;
  bool _started = false;
  bool _fading = false;
  late bool _gone = kIsWeb && widget.preview == null;

  ValueNotifier<bool> get _done => widget.preview ?? OpeningAnimation.videoDone;

  // The videos open on the opposite colour (it is the ink that then runs down off the screen), so the overlay is that
  // colour until they run.
  static const _lightStart = Color(0xFF0B1220);
  static const _plainLightStart = Color(0xFF09111E);
  static const _darkStart = Color(0xFFF3F9FB);

  Timer? _webPoll;

  @override
  void initState() {
    super.initState();
    if (kIsWeb && widget.preview == null) {
      // The page plays the video; it raises a flag when its video starts to fade.
      void check() {
        if (webSplashDone()) {
          _webPoll?.cancel();
          _done.value = true;
        }
      }
      _webPoll = Timer.periodic(const Duration(milliseconds: 50), (_) => check());
      check();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started || _gone) return;
    _started = true;
    final look = DisplayScope.of(context);
    if (look.signInCalm) {
      _gone = true;
      // Not now: who listens may be in the middle of building.
      scheduleMicrotask(() => _done.value = true);
      return;
    }
    final dark = Theme.of(context).brightness == Brightness.dark;
    unawaited(_play(!look.signIn.hasInk ? 'entrance_plain' : AppMotion.isWide(context) ? 'entrance_wide' : 'entrance', dark));
  }

  Future<void> _play(String name, bool dark) async {
    final controller = VideoPlayerController.asset('assets/splash/${name}_${dark ? 'dark' : 'light'}.mp4');
    _controller = controller;
    // Nothing may keep the app covered for ever.
    _cap = Timer(const Duration(seconds: 20), _finish);
    try {
      // A browser only starts a film by itself when it has no sound.
      if (kIsWeb) await controller.setVolume(0);
      await controller.initialize();
      if (!mounted || _gone) return;
      controller.addListener(_onTick);
      await controller.play();
      if (mounted) setState(() {});
    } catch (_) {
      _drop();
    }
  }

  void _onTick() {
    final v = _controller?.value;
    if (v == null) return;
    if (v.hasError || (v.isInitialized && !v.isPlaying && v.position >= v.duration)) _finish();
  }

  void _finish() {
    if (!mounted || _fading || _gone) return;
    _done.value = true;
    setState(() => _fading = true);
  }

  void _drop() {
    _done.value = true;
    _cap?.cancel();
    _controller?.removeListener(_onTick);
    final controller = _controller;
    _controller = null;
    unawaited(controller?.dispose());
    if (mounted && !_gone) setState(() => _gone = true);
  }

  @override
  void dispose() {
    _webPoll?.cancel();
    _cap?.cancel();
    _controller?.removeListener(_onTick);
    unawaited(_controller?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ready = controller != null && controller.value.isInitialized;
    // The app stays in the same place in the tree when the overlay goes, so nothing in it starts over.
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (!_gone)
          Positioned.fill(
            child: AnimatedOpacity(
              opacity: _fading ? 0 : 1,
              duration: _fade,
              onEnd: () {
                if (_fading) _drop();
              },
              child: ColoredBox(
                color: dark
                    ? _darkStart
                    : DisplayScope.of(context).signIn.hasInk
                    ? _lightStart
                    : _plainLightStart,
                child: ready
                    ? SizedBox.expand(
                        child: FittedBox(
                          fit: BoxFit.cover,
                          clipBehavior: Clip.hardEdge,
                          child: SizedBox(
                            width: controller.value.size.width,
                            height: controller.value.size.height,
                            child: VideoPlayer(controller),
                          ),
                        ),
                      )
                    : null,
              ),
            ),
          ),
      ],
    );
  }
}

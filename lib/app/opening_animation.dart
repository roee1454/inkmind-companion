import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import 'web_splash.dart';

/// Plays the brand opening animation (assets/splash, the day or night version) over the app when it starts, to the end,
/// even if the app is ready sooner, then fades out. The web app does the same in web/index.html, so this does nothing there.
/// Any failure (no player on this platform, a broken file) drops the overlay at once: the app never waits for it.
class OpeningAnimation extends StatefulWidget {
  const OpeningAnimation({super.key, required this.child});

  final Widget child;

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
  bool _gone = kIsWeb;

  // The videos open on the opposite colour (it is the ink that then runs down off the screen), so the overlay is that
  // colour until they run.
  static const _lightStart = Color(0xFF0B1220);
  static const _darkStart = Color(0xFFF3F9FB);

  Timer? _webPoll;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      // The page plays the video; it raises a flag when its video starts to fade.
      void check() {
        if (webSplashDone()) {
          _webPoll?.cancel();
          OpeningAnimation.videoDone.value = true;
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
    final dark = Theme.of(context).brightness == Brightness.dark;
    unawaited(_play(dark));
  }

  Future<void> _play(bool dark) async {
    final controller = VideoPlayerController.asset('assets/splash/entrance_${dark ? 'dark' : 'light'}.mp4');
    _controller = controller;
    // Nothing may keep the app covered for ever.
    _cap = Timer(const Duration(seconds: 20), _finish);
    try {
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
    OpeningAnimation.videoDone.value = true;
    setState(() => _fading = true);
  }

  void _drop() {
    OpeningAnimation.videoDone.value = true;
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
    if (_gone) return widget.child;
    final controller = _controller;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ready = controller != null && controller.value.isInitialized;
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        Positioned.fill(
          child: AnimatedOpacity(
            opacity: _fading ? 0 : 1,
            duration: _fade,
            onEnd: () {
              if (_fading) _drop();
            },
            child: ColoredBox(
              color: dark ? _darkStart : _lightStart,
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

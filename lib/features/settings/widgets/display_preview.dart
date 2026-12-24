import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../app/launch_loader.dart';
import '../../../app/opening_animation.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import 'display_examples.dart';

/// What the display page can show again at its real size.
enum DisplayPreview { opening, signIn }

/// Plays the opening or the sign-in over the whole screen, in the look that is chosen now, and goes back by itself. In a
/// computer's window it is the computer's own. Whoever touches the app it ends in stays there until they close it.
Future<void> showDisplayPreview(BuildContext context, DisplayPreview what) {
  final c = context.colors;
  return showGeneralDialog<void>(
    context: context,
    barrierColor: AppMotion.isWide(context) ? Colors.transparent : c.bgOverlay,
    barrierDismissible: true,
    barrierLabel: 'סגירה',
    transitionDuration: const Duration(milliseconds: 200),
    transitionBuilder: (_, _, _, child) => child,
    pageBuilder: (_, animation, _) => FadeTransition(opacity: animation, child: _Preview(what, animation)),
  );
}

class _Preview extends StatefulWidget {
  const _Preview(this.what, this.animation);

  final DisplayPreview what;

  /// How far it has come in.
  final Animation<double> animation;

  @override
  State<_Preview> createState() => _PreviewState();
}

class _PreviewState extends State<_Preview> {
  /// How long the sign-in page is there before it goes in by itself, and the app at the end.
  static const _before = Duration(milliseconds: 3600);
  static const _after = Duration(milliseconds: 1800);

  final _navigation = GlobalKey(), _side = GlobalKey<SideNavigationState>();
  final _videoDone = ValueNotifier(false);
  final _window = OverlayPortalController()..show();
  SignInShowState? _show;
  Timer? _timer;
  bool _ended = false;

  @override
  void initState() {
    super.initState();
    if (widget.what == DisplayPreview.signIn) _timer = Timer(_before, () => _show?.enter());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _videoDone.dispose();
    super.dispose();
  }

  void _end() {
    _ended = true;
    _timer?.cancel();
    _timer = Timer(_after, _close);
  }

  void _close() {
    if (mounted) Navigator.of(context).pop();
  }

  /// Someone is trying the app out: it stays.
  void _touched() {
    if (_ended) _timer?.cancel();
  }

  Widget _content() => switch (widget.what) {
    DisplayPreview.opening => OpeningAnimation(
      preview: _videoDone,
      child: LaunchLoader(
        videoDone: _videoDone,
        loading: () => false,
        target: (space) => navigationPlace(space, bottom: _navigation, side: _side),
        onGone: _end,
        child: AppShow(navigation: _navigation, side: _side),
      ),
    ),
    DisplayPreview.signIn => SignInShow(onShow: (show) => _show = show, onIn: _end),
  };

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final edge = AppMotion.isWide(context) ? Space.lg : Space.md;
    final screen = Stack(
      children: [
        Positioned.fill(child: Material(type: MaterialType.transparency, child: Listener(onPointerDown: (_) => _touched(), child: _content()))),
        PositionedDirectional(
          top: media.padding.top + edge,
          end: edge,
          child: _CloseButton(onPressed: _close),
        ),
      ],
    );
    if (!AppMotion.isWide(context)) return screen;
    // On a computer the pages lie beside the navigation; this covers the whole window, the navigation too.
    return OverlayPortal(
      controller: _window,
      overlayLocation: OverlayChildLocation.rootOverlay,
      overlayChildBuilder: (_) => FadeTransition(opacity: widget.animation, child: screen),
    );
  }
}

/// Stands over ink, film and page alike, so it has a surface of its own.
class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      type: MaterialType.transparency,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.bgSurface,
          shape: BoxShape.circle,
          border: Border.all(color: c.borderDefault),
        ),
        child: AppIconButton(icon: AppIcons.close, onPressed: onPressed, semanticLabel: 'סגירה'),
      ),
    );
  }
}

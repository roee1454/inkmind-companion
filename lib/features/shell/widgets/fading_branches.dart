import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';

/// The tabs' pages kept alive side by side (so each keeps its scroll and its stack).
///
/// On a phone the page in front fades in over the one it replaces, which stays fully visible until the fade is done (two
/// pages fading at once dips through the background, which looked like a flicker). On a computer the switch is instant.
/// Opening a page from a tab slides on a phone and fades on a computer (see [AppMotion]).
class FadingBranches extends StatefulWidget {
  const FadingBranches({super.key, required this.currentIndex, required this.children});

  final int currentIndex;
  final List<Widget> children;

  @override
  State<FadingBranches> createState() => _FadingBranchesState();
}

class _FadingBranchesState extends State<FadingBranches> {
  int? _leaving;
  Timer? _timer;

  @override
  void didUpdateWidget(FadingBranches old) {
    super.didUpdateWidget(old);
    if (old.currentIndex == widget.currentIndex) return;
    // The page that just left stays solid under the arriving one until that one is opaque.
    _leaving = old.currentIndex;
    _timer?.cancel();
    _timer = Timer(AppMotion.tab, () {
      if (mounted) setState(() => _leaving = null);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = AppMotion.isWide(context);
    final current = widget.currentIndex;
    final order = [
      for (var i = 0; i < widget.children.length; i++)
        if (i != current && i != _leaving) i,
      if (_leaving != null && _leaving != current) _leaving!,
      current,
    ];
    // Keyed by position, so reordering which page is on top never rebuilds a tab's pages.
    return Stack(
      fit: StackFit.expand,
      children: [
        for (final i in order)
          KeyedSubtree(
            key: ValueKey(i),
            child: _Branch(
              active: i == current,
              holding: i == _leaving,
              instant: wide,
              child: widget.children[i],
            ),
          ),
      ],
    );
  }
}

class _Branch extends StatelessWidget {
  const _Branch({required this.active, required this.holding, required this.instant, required this.child});

  final bool active;
  final bool holding;
  final bool instant;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // The page that left is only paused (and hidden) once it is out of the way; its own ticker keeps running while it holds.
    return IgnorePointer(
      ignoring: !active,
      child: ExcludeSemantics(
        excluding: !active,
        child: AnimatedOpacity(
          opacity: active || holding ? 1 : 0,
          duration: instant ? Duration.zero : AppMotion.tab,
          curve: AppMotion.curve,
          child: TickerMode(enabled: active || holding, child: child),
        ),
      ),
    );
  }
}

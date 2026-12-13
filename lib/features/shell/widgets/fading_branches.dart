import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';

/// The tabs' pages kept alive side by side (so each keeps its scroll and its stack), with the one in front cross-faded in.
/// Switching tabs opens nothing, so it fades; opening a page from a tab slides (see [AppMotion]).
class FadingBranches extends StatelessWidget {
  const FadingBranches({super.key, required this.currentIndex, required this.children});

  final int currentIndex;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < children.length; i++)
          _Branch(active: i == currentIndex, child: children[i]),
      ],
    );
  }
}

class _Branch extends StatelessWidget {
  const _Branch({required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // The fade itself must keep ticking while the page leaves; only the page under it is paused once it is hidden.
    return IgnorePointer(
      ignoring: !active,
      child: ExcludeSemantics(
        excluding: !active,
        child: AnimatedOpacity(
          opacity: active ? 1 : 0,
          duration: AppMotion.tab,
          curve: AppMotion.curve,
          child: TickerMode(enabled: active, child: child),
        ),
      ),
    );
  }
}

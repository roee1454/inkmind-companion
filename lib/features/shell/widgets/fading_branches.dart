import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';

/// The tabs' pages kept alive side by side (so each keeps its scroll and its stack).
///
/// On a phone switching tabs slides the content sideways, towards the side where the chosen tab sits in the bar, and the
/// page that leaves slides out the other way. On a computer the switch is instant (no sliding across a wide window).
/// Opening a page from a tab is a different movement (see [AppMotion]).
class FadingBranches extends StatefulWidget {
  const FadingBranches({super.key, required this.currentIndex, required this.children});

  final int currentIndex;
  final List<Widget> children;

  @override
  State<FadingBranches> createState() => _FadingBranchesState();
}

class _FadingBranchesState extends State<FadingBranches> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: AppMotion.tab);
  late final CurvedAnimation _curved = CurvedAnimation(parent: _controller, curve: AppMotion.curve);
  int? _leaving;
  double _sign = 1;

  @override
  void didUpdateWidget(FadingBranches old) {
    super.didUpdateWidget(old);
    if (old.currentIndex == widget.currentIndex) return;
    if (AppMotion.isWide(context)) {
      _leaving = null;
      _controller.value = 1;
      return;
    }
    // A higher tab sits further towards the end of the bar, so its page comes in from the end edge.
    _leaving = old.currentIndex;
    _sign = widget.currentIndex > old.currentIndex ? 1 : -1;
    _controller.forward(from: 0).whenComplete(() {
      if (mounted) setState(() => _leaving = null);
    });
  }

  @override
  void dispose() {
    _curved.dispose();
    _controller.dispose();
    super.dispose();
  }

  Animation<Offset> _offset(int i) {
    if (i == widget.currentIndex && _leaving != null) {
      return Tween(begin: Offset(_sign, 0), end: Offset.zero).animate(_curved);
    }
    if (i == _leaving) return Tween(begin: Offset.zero, end: Offset(-_sign, 0)).animate(_curved);
    return const AlwaysStoppedAnimation(Offset.zero);
  }

  @override
  Widget build(BuildContext context) {
    final dir = Directionality.of(context);
    // Same widget chain for every page whether it moves or not, so a tab's pages are never rebuilt by switching.
    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          for (var i = 0; i < widget.children.length; i++)
            _Branch(
              key: ValueKey(i),
              shown: i == widget.currentIndex || i == _leaving,
              active: i == widget.currentIndex,
              position: _offset(i),
              textDirection: dir,
              child: widget.children[i],
            ),
        ],
      ),
    );
  }
}

class _Branch extends StatelessWidget {
  const _Branch({super.key, required this.shown, required this.active, required this.position, required this.textDirection, required this.child});

  final bool shown;
  final bool active;
  final Animation<Offset> position;
  final TextDirection textDirection;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // A hidden page is not painted but keeps its state; the one leaving keeps ticking until it is out of the way.
    return Offstage(
      key: const ValueKey('tab-branch'),
      offstage: !shown,
      child: IgnorePointer(
        ignoring: !active,
        child: ExcludeSemantics(
          excluding: !active,
          child: TickerMode(
            enabled: shown,
            child: SlideTransition(position: position, textDirection: textDirection, child: child),
          ),
        ),
      ),
    );
  }
}

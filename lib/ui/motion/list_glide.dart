import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../app_desk.dart';

/// A row that glides to its new place when the order of its list changes, instead of being there at once. All the rows of
/// the list are as high as each other, and each has a key of its own.
class ListGlide extends StatefulWidget {
  const ListGlide({super.key, required this.index, required this.list, required this.child});

  /// Its place in the list.
  final int index;

  /// Which rows there are, whatever their order: when this changes the list is another one, and nothing glides.
  final Object list;
  final Widget child;

  /// From further than this it is just there.
  static const reach = 14;

  @override
  State<ListGlide> createState() => _ListGlideState();
}

class _ListGlideState extends State<ListGlide> with SingleTickerProviderStateMixin {
  late final _run = AnimationController(vsync: this, duration: const Duration(milliseconds: 340), value: 1);

  /// How many rows away it started.
  double _from = 0;

  double get _away => _from * (1 - AppMotion.curve.transform(_run.value));

  @override
  void didUpdateWidget(ListGlide old) {
    super.didUpdateWidget(old);
    if (old.list != widget.list) {
      _run.value = 1;
    } else if (old.index != widget.index && !(MediaQuery.maybeDisableAnimationsOf(context) ?? false)) {
      _from = _away + old.index - widget.index;
      if (_from.abs() <= ListGlide.reach) _run.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _run,
    child: widget.child,
    builder: (context, child) => FractionalTranslation(
      translation: Offset(0, _run.isAnimating ? _away : 0),
      // The rows pass over each other, so each needs a ground of its own meanwhile.
      child: ColoredBox(color: _run.isAnimating && !context.onDesk ? context.ground : Colors.transparent, child: child),
    ),
  );
}

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import 'ink_live.dart';
import 'ink_mesh.dart';
import 'ink_soft.dart';

/// What the mouse pointer leaves on a row of a list in the looks that flow: a thin wash of ink with a rough edge. It runs
/// in from the side the pointer came from and out by the side it left, so down a list it follows the pointer from row to
/// row. A finger leaves none.
class InkHover extends StatefulWidget {
  const InkHover({super.key, this.enabled = true, required this.child});

  /// Off for a row that a press does nothing on.
  final bool enabled;
  final Widget child;

  /// Whether rows are washed here, and take no plain tint.
  static bool of(BuildContext context) => inkFlows(context);

  @override
  State<InkHover> createState() => _InkHoverState();
}

class _InkHoverState extends State<InkHover> with SingleTickerProviderStateMixin {
  late final _clock = InkClock(this, _step);

  /// The upper and the lower end of the wash, as shares of the row's height.
  final InkSpring _from = InkSpring(0, stiffness: 520, damping: 1);
  final InkSpring _to = InkSpring(0, stiffness: 520, damping: 1);

  bool _step(double dt) {
    _from.step(dt);
    _to.step(dt);
    return !(_from.still && _to.still);
  }

  double _side(Offset at) => at.dy < (context.size?.height ?? 0) / 2 ? 0 : 1;

  void _enter(Offset at) {
    if (_to.x - _from.x < 0.02) {
      final side = _side(at);
      _from.jump(side);
      _to.jump(side);
    }
    _from.to = 0;
    _to.to = 1;
    _clock.wake();
  }

  void _leave(Offset at) {
    _from.to = _to.to = _side(at);
    _clock.wake();
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    opaque: false,
    onEnter: (e) {
      if (widget.enabled && inkFlows(context)) _enter(e.localPosition);
    },
    onExit: (e) => _leave(e.localPosition),
    child: CustomPaint(foregroundPainter: _HoverPainter(this, context.colors.textBrand), child: widget.child),
  );
}

class _HoverPainter extends CustomPainter {
  _HoverPainter(this.state, this.ink) : super(repaint: state._clock);

  final _InkHoverState state;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final top = 2 + (size.height - 5) * state._from.x.clamp(0.0, 1.0), foot = 2 + (size.height - 5) * state._to.x.clamp(0.0, 1.0);
    if (foot - top < 3) return;
    final box = Rect.fromLTRB(4, top, size.width - 4, foot);
    drawInkShape(
      canvas,
      inkIslandOutline(box, math.min(14, box.height / 2), rough: math.min(1.6, box.height / 12), seed: 5, step: 14),
      ink.withValues(alpha: 0.07),
    );
  }

  @override
  bool shouldRepaint(_HoverPainter old) => old.ink != ink;
}

import 'package:material_ui/material_ui.dart';

import '../app_glyph.dart';

/// A navigation icon whose paint splash shows only when its tab is selected, and arrives from the side of the tab that
/// was selected before, the way the indicator moved under the finger (240 ms). Leaving, the splash fades where it is.
/// When the device asks for less motion the splash only fades.
class InkNavGlyph extends StatefulWidget {
  const InkNavGlyph({
    super.key,
    required this.glyph,
    required this.index,
    required this.selectedIndex,
    this.color,
    this.size,
    this.axis = Axis.horizontal,
  });

  final AppGlyph glyph;

  /// This tab's place in the bar, and the selected one's.
  final int index;
  final int selectedIndex;

  final Color? color;
  final double? size;

  /// The way the tabs are laid out: a bottom bar is horizontal (and follows the text direction), a side list vertical.
  final Axis axis;

  static const duration = Duration(milliseconds: 240);

  /// How far off register the plate starts, in the glyph's 24 grid.
  static const travel = 6.0;

  @override
  State<InkNavGlyph> createState() => _InkNavGlyphState();
}

class _InkNavGlyphState extends State<InkNavGlyph> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    duration: InkNavGlyph.duration,
    value: _selected ? 1 : 0,
  );
  Offset _from = AppGlyphIcon.tintRest;

  bool get _selected => widget.index == widget.selectedIndex;

  @override
  void didUpdateWidget(InkNavGlyph old) {
    super.didUpdateWidget(old);
    final was = old.index == old.selectedIndex;
    if (_selected && !was) {
      // +1 when the tab selected before sits after this one in the bar's order.
      final step = (old.selectedIndex - widget.index).sign.toDouble();
      final rtl = Directionality.of(context) == TextDirection.rtl;
      final d = InkNavGlyph.travel * step;
      _from = widget.axis == Axis.vertical
          ? Offset(AppGlyphIcon.tintRest.dx, d)
          : Offset(rtl ? -d : d, AppGlyphIcon.tintRest.dy);
      _t.forward(from: 0);
    } else if (!_selected && was) {
      _t.reverse();
    }
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return AnimatedBuilder(
      animation: _t,
      builder: (context, _) {
        final v = _t.value;
        final entering = _t.status == AnimationStatus.forward || _t.status == AnimationStatus.completed;
        // Arriving: slides into register on an ease-out, fully opaque after the first 150 ms. Leaving: fades in place.
        final move = entering && !reduced ? Curves.easeOutCubic.transform(v) : 1.0;
        final offset = Offset.lerp(_from, AppGlyphIcon.tintRest, move)!;
        final opacity = entering ? (v / 0.625).clamp(0.0, 1.0) : v;
        return AppGlyphIcon(
          widget.glyph,
          color: widget.color,
          size: widget.size,
          tintOffset: offset,
          tintOpacity: opacity,
        );
      },
    );
  }
}

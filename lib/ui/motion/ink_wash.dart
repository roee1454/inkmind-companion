import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import 'ink_live.dart';
import 'ink_spill.dart';
import 'press_touch.dart';

/// Thinned ink that spreads inside a card from where the finger touched it, in the looks that flow, and dries once the
/// finger is gone. It tints the surface and leaves what is written on it alone. It follows the `Pressable` around it.
class InkWash extends StatefulWidget {
  const InkWash({super.key, required this.radius, required this.child});

  /// The corners of the card.
  final double radius;
  final Widget child;

  @override
  State<InkWash> createState() => _InkWashState();
}

class _InkWashState extends State<InkWash> with SingleTickerProviderStateMixin {
  late final _clock = InkClock(this, _step);
  PressTouch? _touch;
  Offset _at = Offset.zero;
  bool _held = false;

  // Seconds since the touch, and since it was let go.
  double _since = _never;
  double _gone = _never;
  static const _never = 9.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final touch = PressTouch.of(context);
    if (touch == _touch) return;
    _touch?.removeListener(_touched);
    _touch = touch?..addListener(_touched);
  }

  @override
  void dispose() {
    _touch?.removeListener(_touched);
    _clock.dispose();
    super.dispose();
  }

  bool _step(double dt) {
    _since += dt;
    if (!_held) _gone += dt;
    return _held ? _since < 0.8 : _gone < 0.5;
  }

  void _touched() {
    final touch = _touch!;
    if (touch.held) {
      _at = touch.at;
      _since = 0;
    }
    _held = touch.held;
    _gone = 0;
    _clock.wake();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return CustomPaint(
      foregroundPainter: _WashPainter(
        this,
        lively: DisplayScope.of(context).components == InkLook.lively,
        pale: c.bgAccentSubtle,
        deep: dark ? Color.lerp(c.bgAccentSubtle, Palette.azure700, 0.45)! : Color.lerp(c.bgAccentSubtle, Palette.azure200, 0.5)!,
        dark: dark,
        radius: widget.radius,
      ),
      child: widget.child,
    );
  }
}

class _WashPainter extends CustomPainter {
  _WashPainter(this.state, {required this.lively, required this.pale, required this.deep, required this.dark, required this.radius})
    : super(repaint: state._clock);

  final _InkWashState state;
  final bool lively;
  final Color pale;
  final Color deep;
  final bool dark;
  final double radius;

  static final _blob = InkBlob(0, 0, 1, 23, points: 40, spikes: 7, spikeLength: 0.28);

  @override
  void paint(Canvas canvas, Size size) {
    if (state._since >= _InkWashState._never) return;
    final left = state._held ? 1.0 : 1 - inkSegment(state._gone, 0.16, 0.5);
    if (left <= 0) return;
    final reach = math.min(size.longestSide, 420.0) * (lively ? 1.05 : 0.74) * inkEaseOut(inkSegment(state._since, 0, 0.75));
    if (reach < 1) return;
    // Darker of the two on a light surface, lighter on a dark one: the writing keeps its colour.
    Paint wash(Color color) => Paint()
      ..color = color.withValues(alpha: color.a * left)
      ..blendMode = dark ? BlendMode.lighten : BlendMode.darken;
    canvas
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)));
    if (lively) canvas.drawPath(_blob.path(scale: reach * 1.12, shift: state._at), wash(pale));
    canvas.drawPath(_blob.path(scale: reach, shift: state._at), wash(lively ? deep : pale));
    if (lively) {
      final speck = wash(deep);
      for (var i = 0; i < 7; i++) {
        canvas.drawCircle(state._at + Offset.fromDirection(i * 0.9 + 0.3, reach * 1.35 + 6 * (i % 3)), 2.0 + i % 3, speck);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_WashPainter old) => old.lively != lively || old.pale != pale || old.deep != deep || old.radius != radius;
}

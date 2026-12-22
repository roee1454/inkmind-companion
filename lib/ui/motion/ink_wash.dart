import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import 'ink_live.dart';
import 'ink_mesh.dart';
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
        surface: c.bgSurface,
        dark: dark,
        radius: widget.radius,
      ),
      child: widget.child,
    );
  }
}

class _WashPainter extends CustomPainter {
  _WashPainter(
    this.state, {
    required this.lively,
    required this.pale,
    required this.deep,
    required this.surface,
    required this.dark,
    required this.radius,
  }) : super(repaint: state._clock);

  final _InkWashState state;
  final bool lively;
  final Color pale;
  final Color deep;

  /// What the card is made of.
  final Color surface;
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
    final box = Offset.zero & size, corners = math.min(radius, size.shortestSide / 2);
    final at = Offset(state._at.dx.clamp(1, math.max(1, size.width - 1)), state._at.dy.clamp(1, math.max(1, size.height - 1)));
    // Cut to the card by its own outline: a clip would have to be worked out again in every frame.
    final ways = [
      for (var i = 0; i < 120; i++) i / 60 * math.pi,
      for (final (p, _) in inkBoxOutline(box, corners, step: 1000)) (p - at).direction % (2 * math.pi),
    ]..sort();
    void blot(double reach, Color color) => drawInkStar(
      canvas,
      at,
      [for (final way in ways) at + Offset.fromDirection(way, math.min(reach * _blob.reachAt(way), _toEdge(at, way, box, corners)))],
      Color.lerp(_nothing, color, left)!,
      blendMode: _blend,
      rim: _nothing,
    );

    if (lively) blot(reach * 1.12, _tint(pale, surface));
    blot(reach, _tint(lively ? deep : pale, lively ? pale : surface));
    if (!lively) return;
    for (var i = 0; i < 7; i++) {
      final middle = at + Offset.fromDirection(i * 0.9 + 0.3, reach * 1.35 + 6 * (i % 3)), r = 2.0 + i % 3;
      if (!box.deflate(r + corners * 0.3).contains(middle)) continue;
      drawInkStar(
        canvas,
        middle,
        [for (var k = 0; k < 14; k++) middle + Offset.fromDirection(k / 7 * math.pi, r)],
        Color.lerp(_nothing, _tint(deep, surface), left)!,
        blendMode: _blend,
        rim: _nothing,
      );
    }
  }

  // The wash darkens a light surface and lightens a dark one, and leaves the writing its colour. Of the modes that do,
  // these two are the ones the graphics chip does by itself: for "the darker of the two" the browser stops at every
  // shape and copies the screen first.
  BlendMode get _blend => dark ? BlendMode.screen : BlendMode.modulate;
  Color get _nothing => dark ? const Color(0x00000000) : const Color(0xFFFFFFFF);

  /// The colour that turns [from] into [to].
  Color _tint(Color to, Color from) {
    double part(double to, double from) => (dark ? 1 - (1 - to) / math.max(0.01, 1 - from) : to / math.max(0.01, from)).clamp(0.0, 1.0);
    return Color.from(alpha: 1, red: part(to.r, from.r), green: part(to.g, from.g), blue: part(to.b, from.b));
  }

  /// How far it is from [at] to the edge of the card on the [way].
  static double _toEdge(Offset at, double way, Rect box, double corners) {
    final x = math.cos(way), y = math.sin(way);
    final straight = math.min(
      x == 0 ? double.infinity : ((x > 0 ? box.right : box.left) - at.dx) / x,
      y == 0 ? double.infinity : ((y > 0 ? box.bottom : box.top) - at.dy) / y,
    );
    final end = at + Offset(x, y) * straight, inner = box.deflate(corners);
    if (corners <= 0 || (end.dx >= inner.left && end.dx <= inner.right) || (end.dy >= inner.top && end.dy <= inner.bottom)) return straight;
    final round = Offset(end.dx < inner.left ? inner.left : inner.right, end.dy < inner.top ? inner.top : inner.bottom);
    final to = round - at, along = to.dx * x + to.dy * y, off = to.distanceSquared - along * along;
    return along + math.sqrt(math.max(0, corners * corners - off));
  }

  @override
  bool shouldRepaint(_WashPainter old) => old.lively != lively || old.pale != pale || old.deep != deep || old.surface != surface || old.radius != radius;
}

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/display_look.dart';
import 'ink_live.dart';
import 'ink_loading.dart';

/// The bar of [InkBarPainter] in the looks that flow: as the ink passes a drip the drip swells and springs back, and in
/// the lively look it lets its drop go. At rest the two look the same.
class InkLiveBar extends StatefulWidget {
  const InkLiveBar({super.key, required this.value, required this.color, required this.track, required this.rtl});

  /// 0 to 1.
  final double value;
  final Color color;
  final Color track;
  final bool rtl;

  @override
  State<InkLiveBar> createState() => _InkLiveBarState();
}

class _InkLiveBarState extends State<InkLiveBar> with SingleTickerProviderStateMixin {
  late final _clock = InkClock(this, _step);
  final _runs = <InkRunner?>[for (final _ in InkBarPainter.drips) null];
  final _drops = InkDrops(gravity: 1000);
  bool _lively = false;

  /// As it was last painted.
  Size? _size;

  /// How far past a drip the ink is when it has filled.
  static const _full = 0.15;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _lively = DisplayScope.of(context).components == InkLook.lively;
  }

  @override
  void didUpdateWidget(InkLiveBar old) {
    super.didUpdateWidget(old);
    final size = _size;
    if (old.value == widget.value || size == null) return;
    for (final (i, (at, long, wide)) in InkBarPainter.drips.indexed) {
      if (old.value >= at + _full || widget.value < at + _full) continue;
      final h = size.height;
      final run = _runs[i] ??= InkRunner(
        x: widget.rtl ? size.width * (1 - at) : size.width * at,
        length: h * long + 2.5,
        width: h * wide + 1.5,
        reach: 0.7,
      );
      if (_lively) {
        run.feed();
      } else {
        run.nudge(7);
      }
      _clock.wake();
    }
  }

  bool _step(double dt) {
    for (final r in _runs) {
      r?.step(dt, (below, radius) => _drops.add(InkFlight(r.x, _size!.height + below, radius, tail: 1.3, dries: 44)));
    }
    _drops.step(dt);
    if (_runs.every((r) => r?.still ?? true) && _drops.still) {
      _runs.fillRange(0, _runs.length, null);
      return false;
    }
    return true;
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _LiveBarPainter(this, value: widget.value, color: widget.color, track: widget.track, rtl: widget.rtl));
}

class _LiveBarPainter extends CustomPainter {
  _LiveBarPainter(this.state, {required this.value, required this.color, required this.track, required this.rtl}) : super(repaint: state._clock);

  final _InkLiveBarState state;
  final double value;
  final Color color;
  final Color track;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    state._size = size;
    InkBarPainter(value: value, color: color, track: track, rtl: rtl, moving: [for (final r in state._runs) r != null]).paint(canvas, size);
    final ink = Paint()..color = color, h = size.height;
    for (final (i, r) in state._runs.indexed) {
      if (r == null) continue;
      final grown = inkEaseOut(((value - InkBarPainter.drips[i].$1) * 5).clamp(0.0, 1.0));
      canvas.drawPath(r.path(h, root: math.min(h / 2, 4), more: grown), ink);
    }
    state._drops.paint(canvas, color);
  }

  @override
  bool shouldRepaint(_LiveBarPainter old) => old.value != value || old.color != color || old.track != track || old.rtl != rtl;
}

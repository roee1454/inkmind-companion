import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../app_feedback.dart';
import '../app_glyph.dart';
import 'ink_live.dart';
import 'ink_mesh.dart';
import 'ink_soft.dart' show inkFlows;
import 'ink_squiggle.dart';
import 'message_room.dart';

/// A picture in a conversation that comes out of ink. One on its way is covered by it, and the ink sinks as the upload
/// gets on; one that just arrived stays covered until it is loaded. A picture that was there already is only itself.
///
/// In the looks where ink does not move, and with less motion, an upload has a shade and a bar.
class PictureInk extends StatefulWidget {
  const PictureInk({super.key, this.progress, this.loads = false, required this.builder});

  /// 0 to 1 while it uploads.
  final double? progress;

  /// It has to be fetched, so one that just arrived is waited for.
  final bool loads;

  /// The picture; it calls `shown` once there is something to see.
  final Widget Function(BuildContext context, VoidCallback shown) builder;

  @override
  State<PictureInk> createState() => _PictureInkState();
}

class _PictureInkState extends State<PictureInk> with SingleTickerProviderStateMixin {
  late final _clock = InkClock(this, _step);

  /// How much of the picture is out.
  final _out = InkSpring(1, stiffness: 40, damping: 0.9);
  double _time = 0;
  bool _begun = false;

  /// It is waited for: what covers it is light, and the ink line is written on it.
  bool _awaited = false;

  bool get _covered => _out.x < 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!inkFlows(context)) {
      _out.jump(1);
      _awaited = false;
      _begun = true;
      return;
    }
    if (_begun) return;
    _begun = true;
    _awaited = widget.loads && widget.progress == null && MessageArrival.of(context) != null;
    if (_awaited || widget.progress != null) _cover();
  }

  @override
  void didUpdateWidget(PictureInk old) {
    super.didUpdateWidget(old);
    if (old.progress == widget.progress || !inkFlows(context)) return;
    if (old.progress == null) {
      _awaited = false;
      return _cover();
    }
    // Without an upload any more it is all there: sent, or failed and shown as it is.
    _out
      ..to = widget.progress ?? 1
      ..stiffness = widget.progress == null ? 60 : 40;
    _clock.wake();
  }

  void _cover() {
    _out
      ..jump(0)
      ..to = widget.progress ?? 0;
    _clock.wake();
  }

  void _shown() {
    if (!_awaited || _out.to == 1) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _out
        ..to = 1
        ..stiffness = 60;
      _clock.wake();
    });
  }

  bool _step(double dt) {
    _time += dt;
    _out.step(dt);
    if (_out.to == 1 && _out.x > 0.997) {
      _out.jump(1);
      setState(() => _awaited = false);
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
  Widget build(BuildContext context) {
    final c = context.colors, progress = widget.progress, dark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.builder(context, _shown),
        if (_covered) ...[
          Semantics(
            label: progress == null ? null : 'השליחה בדרך',
            value: progress == null ? null : '${(progress * 100).round()}%',
            child: CustomPaint(
              painter: _CoverPainter(
                this,
                _awaited ? Color.lerp(c.bgAccentSubtle, dark ? Palette.azure700 : Palette.azure200, 0.3)! : (dark ? Palette.navy500 : Palette.navy600).withValues(alpha: 0.9),
              ),
            ),
          ),
          if (_awaited)
            Center(
              child: AnimatedBuilder(
                animation: _clock,
                builder: (_, _) {
                  // Not an [Opacity]: the bubble draws what is in it in parts, and a layer cannot be cut.
                  final left = (1 - _out.x * 8).clamp(0.0, 1.0), ink = dark ? Palette.azure300 : Palette.azure600;
                  return InkSquiggle(width: 52, color: ink.withValues(alpha: left), plateColor: AppGlyphIcon.splashFor(ink).withValues(alpha: left));
                },
              ),
            ),
        ] else if (progress != null) ...[
          ColoredBox(color: Palette.night950.withValues(alpha: 0.28)),
          PositionedDirectional(start: Space.md, end: Space.md, bottom: Space.md, child: AppProgressBar(value: progress)),
        ],
      ],
    );
  }
}

class _CoverPainter extends CustomPainter {
  _CoverPainter(this.state, this.color) : super(repaint: state._clock);

  final _PictureInkState state;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final out = state._out.x.clamp(0.0, 1.0), t = state._time;
    if (out < 0.01) return canvas.drawRect(Offset.zero & size, Paint()..color = color);
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    drawInkField(
      canvas,
      color,
      left: -1,
      right: size.width + 1,
      foot: size.height + 6,
      edge: (x) => size.height * out + 3 * (math.sin(x * 0.04 + t * 4.6) + 0.5 * math.sin(x * 0.083 - t * 6.3)),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CoverPainter old) => old.color != color || old.state != state;
}

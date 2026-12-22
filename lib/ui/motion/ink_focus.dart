import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/display_look.dart';
import 'ink_live.dart';

/// The border of a focused field, written in ink: two lines run round the box from where it was touched and meet on the
/// other side, a drop at the head of each. In the lively look they drip where they meet.
class InkFocusRing extends StatefulWidget {
  const InkFocusRing({super.key, required this.focused, required this.color, required this.radius, required this.width, required this.child, this.drips = true});

  final bool focused;
  final Color color;
  final double radius;
  final double width;
  final bool drips;
  final Widget child;

  @override
  State<InkFocusRing> createState() => _InkFocusRingState();
}

class _InkFocusRingState extends State<InkFocusRing> with SingleTickerProviderStateMixin {
  late final _clock = InkClock(this, _step);

  /// Seconds the lines take to meet, and to fade once the field is left.
  static const _run = 0.46;
  static const _fade = 0.18;

  double? _touched;

  /// Where the lines are to start, along the field's top edge (less than 0: nobody touched it).
  double? _startAt;
  // A field that is focused from the start stands ready.
  late double _since = widget.focused ? _run : _fade;
  int _start = 0;
  List<Offset> _outline = const [];
  Size _size = Size.zero;
  InkRunner? _drip;
  final _drops = InkDrops(gravity: 1300);
  bool _lively = false;
  bool _rtl = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _lively = DisplayScope.of(context).components == InkLook.lively;
    _rtl = Directionality.of(context) == TextDirection.rtl;
  }

  @override
  void didUpdateWidget(InkFocusRing old) {
    super.didUpdateWidget(old);
    if (old.focused == widget.focused) return;
    _since = 0;
    if (widget.focused) {
      _startAt = _touched ?? -1;
      _touched = null;
      _drip = null;
    }
    _clock.wake();
  }

  /// Finds where the lines start, once the field has its size.
  void _begin(double touched) {
    final size = _size = context.size ?? _size;
    final inset = widget.width / 2;
    _outline = [for (final (at, _) in inkBoxOutline((Offset.zero & size).deflate(inset), widget.radius - inset, step: 3)) at];
    // From the keyboard there is no touch: the lines start where the writing does.
    final from = touched >= 0 ? touched : (_rtl ? size.width - 28 : 28);
    _start = 0;
    for (var i = 0; i < _outline.length; i++) {
      final p = _outline[i];
      if (p.dy < size.height / 3 && (p.dx - from).abs() < (_outline[_start].dx - from).abs()) _start = i;
    }
  }

  bool _step(double dt) {
    final startAt = _startAt;
    if (startAt != null) {
      _startAt = null;
      _begin(startAt);
    }
    final was = _since;
    _since += dt;
    if (widget.focused && widget.drips && was < 0.42 && _since >= 0.42 && _outline.isNotEmpty && _lively) {
      final met = _outline[(_start + _outline.length ~/ 2) % _outline.length];
      _drip = InkRunner(x: met.dx.clamp(20.0, math.max(20.0, _size.width - 20)), length: 13, width: 8, reach: 1, rest: 0)..feed();
    }
    final drip = _drip;
    drip?.step(dt, (below, radius) => _drops.add(InkFlight(drip.x, _size.height + below, radius, dries: 84)));
    _drops.step(dt);
    return _since < (widget.focused ? _run : _fade) || !(drip?.still ?? true) || !_drops.still;
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (e) => _touched = e.localPosition.dx,
    child: CustomPaint(
      foregroundPainter: _RingPainter(this, color: widget.color, width: widget.width, focused: widget.focused),
      child: widget.child,
    ),
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.state, {required this.color, required this.width, required this.focused}) : super(repaint: state._clock);

  final _InkFocusRingState state;
  final Color color;
  final double width;
  final bool focused;

  @override
  void paint(Canvas canvas, Size size) {
    final since = state._since;
    final here = focused ? 1.0 : 1 - inkSegment(since, 0, _InkFocusRingState._fade);
    final fill = Paint()..color = color.withValues(alpha: color.a * here);
    final line = Paint()
      ..color = fill.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (here > 0 && state._startAt == null) {
      final run = focused ? inkEaseInOut(inkSegment(since, 0, _InkFocusRingState._run)) : 1.0;
      final points = state._outline;
      if (run >= 1 || points.isEmpty || state._size != size) {
        final inset = width / 2;
        canvas.drawRRect(RRect.fromRectAndRadius((Offset.zero & size).deflate(inset), Radius.circular(state.widget.radius - inset)), line);
      } else {
        final n = points.length, far = (run * n / 2).floor();
        for (final way in const [1, -1]) {
          Offset at(int i) => points[(state._start + way * i) % n];
          final path = Path()..moveTo(at(0).dx, at(0).dy);
          for (var i = 1; i <= far; i++) {
            path.lineTo(at(i).dx, at(i).dy);
          }
          canvas
            ..drawPath(path, line)
            ..drawCircle(at(far), state._lively ? 4.2 : 3, fill);
        }
      }
    }
    final drip = state._drip;
    if (drip != null && drip.current > 0.5) canvas.drawPath(drip.path(size.height - 1, root: 1), Paint()..color = color);
    state._drops.paint(canvas, color);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.color != color || old.width != width || old.focused != focused;
}

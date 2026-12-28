import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'motion/ink_live.dart';

/// What became of a message the studio sent. [sending]: shown at once on this device, not yet accepted by the server.
enum DeliveryStatus { sending, sent, delivered, read, failed }

/// What became of a message, beside its time: a clock on its way, one check once WhatsApp has it, two on the customer's
/// phone, and the two in light blue once it was read. Each is drawn into the one before it, and all are as wide, so
/// nothing in the bubble moves. A message that failed has none: its bubble says so.
class MessageMark extends StatefulWidget {
  const MessageMark(this.status, {super.key, required this.color, required this.ground});

  final DeliveryStatus status;
  final Color color;

  /// What it is drawn on, which says which light blue shows there.
  final Color ground;

  static const size = Size(20, 14);

  static String labelOf(DeliveryStatus status) => switch (status) {
    DeliveryStatus.sending => 'נשלחת',
    DeliveryStatus.sent => 'נשלחה',
    DeliveryStatus.delivered => 'נמסרה',
    DeliveryStatus.read => 'נקראה',
    DeliveryStatus.failed => 'לא נשלחה',
  };

  @override
  State<MessageMark> createState() => _MessageMarkState();
}

class _MessageMarkState extends State<MessageMark> with SingleTickerProviderStateMixin {
  late final _clock = InkClock(this, _step);

  /// How much there is of the clock, the first check, the second one and the light blue.
  late final List<double> _at = _aim;
  double _hand = 0;

  List<double> get _aim => [
    widget.status == DeliveryStatus.sending ? 1 : 0,
    const [DeliveryStatus.sent, DeliveryStatus.delivered, DeliveryStatus.read].contains(widget.status) ? 1 : 0,
    const [DeliveryStatus.delivered, DeliveryStatus.read].contains(widget.status) ? 1 : 0,
    widget.status == DeliveryStatus.read ? 1 : 0,
  ];

  bool get _calm => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _follow();
  }

  @override
  void didUpdateWidget(MessageMark old) {
    super.didUpdateWidget(old);
    if (old.status != widget.status) _follow();
  }

  void _follow() {
    if (_calm) {
      _clock.stop();
      _at.setAll(0, _aim);
      _hand = 0;
    } else if (!_there) {
      _clock.wake();
    }
  }

  bool get _there {
    final aim = _aim;
    return widget.status != DeliveryStatus.sending && [for (var i = 0; i < 4; i++) _at[i] == aim[i]].every((x) => x);
  }

  bool _step(double dt) {
    final aim = _aim;
    void go(int i, double seconds) => _at[i] += (aim[i] - _at[i]).clamp(-dt / seconds, dt / seconds);
    if (widget.status == DeliveryStatus.sending) _hand += dt;
    // One after the other, also when the news of two came together.
    go(0, 0.12);
    if (_at[0] < 0.4) go(1, 0.22);
    if (_at[1] > 0.8 || aim[2] == 0) go(2, 0.22);
    if (_at[2] > 0.9 || aim[3] == 0) go(3, 0.3);
    return !_there;
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: MessageMark.labelOf(widget.status),
    child: CustomPaint(
      size: MessageMark.size,
      painter: _MarkPainter(this, color: widget.color, read: widget.ground.computeLuminance() < 0.3 ? Palette.azure300 : Palette.azure600),
    ),
  );
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.state, {required this.color, required this.read}) : super(repaint: state._clock);

  final _MessageMarkState state;
  final Color color;
  final Color read;

  static const _first = [Offset(1.6, 7.8), Offset(5, 11.2), Offset(11.6, 3.2)];
  static const _second = [Offset(9.4, 10.4), Offset(10.2, 11.2), Offset(16.8, 3.2)];

  /// The first [part] of a line through [points].
  static Path _line(List<Offset> points, double part) {
    final long = [for (var i = 1; i < points.length; i++) (points[i] - points[i - 1]).distance];
    var left = long.reduce((a, b) => a + b) * part;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < long.length && left > 0; i++) {
      final to = Offset.lerp(points[i], points[i + 1], math.min(1, left / long[i]))!;
      path.lineTo(to.dx, to.dy);
      left -= long[i];
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final [clock, one, two, seen] = state._at;
    Paint pen(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (clock > 0) {
      const middle = Offset(13, 7);
      final turn = state._hand * 300 * math.pi / 180, line = pen(color.withValues(alpha: color.a * clock));
      canvas
        ..drawCircle(middle, 5.4, line)
        ..drawLine(middle, middle + const Offset(0, -3.2), line)
        ..drawLine(middle, middle + Offset(math.cos(turn), math.sin(turn)) * 2.6, line);
    }
    if (one <= 0) return;
    // A single check stands beside the time; it makes room for the second.
    canvas.translate(5.4 * (1 - inkSmooth(two)), 0);
    void checks(Paint pen, double one, double two) {
      canvas.drawPath(_line(_first, one), pen);
      if (two > 0) canvas.drawPath(_line(_second, two), pen);
    }

    if (seen < 1) checks(pen(color), one, two);
    if (seen <= 0) return;
    // The light blue rises in them, as the ink does in the bubble.
    canvas.clipRect(Rect.fromLTRB(-2, size.height * (1 - seen), size.width + 2, size.height + 1));
    checks(pen(read), 1, 1);
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.color != color || old.read != read || old.state != state;
}

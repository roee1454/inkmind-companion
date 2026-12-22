import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../app_glyph.dart';
import 'ink_live.dart';
import 'ink_spill.dart';

/// The switch, the checkbox and the radio in the looks that flow: ink fills them from where the change happens. At rest
/// they look exactly as the plain ones do.

final _rough = InkBlob(0, 0, 1, 23, points: 40, spikes: 7, spikeLength: 0.28);

/// Steps a toggle's ink from the moment its value changes, and sleeps once it has dried.
abstract class _ToggleState<W extends StatefulWidget> extends State<W> with SingleTickerProviderStateMixin {
  late final clock = InkClock(this, _step);

  /// Seconds since the value changed; long ago at first.
  double since = 9;
  final drops = InkDrops(gravity: 1200);
  InkRunner? drip;
  bool lively = false;

  bool get on;

  /// Where its ink drips from, when it does.
  InkRunner newDrip();

  bool moreSteps(double dt) => false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    lively = DisplayScope.of(context).components == InkLook.lively;
  }

  void changed() {
    since = 0;
    clock.wake();
  }

  bool _step(double dt) {
    final was = since;
    since += dt;
    if (lively && on && was < 0.2 && since >= 0.2) {
      drip = newDrip()..feed();
      onSplash();
    }
    final d = drip;
    d?.step(dt, (below, radius) => drops.add(InkFlight(d.x, dripFrom + below, radius, dries: 60)));
    drops.step(dt);
    final more = moreSteps(dt);
    return more || since < 0.8 || !(d?.still ?? true) || !drops.still;
  }

  double get dripFrom;
  void onSplash() {}

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }
}

/// A 52x32 switch: ink pours over the track from the thumb, and the thumb leaves a tail that catches up with it.
class InkSwitchMark extends StatefulWidget {
  const InkSwitchMark({super.key, required this.value, required this.enabled});

  final bool value;
  final bool enabled;

  static const size = Size(52, 32);

  @override
  State<InkSwitchMark> createState() => _InkSwitchMarkState();
}

class _InkSwitchMarkState extends _ToggleState<InkSwitchMark> {
  late final _head = InkSpring(widget.value ? 1 : 0, stiffness: 520, damping: 0.7);
  late final _tail = InkSpring(widget.value ? 1 : 0, stiffness: 210, damping: 0.8);

  @override
  bool get on => widget.value;

  @override
  double get dripFrom => 31;

  @override
  InkRunner newDrip() => InkRunner(x: _rtl ? 16 : 36, length: 8, width: 7, reach: 1, rest: 0);

  bool get _rtl => Directionality.of(context) == TextDirection.rtl;

  @override
  void didUpdateWidget(InkSwitchMark old) {
    super.didUpdateWidget(old);
    if (old.value == widget.value) return;
    _head.to = _tail.to = widget.value ? 1 : 0;
    changed();
  }

  @override
  bool moreSteps(double dt) {
    _head.step(dt);
    _tail.step(dt);
    return !_head.still || !_tail.still;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return CustomPaint(
      size: InkSwitchMark.size,
      painter: _SwitchPainter(
        this,
        rtl: _rtl,
        ink: widget.enabled ? c.actionPrimary : c.actionPrimaryDisabled,
        empty: c.bgSubtle,
        line: widget.enabled ? c.borderStrong : c.borderDefault,
        thumbOn: widget.enabled ? c.textOnPrimary : c.bgSurface,
        thumbOff: widget.enabled ? c.iconSecondary : c.iconDisabled,
      ),
    );
  }
}

class _SwitchPainter extends CustomPainter {
  _SwitchPainter(this.state, {required this.rtl, required this.ink, required this.empty, required this.line, required this.thumbOn, required this.thumbOff})
    : super(repaint: state.clock);

  final _InkSwitchMarkState state;
  final bool rtl;
  final Color ink;
  final Color empty;
  final Color line;
  final Color thumbOn;
  final Color thumbOff;

  // The thumb's middle: 16 from the end it rests at.
  double _x(double along) => rtl ? 36 - 20 * along : 16 + 20 * along;

  @override
  void paint(Canvas canvas, Size size) {
    final on = state.on, t = state.since;
    const box = Rect.fromLTWH(0, 0, 52, 32);
    final track = RRect.fromRectAndRadius(box, const Radius.circular(16));
    final fill = Paint();
    final filled = on ? inkEaseOut(inkSegment(t, 0, 0.42)) : 1 - inkEaseOut(inkSegment(t, 0, 0.36));
    if (filled < 1) {
      canvas
        ..drawRRect(track, fill..color = empty)
        ..drawRRect(
          track.deflate(Strokes.thick / 2),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = Strokes.thick
            ..color = line,
        );
    }
    fill.color = ink;
    final drip = state.drip;
    if (on && drip != null && drip.current > 0.5) canvas.drawPath(drip.path(31, root: 6), fill);
    if (filled >= 1) {
      canvas.drawRRect(track, fill);
    } else if (filled > 0) {
      canvas
        ..save()
        ..clipRRect(track)
        ..drawPath(_rough.path(scale: filled * 46, shift: Offset(_x(on ? 0.7 * filled : 1), 16)), fill)
        ..restore();
    }
    final head = _x(state._head.x), tail = _x(state._tail.x);
    final share = ((state._head.x + state._tail.x) / 2).clamp(0.0, 1.0);
    final r = 8 + 4 * share, gap = (head - tail).abs(), thin = r * (1 - 0.5 * (gap / 20).clamp(0.0, 1.0));
    fill.color = Color.lerp(thumbOff, thumbOn, inkSegment(share, 0.35, 0.65))!;
    canvas.drawCircle(Offset(head, 16), r, fill);
    if (gap > 1) {
      final mid = (head + tail) / 2;
      canvas
        ..drawCircle(Offset(tail, 16), thin, fill)
        ..drawPath(
          Path()
            ..moveTo(head, 16 - r * 0.92)
            ..quadraticBezierTo(mid, 16 - thin * 0.8, tail, 16 - thin)
            ..lineTo(tail, 16 + thin)
            ..quadraticBezierTo(mid, 16 + thin * 0.8, head, 16 + r * 0.92)
            ..close(),
          fill,
        );
    }
    state.drops.paint(canvas, ink);
  }

  @override
  bool shouldRepaint(_SwitchPainter old) =>
      old.rtl != rtl || old.ink != ink || old.empty != empty || old.line != line || old.thumbOn != thumbOn || old.thumbOff != thumbOff;
}

/// A 24x24 checkbox: the ink lands in it with a splash of paint, and the tick is written into the ink.
class InkCheckMark extends StatefulWidget {
  const InkCheckMark({super.key, required this.value, required this.enabled, required this.tick});

  final bool value;
  final bool enabled;

  /// What marks it as chosen, drawn over the ink.
  final AppGlyph tick;

  @override
  State<InkCheckMark> createState() => _InkCheckMarkState();
}

class _InkCheckMarkState extends _ToggleState<InkCheckMark> {
  @override
  bool get on => widget.value;

  @override
  double get dripFrom => 23;

  @override
  InkRunner newDrip() => InkRunner(x: 12, length: 8, width: 6, reach: 1, rest: 0);

  @override
  void onSplash() => drops.spray(12, 12, 9, 4, floor: (_) => 60);

  @override
  void didUpdateWidget(InkCheckMark old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) changed();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final ink = widget.enabled ? c.actionPrimary : c.actionPrimaryDisabled;
    return CustomPaint(
      size: const Size.square(24),
      painter: _CheckBoxPainter(
        this,
        ink: ink,
        splash: AppGlyphIcon.splashFor(ink),
        empty: widget.enabled ? c.bgSurface : c.bgSubtle,
        line: widget.enabled ? c.borderStrong : c.borderDefault,
      ),
      child: SizedBox.square(
        dimension: 24,
        child: AnimatedBuilder(
          animation: clock,
          // The tick is written from its start, which is where reading starts.
          builder: (_, child) {
            final written = widget.value ? inkSegment(since, 0.1, 0.32) : 0.0;
            if (written <= 0) return const SizedBox.shrink();
            return ClipRect(clipper: _Written(written, Directionality.of(context) == TextDirection.rtl), child: child);
          },
          child: Center(child: AppGlyphIcon(widget.tick, size: 18, color: widget.enabled ? c.textOnPrimary : c.textDisabled)),
        ),
      ),
    );
  }
}

class _Written extends CustomClipper<Rect> {
  const _Written(this.share, this.rtl);
  final double share;
  final bool rtl;

  @override
  Rect getClip(Size size) => rtl
      ? Rect.fromLTRB(size.width * (1 - share), 0, size.width, size.height)
      : Rect.fromLTRB(0, 0, size.width * share, size.height);

  @override
  bool shouldReclip(_Written old) => old.share != share || old.rtl != rtl;
}

class _CheckBoxPainter extends CustomPainter {
  _CheckBoxPainter(this.state, {required this.ink, required this.splash, required this.empty, required this.line}) : super(repaint: state.clock);

  final _InkCheckMarkState state;
  final Color ink;
  final Color splash;
  final Color empty;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final on = state.on, t = state.since;
    final box = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(Radii.xs));
    final s = on ? inkSpringAt(t, stiffness: 300, damping: 0.62) : 1 - inkEaseOut(inkSegment(t, 0, 0.2));
    final fill = Paint();
    if (on && t < 0.7) {
      final q = inkSpringAt(t, damping: 0.55) * (1 - inkSmooth(inkSegment(t, 0.16, 0.6)));
      if (q > 0) canvas.drawPath(_rough.path(scale: (state.lively ? 19 : 15.5) * q, shift: const Offset(13.5, 13.5)), fill..color = splash);
    }
    if (s < 0.98) {
      canvas
        ..drawRRect(box, fill..color = empty)
        ..drawRRect(
          box.deflate(Strokes.thick / 2),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = Strokes.thick
            ..color = line,
        );
    }
    fill.color = ink;
    final drip = state.drip;
    if (on && drip != null && drip.current > 0.5) canvas.drawPath(drip.path(23, root: 4), fill);
    if (s > 0.01) {
      final side = 24 * s;
      final round = inkLerp(12, Radii.xs, s.clamp(0.0, 1.0)) * math.min(1, s);
      canvas.drawRRect(
        on && t > 0.8 ? box : RRect.fromRectAndRadius(Rect.fromCenter(center: const Offset(12, 12), width: side, height: side), Radius.circular(round)),
        fill,
      );
    }
    state.drops.paint(canvas, ink);
  }

  @override
  bool shouldRepaint(_CheckBoxPainter old) => true;
}

/// A 24x24 radio: a drop lands in the ring and settles.
class InkRadioMark extends StatefulWidget {
  const InkRadioMark({super.key, required this.selected});

  final bool selected;

  @override
  State<InkRadioMark> createState() => _InkRadioMarkState();
}

class _InkRadioMarkState extends _ToggleState<InkRadioMark> {
  @override
  bool get on => widget.selected;

  @override
  double get dripFrom => 23;

  @override
  InkRunner newDrip() => InkRunner(x: 12, length: 7, width: 5.5, reach: 1, rest: 0);

  @override
  void didUpdateWidget(InkRadioMark old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected) changed();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return CustomPaint(
      size: const Size.square(24),
      painter: _RadioPainter(this, ink: c.actionPrimary, splash: AppGlyphIcon.splashFor(c.actionPrimary), empty: c.bgSurface, line: c.borderStrong),
    );
  }
}

class _RadioPainter extends CustomPainter {
  _RadioPainter(this.state, {required this.ink, required this.splash, required this.empty, required this.line}) : super(repaint: state.clock);

  final _InkRadioMarkState state;
  final Color ink;
  final Color splash;
  final Color empty;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    const middle = Offset(12, 12);
    final on = state.on, t = state.since;
    final s = on ? inkSpringAt(t, stiffness: 300, damping: 0.55) : 1 - inkEaseOut(inkSegment(t, 0, 0.18));
    final fill = Paint();
    final drip = state.drip;
    if (on && drip != null && drip.current > 0.5) canvas.drawPath(drip.path(22.5, root: 3), fill..color = ink);
    canvas
      ..drawCircle(middle, 12, fill..color = empty)
      ..drawCircle(
        middle,
        11,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = Strokes.thick
          ..color = Color.lerp(line, ink, s.clamp(0.0, 1.0))!,
      );
    if (on && t < 0.6) {
      final q = inkSpringAt(t, damping: 0.55) * (1 - inkSmooth(inkSegment(t, 0.16, 0.6)));
      if (q > 0) canvas.drawPath(_rough.path(scale: 8.5 * q, shift: middle), fill..color = splash);
    }
    if (s > 0.01) canvas.drawCircle(middle, 6 * s, fill..color = ink);
    state.drops.paint(canvas, ink);
  }

  @override
  bool shouldRepaint(_RadioPainter old) => true;
}

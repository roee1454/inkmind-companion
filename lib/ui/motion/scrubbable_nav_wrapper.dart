import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/display_look.dart';
import '../../theme/tactile_motion_config.dart';
import 'ink_live.dart';
import 'tactile_physics.dart';

/// The indicator of a [ScrubbableNavWrapper] as a blot of ink that flows from item to item, in the looks where the ink
/// itself moves ([InkLook.flows]). At rest it is the blot of an [InkBlotPainter] with the same numbers.
class InkMark {
  const InkMark({required this.color, required this.radius, this.rough = 1.2, this.seed = 5, this.fleck = false, this.dripWidth = 7});

  final Color color;
  final double radius;
  final double rough;
  final double seed;

  /// The small drop beside the blot (see [InkBlotPainter.fleck]).
  final bool fleck;

  /// In the lively look a drip runs off the blot once it has arrived; 0 for none.
  final double dripWidth;
}

/// A row of equal items (bottom bar, segmented control, tabs) that can be tapped, or pressed and scrubbed across.
///
/// One indicator sits behind the items and follows the finger 1:1: on a press it slides under the finger, then moves
/// with it, stretching with the finger's speed and gathering when it stops. It resists past the first and last item,
/// grows a little under the finger, gives a selection tick on every item it crosses and a light tick when it springs
/// onto the item it is released over, keeping the release speed (a flick lands one further).
///
/// The wrapper owns the pointer: the items are drawn by [builder] with the index to show as current (the one under
/// the finger while scrubbing), and their own tap handlers only serve the keyboard and screen readers.
///
/// ```dart
/// ScrubbableNavWrapper(
///   itemCount: 3,
///   selectedIndex: index,
///   onSelected: (i) => setState(() => index = i),
///   indicatorHeight: 36,
///   indicator: DecoratedBox(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8))),
///   builder: (context, current) => Row(children: [for (var i = 0; i < 3; i++) Expanded(child: Text('$i'))]),
/// )
/// ```
class ScrubbableNavWrapper extends StatefulWidget {
  const ScrubbableNavWrapper({
    super.key,
    required this.itemCount,
    required this.selectedIndex,
    required this.onSelected,
    required this.indicator,
    required this.indicatorHeight,
    required this.builder,
    this.mark,
    this.flex,
    this.indicatorWidth,
    this.indicatorTop,
    this.padding = EdgeInsets.zero,
    this.lift = true,
  });

  final int itemCount;

  /// The item the indicator rests on. When the parent ignores a pick (a "More" item that opens a sheet), the indicator
  /// goes back here. -1 when nothing is chosen: the indicator is not there until something is touched.
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// The look of the indicator; it is sized and moved for you.
  final Widget indicator;
  final double indicatorHeight;

  /// What takes the indicator's place where the ink itself moves; null keeps [indicator] in every look.
  final InkMark? mark;

  /// How wide the items are against each other, in reading order, when one needs more room than the rest; null when they
  /// are all as wide. The items of [builder] need the same shares. Not for a [mark].
  final List<double>? flex;

  /// Null: as wide as an item.
  final double? indicatorWidth;

  /// Distance from the top of the padded area; null centres it.
  final double? indicatorTop;

  /// The space around the items; the items share the rest, in reading order (right to left in Hebrew).
  final EdgeInsets padding;

  /// Off: the indicator keeps its height under the finger (a thin underline).
  final bool lift;

  final Widget Function(BuildContext context, int current) builder;

  @override
  State<ScrubbableNavWrapper> createState() => _ScrubbableNavWrapperState();
}

class _ScrubbableNavWrapperState extends State<ScrubbableNavWrapper> with TickerProviderStateMixin {
  // Positions are in items along the row, from its left: slot s spans [s, s + 1], however wide it is.
  late final _centre = SpringValue(this);
  // How far the indicator still lags behind the finger after a press; springs to 0, so it slides under the finger.
  late final _lag = SpringValue(this);
  // The stretch from the finger's speed while it is held.
  late final _stretch = SpringValue(this);
  late final _lift = SpringValue(this, 1);
  late final Listenable _motion = Listenable.merge([_centre.controller, _lag.controller, _stretch.controller, _lift.controller]);
  late final ValueNotifier<int> _current = ValueNotifier(widget.selectedIndex);
  final _velocity = SmoothedVelocity();
  late TactileMotionConfig _config;
  int? _pointer;
  Offset? _origin;
  double _finger = 0;
  late int _rested = widget.selectedIndex;
  double _itemWidth = 0;

  /// Where each slot starts, and where the last one ends, when they are not all as wide.
  List<double>? _edges;
  double _halfWidth = 0.5;
  bool _placed = false;
  Timer? _settleCheck;
  Timer? _still;

  // The ink of the indicator, where it moves by itself.
  late final _ink = InkClock(this, _stepInk);
  late final Listenable _inkMotion = Listenable.merge([_motion, _ink]);
  late InkLook _look;
  InkFlow? _flow;
  final _drops = InkDrops(gravity: 1500);
  InkRunner? _drip;
  double? _feedIn;

  @override
  void initState() {
    super.initState();
    _motion.addListener(_wakeInk);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _config = TactileMotionConfig.of(context);
    _look = DisplayScope.of(context).components;
    if (!_flows) {
      _flow = null;
      _drops.clear();
      _ink.stop();
    }
  }

  bool get _flows => widget.mark != null && _look.flows && !_reduced;

  void _wakeInk() {
    if (_flow != null) _ink.wake();
  }

  double get _headAt => widget.padding.left + _pixels(_centre.value + _lag.value);

  /// From items along the row to pixels, and back.
  double _pixels(double units) {
    final edges = _edges;
    if (edges == null) return units * _itemWidth;
    final slot = units.floor().clamp(0, widget.itemCount - 1);
    return edges[slot] + (units - slot) * (edges[slot + 1] - edges[slot]);
  }

  double _units(double pixels) {
    final edges = _edges;
    if (edges == null) return pixels / _itemWidth;
    var slot = 0;
    while (slot < widget.itemCount - 1 && pixels >= edges[slot + 1]) {
      slot++;
    }
    return slot + (pixels - edges[slot]) / (edges[slot + 1] - edges[slot]);
  }

  /// How wide the indicator is at rest here: as wide as the item, and in between two of them, in between.
  double _restWidthAt(double units) {
    final edges = _edges;
    if (edges == null || widget.indicatorWidth != null) return _halfWidth * 2 * _itemWidth;
    final at = (units - 0.5).clamp(0.0, widget.itemCount - 1.0), slot = math.min(at.floor(), widget.itemCount - 2);
    double width(int s) => edges[s + 1] - edges[s];
    return width(slot) + (width(slot + 1) - width(slot)) * (at - slot);
  }

  /// The blot for the size the indicator has now.
  InkFlow _flowFor(InkMark mark) {
    final size = Size(_halfWidth * 2 * _itemWidth, widget.indicatorHeight);
    final sheds = _look == InkLook.lively;
    final now = _flow;
    if (now != null && now.size == size && now.sheds == sheds) return now;
    _drip = sheds && mark.dripWidth > 0 ? InkRunner(x: 0, length: 9, width: mark.dripWidth, reach: 1.1, rest: 0) : null;
    return _flow = InkFlow(size: size, radius: mark.radius, rough: mark.rough, seed: mark.seed, at: _headAt, sheds: sheds);
  }

  bool _stepInk(double dt) {
    final flow = _flow;
    if (flow == null) return false;
    flow
      ..head = _headAt
      ..step(dt);
    final drip = _drip, wait = _feedIn;
    if (wait != null) {
      _feedIn = wait - dt;
      if (wait <= dt) {
        _feedIn = null;
        drip?.feed();
      }
    }
    if (drip != null) {
      final from = flow.size.height / 2 - 1;
      drip.step(
        dt,
        (below, radius) => _drops.add(
          InkFlight(flow.head, from + below, radius * 0.8, floor: (_) => from + 30, onLand: (d, y) => _drops.splat(d.x, y, d.radius)),
        ),
      );
    }
    _drops.step(dt);
    return !(flow.still && _drops.still && _feedIn == null && (drip?.still ?? true) && !_centre.isAnimating && !_lag.isAnimating);
  }

  @override
  void didUpdateWidget(ScrubbableNavWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedIndex != oldWidget.selectedIndex && _pointer == null) _settle(widget.selectedIndex);
  }

  @override
  void dispose() {
    _settleCheck?.cancel();
    _still?.cancel();
    _motion.removeListener(_wakeInk);
    _ink.dispose();
    _centre.dispose();
    _lag.dispose();
    _stretch.dispose();
    _lift.dispose();
    _current.dispose();
    super.dispose();
  }

  bool get _rtl => Directionality.of(context) == TextDirection.rtl;

  int _slotOf(int index) => _rtl ? widget.itemCount - 1 - index : index;

  int _indexAt(double units) => _slotOf((units.floor()).clamp(0, widget.itemCount - 1));

  /// With nothing chosen the indicator stays, out of sight, on the item it was on.
  double _centreOf(int index) => (index < 0 ? _centre.value.floor().clamp(0, widget.itemCount - 1) : _slotOf(index)) + 0.5;

  bool get _reduced => _config.navStretch == 0;

  /// The finger's place in item widths, with rubber-band resistance past the centres of the end items.
  double _fingerUnits(Offset local) {
    final x = _units(local.dx - widget.padding.left);
    final lo = 0.5, hi = widget.itemCount - 0.5;
    double give(double over) => _config.rubberBand(over * _itemWidth, _config.navEdgeOverdrag) / _itemWidth;
    if (x > hi) return hi + give(x - hi);
    if (x < lo) return lo + give(x - lo);
    return x;
  }

  /// Puts the indicator under the finger, 1:1. With reduced motion it steps from item to item instead.
  void _follow(double units) {
    _centre.value = _reduced ? _centreOf(_indexAt(units)) : units;
  }

  /// Stretches the indicator with the finger's speed, and lets it gather once the finger stops.
  void _stretchTo(double speed) {
    if (_reduced) return;
    final target = (speed.abs() / _config.stretchVelocity).clamp(0.0, _config.navStretch);
    _stretch.springTo(target, _config.spring(stiffnessFactor: 2.4, minDampingRatio: 0.8));
    _still?.cancel();
    _still = Timer(const Duration(milliseconds: 60), () {
      if (mounted) _stretch.springTo(0, _config.spring(stiffnessFactor: 1.6, minDampingRatio: 0.8));
    });
  }

  void _settle(int index, {double velocity = 0}) {
    final flow = _flow;
    if (flow != null) {
      final to = widget.padding.left + _pixels(_centreOf(index));
      if (_look == InkLook.lively && (index != _rested || (to - flow.head).abs() > 8)) _feedIn = 0.24;
      flow.sendOff(to);
    }
    _rested = index;
    _current.value = index;
    _still?.cancel();
    _lift.springTo(1, _config.spring(stiffnessFactor: 1.6));
    _stretch.springTo(0, _config.spring(stiffnessFactor: 1.6, minDampingRatio: 0.8));
    if (!_placed) return;
    // Fold the remaining lag into the position, then spring home keeping the release speed.
    final from = _centre.value + _lag.value;
    _lag.value = 0;
    _centre.value = from;
    _centre.springTo(_centreOf(index), _config.spring(stiffnessFactor: _config.navSettleStiffness), velocity: velocity);
  }

  void _down(PointerDownEvent e) {
    // A new touch takes over from one still held: the browser may drop a touch without ever reporting its end
    // (iOS hands it to a native gesture), and the bar must not stay stuck waiting for it.
    if (e.buttons & kPrimaryButton == 0 || _itemWidth <= 0) return;
    _pointer = e.pointer;
    _origin = globalOrigin(context);
    _velocity.reset();
    _velocity.add(Offset.zero, e.timeStamp);
    // A drop still hanging from the mark does not come along.
    _feedIn = null;
    _drip?.withdraw();
    final units = _finger = _fingerUnits(e.localPosition);
    _current.value = _indexAt(units);
    if (widget.lift) _lift.springTo(_config.navLift, _config.spring(stiffnessFactor: 2, minDampingRatio: 0.7));
    final was = _centre.value + _lag.value;
    _centre.stop();
    _follow(units);
    if (_reduced) {
      _lag.value = 0;
    } else {
      _lag.value = was - _centre.value;
      _lag.springTo(0, _config.spring(stiffnessFactor: _config.navCatchUpStiffness, minDampingRatio: 1));
    }
  }

  void _move(PointerMoveEvent e) {
    if (e.pointer != _pointer) return;
    final origin = globalOrigin(context);
    if (origin != null && _origin != null && (origin - _origin!).distance > 1) {
      _cancel();
      return;
    }
    _velocity.add(e.delta, e.timeStamp);
    final units = _finger = _fingerUnits(e.localPosition);
    final index = _indexAt(units);
    if (index != _current.value) {
      _current.value = index;
      TactileHaptics.selection();
    }
    _follow(units);
    _stretchTo(_velocity.value.dx);
  }

  void _up(PointerUpEvent e) {
    if (e.pointer != _pointer) return;
    _pointer = null;
    final speed = _velocity.value.dx;
    // The item under the finger, carried on by a little of the release speed: a flick lands one further.
    final projected = _finger + speed / _itemWidth * _config.navProjectionTime;
    final index = _indexAt(projected.clamp(0, widget.itemCount - 0.001));
    TactileHaptics.impact();
    _settle(index, velocity: _reduced ? 0 : speed / _itemWidth);
    if (index != widget.selectedIndex) widget.onSelected(index);
    // A pick the parent ignored (it opened something instead) sends the indicator home.
    _settleCheck?.cancel();
    _settleCheck = Timer(const Duration(milliseconds: 150), () {
      if (mounted && _pointer == null && _current.value != widget.selectedIndex) _settle(widget.selectedIndex);
    });
  }

  void _cancel() {
    _pointer = null;
    _settle(widget.selectedIndex);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final inner = box.maxWidth - widget.padding.horizontal;
      final itemWidth = inner / widget.itemCount;
      final half = (widget.indicatorWidth ?? itemWidth) / itemWidth / 2;
      if (itemWidth != _itemWidth || half != _halfWidth) {
        _itemWidth = itemWidth;
        _halfWidth = half;
        _edges = _edgesIn(inner);
        if (_pointer == null) {
          _centre.stop();
          _lag.stop();
          // Laying out: write the controllers without notifying, so nothing rebuilds during build.
          _centre.controller.value = _centreOf(_current.value);
          _lag.controller.value = 0;
        }
        _placed = true;
      }
      final mark = widget.mark;
      if (mark != null && _flows) {
        final flow = _flowFor(mark);
        if (_pointer == null && !_centre.isAnimating && !_ink.running) flow.jump(_headAt);
      }
      return MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: _down,
          onPointerMove: _move,
          onPointerUp: _up,
          onPointerCancel: (e) {
            if (e.pointer == _pointer) _cancel();
          },
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              if (mark != null && _flows)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(painter: InkFlowPainter(this, mark, _inkMotion)),
                  ),
                )
              else
                AnimatedBuilder(
                  animation: _motion,
                  builder: (context, child) => _indicator(child!),
                  child: ValueListenableBuilder<int>(
                    valueListenable: _current,
                    builder: (context, current, child) =>
                        AnimatedOpacity(opacity: current < 0 ? 0 : 1, duration: const Duration(milliseconds: 150), child: child),
                    child: widget.indicator,
                  ),
                ),
              Padding(
                padding: widget.padding,
                child: ValueListenableBuilder<int>(valueListenable: _current, builder: (context, current, _) => widget.builder(context, current)),
              ),
              // Above the items, so a press reaches the wrapper and not an item's own tap handler.
              const Positioned.fill(child: AbsorbPointer(child: SizedBox.expand())),
            ],
          ),
        ),
      );
    },
  );

  List<double>? _edgesIn(double width) {
    final flex = widget.flex;
    if (flex == null) return null;
    assert(flex.length == widget.itemCount && widget.mark == null);
    final shares = _rtl ? flex.reversed : flex, whole = flex.fold(0.0, (sum, f) => sum + f);
    var at = 0.0;
    return [0, for (final share in shares) at += width * share / whole];
  }

  Widget _indicator(Widget child) {
    final units = _centre.value + _lag.value, restWidth = _restWidthAt(units);
    // Held: stretched by the finger's speed. Let go: by its own speed on the way home.
    final stretch = _pointer != null
        ? _stretch.value
        : math.max(_stretch.value, (_centre.velocity.abs() * _itemWidth / _config.stretchVelocity).clamp(0.0, math.max(_config.navStretch, 0.0)));
    final width = restWidth * (1 + stretch);
    final left = widget.padding.left + _pixels(units) - width / 2;
    final squash = math.pow(restWidth / width, 0.45).toDouble().clamp(0.75, 1.2);
    final lift = _lift.value;
    final body = SizedBox(
      height: widget.indicatorHeight,
      child: Transform(alignment: Alignment.center, transform: Matrix4.diagonal3Values(lift, lift * squash, 1), child: child),
    );
    final top = widget.indicatorTop;
    if (top != null) return Positioned(left: left, width: width, top: widget.padding.top + top, height: widget.indicatorHeight, child: body);
    return Positioned(left: left, width: width, top: widget.padding.top, bottom: widget.padding.bottom, child: Center(child: body));
  }
}

/// Draws the flowing blot where the indicator is now, with what drips off it.
class InkFlowPainter extends CustomPainter {
  InkFlowPainter(this.state, this.mark, Listenable motion) : super(repaint: motion);

  final _ScrubbableNavWrapperState state;
  final InkMark mark;

  /// The middle of the mark along the row.
  @visibleForTesting
  double get at => state._headAt;

  /// How many drops are on their way down from it.
  @visibleForTesting
  int get dropping => state._drops.flights.length;

  @override
  void paint(Canvas canvas, Size size) {
    final flow = state._flow;
    if (flow == null) return;
    final w = state.widget, half = w.indicatorHeight / 2;
    final top = w.indicatorTop;
    final y = top != null ? w.padding.top + top + half : (w.padding.top + size.height - w.padding.bottom) / 2;
    flow.head = state._headAt;
    final lift = state._lift.value;
    final fill = Paint()..color = mark.color;
    canvas
      ..save()
      ..translate(flow.head, y)
      ..scale(lift)
      ..translate(-flow.head, 0);
    final drip = state._drip;
    if (drip != null && drip.current > 0.5) canvas.drawPath(drip.path(half - 1, at: flow.head, root: 5), fill);
    canvas.drawPath(flow.path(0), fill);
    if (mark.fleck) canvas.drawCircle(Offset(flow.head - flow.size.width / 2 - 3, half - 8), 1.8, fill);
    canvas
      ..restore()
      ..save()
      ..translate(0, y);
    state._drops.paint(canvas, mark.color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(InkFlowPainter old) => old.state != state || old.mark.color != mark.color || old.mark.radius != mark.radius;
}

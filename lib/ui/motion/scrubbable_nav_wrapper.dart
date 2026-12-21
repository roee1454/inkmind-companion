import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/tactile_motion_config.dart';
import 'tactile_physics.dart';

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
    this.indicator,
    required this.indicatorHeight,
    required this.builder,
    this.trackBuilder,
    this.indicatorWidth,
    this.indicatorTop,
    this.padding = EdgeInsets.zero,
    this.lift = true,
  }) : assert(indicator != null || trackBuilder != null);

  final int itemCount;

  /// The item the indicator rests on. When the parent ignores a pick (a "More" item that opens a sheet), the indicator
  /// goes back here.
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// The look of the indicator; it is sized and moved for you.
  final Widget? indicator;

  /// Instead of [indicator], for an indicator that is part of something longer than itself (a line that thickens where
  /// the indicator is): draws across the whole row, on every frame the indicator moves, given the indicator's centre
  /// (from the row's left edge), its width now and its width at rest.
  final Widget Function(BuildContext context, double centre, double width, double restWidth)? trackBuilder;
  final double indicatorHeight;

  /// Null: as wide as an item.
  final double? indicatorWidth;

  /// Distance from the top of the padded area; null centres it.
  final double? indicatorTop;

  /// The space around the items; the items share the rest equally, in reading order (right to left in Hebrew).
  final EdgeInsets padding;

  /// Off: the indicator keeps its height under the finger (a thin underline).
  final bool lift;

  final Widget Function(BuildContext context, int current) builder;

  @override
  State<ScrubbableNavWrapper> createState() => _ScrubbableNavWrapperState();
}

class _ScrubbableNavWrapperState extends State<ScrubbableNavWrapper> with TickerProviderStateMixin {
  // Positions are in item widths along the row, from its left: slot s spans [s, s + 1].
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
  double _itemWidth = 0;
  double _halfWidth = 0.5;
  bool _placed = false;
  Timer? _settleCheck;
  Timer? _still;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _config = TactileMotionConfig.of(context);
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

  double _centreOf(int index) => _slotOf(index) + 0.5;

  bool get _reduced => _config.navStretch == 0;

  /// The finger's place in item widths, with rubber-band resistance past the centres of the end items.
  double _fingerUnits(Offset local) {
    final x = (local.dx - widget.padding.left) / _itemWidth;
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
        if (_pointer == null) {
          _centre.stop();
          _lag.stop();
          // Laying out: write the controllers without notifying, so nothing rebuilds during build.
          _centre.controller.value = _centreOf(_current.value);
          _lag.controller.value = 0;
        }
        _placed = true;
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
              AnimatedBuilder(animation: _motion, builder: (context, child) => _indicator(context, child), child: widget.indicator),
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

  Widget _indicator(BuildContext context, Widget? child) {
    final restWidth = _halfWidth * 2 * _itemWidth;
    // Held: stretched by the finger's speed. Let go: by its own speed on the way home.
    final stretch = _pointer != null
        ? _stretch.value
        : math.max(_stretch.value, (_centre.velocity.abs() * _itemWidth / _config.stretchVelocity).clamp(0.0, math.max(_config.navStretch, 0.0)));
    final width = restWidth * (1 + stretch);
    final left = widget.padding.left + (_centre.value + _lag.value) * _itemWidth - width / 2;
    final track = widget.trackBuilder;
    if (track != null) return Positioned.fill(child: track(context, left + width / 2, width, restWidth));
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

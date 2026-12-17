import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/tactile_motion_config.dart';
import 'tactile_physics.dart';

/// A row of equal items (bottom bar, segmented control, tabs) that can be tapped, or pressed and scrubbed across.
///
/// One indicator sits behind the items and moves like a liquid: each of its two edges has its own spring, the leading
/// edge stiffer than the trailing one, so it stretches in the direction of travel and gathers when it stops. It
/// follows the finger at once, resists past the first and last item, grows a little under the finger, gives a
/// selection tick on every item it crosses and a light tick when it locks onto the item it is released over (with a
/// little of the release speed carried, so a flick lands one further).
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
    this.indicatorWidth,
    this.indicatorTop,
    this.padding = EdgeInsets.zero,
    this.lift = true,
  });

  final int itemCount;

  /// The item the indicator rests on. When the parent ignores a pick (a "More" item that opens a sheet), the indicator
  /// goes back here.
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// The look of the indicator; it is sized and moved for you.
  final Widget indicator;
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
  // Edges and finger positions are in item widths along the row, from its left: slot s spans [s, s + 1].
  late final _left = SpringValue(this);
  late final _right = SpringValue(this);
  late final _lift = SpringValue(this, 1);
  late final Listenable _motion = Listenable.merge([_left.controller, _right.controller, _lift.controller]);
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
    _left.dispose();
    _right.dispose();
    _lift.dispose();
    _current.dispose();
    super.dispose();
  }

  bool get _rtl => Directionality.of(context) == TextDirection.rtl;

  int _slotOf(int index) => _rtl ? widget.itemCount - 1 - index : index;

  int _indexAt(double units) => _slotOf((units.floor()).clamp(0, widget.itemCount - 1));

  double _centre(int index) => _slotOf(index) + 0.5;

  /// The finger's place in item widths, with rubber-band resistance past the centres of the end items.
  double _fingerUnits(Offset local) {
    final x = (local.dx - widget.padding.left) / _itemWidth;
    final lo = 0.5, hi = widget.itemCount - 0.5;
    double give(double over) => _config.rubberBand(over * _itemWidth, _config.navEdgeOverdrag) / _itemWidth;
    if (x > hi) return hi + give(x - hi);
    if (x < lo) return lo + give(x - lo);
    return x;
  }

  void _place(int index) {
    final c = _centre(index);
    _left.value = c - _halfWidth;
    _right.value = c + _halfWidth;
  }

  /// Both edges chase the finger; the edge in front is stiffer, so the indicator stretches toward where it goes.
  void _chase(double units, double velocity) {
    final reduced = _config.navStretch == 0;
    if (reduced) {
      _place(_indexAt(units));
      return;
    }
    final towardRight = velocity >= 0;
    final lead = _config.spring(stiffnessFactor: _config.navLeadStiffness, minDampingRatio: 0.72);
    final trail = _config.spring(stiffnessFactor: _config.navTrailStiffness, minDampingRatio: 0.72);
    _left.springTo(units - _halfWidth, towardRight ? trail : lead);
    _right.springTo(units + _halfWidth, towardRight ? lead : trail);
  }

  void _settle(int index) {
    _current.value = index;
    _lift.springTo(1, _config.spring(stiffnessFactor: 1.6));
    if (!_placed) return;
    final c = _centre(index);
    final towardRight = c > (_left.value + _right.value) / 2;
    final fast = _config.spring(stiffnessFactor: 1.8, minDampingRatio: 0.62);
    final slow = _config.spring(minDampingRatio: 0.62);
    _left.springTo(c - _halfWidth, towardRight ? slow : fast);
    _right.springTo(c + _halfWidth, towardRight ? fast : slow);
  }

  void _down(PointerDownEvent e) {
    if (_pointer != null || e.buttons & kPrimaryButton == 0 || _itemWidth <= 0) return;
    _pointer = e.pointer;
    _origin = globalOrigin(context);
    _velocity.reset();
    _velocity.add(Offset.zero, e.timeStamp);
    final units = _finger = _fingerUnits(e.localPosition);
    _current.value = _indexAt(units);
    if (widget.lift) _lift.springTo(_config.navLift, _config.spring(stiffnessFactor: 2, minDampingRatio: 0.7));
    _chase(units, 0);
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
    _chase(units, _velocity.value.dx);
  }

  void _up(PointerUpEvent e) {
    if (e.pointer != _pointer) return;
    _pointer = null;
    // The item under the finger, carried on by a little of the release speed: a flick lands one further.
    final projected = _finger + _velocity.value.dx / _itemWidth * _config.navProjectionTime;
    final index = _indexAt(projected.clamp(0, widget.itemCount - 0.001));
    TactileHaptics.impact();
    _settle(index);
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
          _left.stop();
          _right.stop();
          // Laying out: write the controllers without notifying, so nothing rebuilds during build.
          final c = _centre(_current.value);
          _left.controller.value = c - half;
          _right.controller.value = c + half;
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
              AnimatedBuilder(animation: _motion, builder: (context, child) => _indicator(child!), child: widget.indicator),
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

  Widget _indicator(Widget child) {
    final restWidth = _halfWidth * 2 * _itemWidth;
    var left = widget.padding.left + _left.value * _itemWidth;
    var width = (_right.value - _left.value) * _itemWidth;
    // Never wider than the stretch allows, never thinner than half its rest width.
    final maxWidth = restWidth * (1 + math.max(_config.navStretch, 0.0)) + 0.001;
    if (width > maxWidth) {
      left += (width - maxWidth) / 2;
      width = maxWidth;
    }
    width = math.max(width, restWidth * 0.5);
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

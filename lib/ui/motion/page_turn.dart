import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../app_desk.dart';
import 'ink_live.dart';
import 'ink_pull.dart';
import 'tactile_physics.dart';

/// Something that has one before it and one after it (a week, a month): a finger pulls the next one in beside it, and
/// letting go turns to it or springs back. The next one comes from the end of the line, which in Hebrew is the left.
///
/// It answers a finger only: it stands beside a "previous" and a "next" button, which a mouse and a screen reader use.
class PageTurn extends StatefulWidget {
  const PageTurn({super.key, required this.onTurn, required this.page, this.gutter = 0});

  /// Told -1 or 1 once the page beside has come to its place. It must show from then on as page 0.
  final ValueChanged<int> onTurn;

  /// The page that stands [offset] from the one shown: -1, 0 or 1.
  final Widget Function(BuildContext context, int offset) page;

  /// How far it is held in from the edges of the screen; the pages come from behind the edge.
  final double gutter;

  @override
  State<PageTurn> createState() => _PageTurnState();
}

class _PageTurnState extends State<PageTurn> with SingleTickerProviderStateMixin {
  late final _clock = InkClock(this, _step);
  final _spring = InkSpring(0, stiffness: 340, damping: 1);
  double _x = 0;
  bool _held = false;
  int _turning = 0;

  double get _width => (context.size?.width ?? 0) + widget.gutter * 2;

  /// Which way the next page comes from: a finger moving right brings it in Hebrew.
  int get _dir => Directionality.of(context) == TextDirection.rtl ? 1 : -1;

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  void _start(DragStartDetails d) {
    // Caught on its way: a turn that was decided is done at once, and the finger pulls from there.
    if (_turning != 0) {
      final left = _x - _turning * _dir * _width;
      _turn();
      _x = left;
    }
    setState(() => _held = true);
  }

  void _update(DragUpdateDetails d) => setState(() => _x = (_x + d.delta.dx).clamp(-_width, _width));

  void _end(double velocity) {
    if (!_held) return;
    final far = _x.abs() > _width * 0.32 && velocity * _x.sign > -300, thrown = velocity.abs() > 420 && velocity.sign == _x.sign;
    _turning = far || thrown ? (_x.sign * _dir).toInt() : 0;
    if (_turning != 0) TactileHaptics.selection();
    _spring
      ..x = _x
      ..velocity = velocity
      ..to = _x.sign * (_turning == 0 ? 0 : _width);
    setState(() => _held = false);
    _clock.wake();
  }

  void _turn() {
    final by = _turning;
    _turning = 0;
    _x = 0;
    _spring.jump(0);
    if (by != 0) widget.onTurn(by);
  }

  bool _step(double dt) {
    if (_held) return false;
    _spring.step(dt);
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final there = still || (_spring.to - _spring.x).abs() < 0.7 || _spring.to != 0 && _spring.x.abs() >= _spring.to.abs();
    setState(() => there ? _turn() : _x = _spring.x);
    return !there;
  }

  @override
  Widget build(BuildContext context) {
    final beside = _x == 0 ? 0 : (_x.sign * _dir).toInt();
    return RawGestureDetector(
      gestures: {
        if (!context.onDesk)
          InnerDragRecognizer: GestureRecognizerFactoryWithHandlers<InnerDragRecognizer>(
            () => InnerDragRecognizer(margin: 20, debugOwner: this),
            (r) => r
              ..screen = MediaQuery.sizeOf(context).width
              ..onStart = _start
              ..onUpdate = _update
              ..onEnd = ((d) => _end(d.velocity.pixelsPerSecond.dx))
              ..onCancel = (() => _end(0)),
          ),
      },
      behavior: HitTestBehavior.opaque,
      child: _Track(
        x: _x,
        gutter: widget.gutter,
        children: [
          KeyedSubtree(key: const ValueKey(0), child: widget.page(context, 0)),
          if (beside != 0) KeyedSubtree(key: const ValueKey(1), child: ExcludeSemantics(child: IgnorePointer(child: widget.page(context, beside)))),
        ],
      ),
    );
  }
}

/// The page shown and the one that comes in beside it. As high as the first at the start and as the second at the end.
class _Track extends MultiChildRenderObjectWidget {
  const _Track({required this.x, required this.gutter, required super.children});

  final double x;
  final double gutter;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTrack(x, gutter);

  @override
  void updateRenderObject(BuildContext context, _RenderTrack renderObject) => renderObject.set(x, gutter);
}

class _TrackSlot extends ContainerBoxParentData<RenderBox> {}

class _RenderTrack extends RenderBox with ContainerRenderObjectMixin<RenderBox, _TrackSlot>, RenderBoxContainerDefaultsMixin<RenderBox, _TrackSlot> {
  _RenderTrack(this._x, this._gutter);

  double _x;
  double _gutter;

  void set(double x, double gutter) {
    if (x == _x && gutter == _gutter) return;
    _x = x;
    _gutter = gutter;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TrackSlot) child.parentData = _TrackSlot();
  }

  @override
  void performLayout() {
    final page = BoxConstraints.tightFor(width: constraints.maxWidth), step = constraints.maxWidth + _gutter * 2;
    final shown = firstChild!..layout(page, parentUsesSize: true);
    (shown.parentData! as _TrackSlot).offset = Offset(_x, 0);
    var height = shown.size.height;
    final beside = childAfter(shown);
    if (beside != null) {
      beside.layout(page, parentUsesSize: true);
      (beside.parentData! as _TrackSlot).offset = Offset(_x - _x.sign * step, 0);
      height += (beside.size.height - height) * math.min(1, _x.abs() / step);
    }
    size = constraints.constrain(Size(constraints.maxWidth, height));
  }

  @override
  double computeMaxIntrinsicHeight(double width) => firstChild?.getMaxIntrinsicHeight(width) ?? 0;

  @override
  double computeMinIntrinsicHeight(double width) => firstChild?.getMinIntrinsicHeight(width) ?? 0;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_x == 0) return defaultPaint(context, offset);
    final view = Rect.fromLTRB(-_gutter, 0, size.width + _gutter, size.height);
    layer = context.pushClipRect(needsCompositing, offset, view, defaultPaint, oldLayer: layer as ClipRectLayer?);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) => defaultHitTestChildren(result, position: position);
}

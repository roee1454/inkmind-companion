import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import 'ink_live.dart';

/// That a message came in just now, and how. What shows it plays its entrance once, when it is first built.
class MessageArrival {
  const MessageArrival({this.after = 0, this.from, this.room = 0});

  /// Seconds until its turn: of several that came together each waits for the one before it.
  final double after;

  /// The bubble of the bot's typing, which turns into the message; null for a message that comes by itself.
  final Size? from;

  /// How much room it has already: that of the bubble it comes [from], with what is around it.
  final double room;

  static MessageArrival? of(BuildContext context) => context.getInheritedWidgetOfExactType<_ArrivalScope>()?.arrival;
}

class _ArrivalScope extends InheritedWidget {
  const _ArrivalScope({required this.arrival, required super.child});

  final MessageArrival? arrival;

  /// Only whoever is built with it asks.
  @override
  bool updateShouldNotify(_ArrivalScope old) => false;
}

/// The room a message takes in its conversation. One that just arrived takes it within a moment instead of at once, so
/// what stands above glides up; one that [leaves] gives it back.
class MessageRoom extends StatefulWidget {
  const MessageRoom({super.key, this.arrival, this.leaves = false, this.onLeft, required this.child});

  /// Null for a message that was there already. Looked at once.
  final MessageArrival? arrival;
  final bool leaves;
  final VoidCallback? onLeft;
  final Widget child;

  @override
  State<MessageRoom> createState() => _MessageRoomState();
}

class _MessageRoomState extends State<MessageRoom> with SingleTickerProviderStateMixin {
  late final _clock = InkClock(this, _step)..addListener(() => setState(() {}));
  final _share = InkSpring(1, stiffness: 400, damping: 0.92);
  late final double _from = widget.arrival?.room ?? 0;
  double _wait = 0;
  bool _seen = false;

  bool get _calm => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_seen) return;
    _seen = true;
    final arrival = widget.arrival;
    if (arrival == null || _calm) return;
    _wait = arrival.after;
    _share
      ..jump(0)
      ..to = 1;
    _clock.wake();
  }

  @override
  void didUpdateWidget(MessageRoom old) {
    super.didUpdateWidget(old);
    if (old.leaves == widget.leaves) return;
    _share.to = widget.leaves ? 0 : 1;
    if (_calm) _share.jump(_share.to);
    _clock.wake();
  }

  bool _step(double dt) {
    if ((_wait -= dt) > 0) return true;
    _share.step(dt);
    if ((_share.to - _share.x).abs() > 0.002 || _share.velocity.abs() > 0.05) return true;
    _share.jump(_share.to);
    if (widget.leaves) widget.onLeft?.call();
    return false;
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _ArrivalScope(
    arrival: widget.arrival,
    child: _Room(
      share: _share.x,
      from: _from,
      child: widget.leaves ? Opacity(opacity: _share.x.clamp(0.0, 1.0), child: widget.child) : widget.child,
    ),
  );
}

class _Room extends SingleChildRenderObjectWidget {
  const _Room({required this.share, required this.from, super.child});

  final double share;
  final double from;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderRoom(share, from);

  @override
  void updateRenderObject(BuildContext context, _RenderRoom render) => render
    ..share = share
    ..from = from;
}

/// As high as [_share] of the way from [_from] to its child. The child stands on its lower edge.
class _RenderRoom extends RenderShiftedBox {
  _RenderRoom(this._share, this._from) : super(null);

  double _share;
  set share(double value) {
    if (value == _share) return;
    _share = value;
    markNeedsLayout();
  }

  double _from;
  set from(double value) {
    if (value == _from) return;
    _from = value;
    markNeedsLayout();
  }

  double _high(double child) => _share == 1 ? child : math.max(0, inkLerp(_from, child, _share));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final size = child?.getDryLayout(constraints) ?? Size.zero;
    return constraints.constrain(Size(size.width, _high(size.height)));
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(constraints, parentUsesSize: true);
    size = constraints.constrain(Size(child.size.width, _high(child.size.height)));
    (child.parentData! as BoxParentData).offset = Offset(0, size.height - child.size.height);
  }
}

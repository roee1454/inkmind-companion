import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import 'ink_live.dart';

/// Room over a whole page for drops that leave one of its parts and land on another: a message lets go of a drop that
/// falls into the composer. The place they land on is an [InkFloor] anywhere inside.
///
/// Only the liveliest look has it; elsewhere [InkStageState.fall] says no, and what waits for the drop comes at once.
class InkStage extends StatefulWidget {
  const InkStage({super.key, required this.child});

  final Widget child;

  static InkStageState? of(BuildContext context) => context.getInheritedWidgetOfExactType<_InkStageScope>()?.stage;

  @override
  State<InkStage> createState() => InkStageState();
}

class InkStageState extends State<InkStage> with SingleTickerProviderStateMixin {
  late final _clock = InkClock(this, (dt) {
    _drops.step(dt);
    return !_drops.still;
  });
  final _drops = InkDrops(gravity: 2100);
  BuildContext? _floor;
  (BuildContext, double)? _ledge;

  bool get _wet => DisplayScope.of(context).components == InkLook.lively && !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);

  Offset? _here(Offset global) {
    final box = context.findRenderObject();
    return box is RenderBox && box.attached ? box.globalToLocal(global) : null;
  }

  /// A few small drops thrown up at [at] (a place on the screen).
  void spray(Offset at, Color color) {
    final p = _here(at);
    if (p == null || !_wet) return;
    _drops.spray(p.dx, p.dy, 14, 6, color: color, floor: (_) => p.dy + 34);
    _clock.wake();
  }

  /// A drop falls from [at] to the floor and splashes there; then [onLand]. False when nothing falls here.
  bool fall(Offset at, Color color, VoidCallback onLand) {
    final p = _here(at), floor = _floor?.findRenderObject();
    if (p == null || !_wet || floor is! RenderBox || !floor.attached) return false;
    final y = _here(floor.localToGlobal(Offset.zero))!.dy + 2;
    if (y < p.dy + 20) return false;
    _drops.add(
      InkFlight(
        p.dx,
        p.dy,
        13,
        color: color,
        vy: -120,
        tail: 0.9,
        floor: (_) => y,
        onLand: (d, _) {
          _drops
            ..splat(d.x, y, 17, color: color)
            ..spray(d.x, y - 2, 11, 5, color: color, floor: (_) => y + 2);
          if (mounted) onLand();
        },
      ),
    );
    _clock.wake();
    return true;
  }

  /// A small drop that comes off something at [at]: ink that is left over. It lands on the first thing under it, an
  /// [InkLedge] or the floor.
  void drip(Offset at, Color color, double radius) {
    final p = _here(at), ledge = _ledge?.$1.findRenderObject(), floor = _floor?.findRenderObject();
    if (p == null || !_wet || floor is! RenderBox || !floor.attached) return;
    final stops = ledge is RenderBox && ledge.attached && ledge.size.height > 0;
    final y = _here((stops ? ledge : floor).localToGlobal(Offset(0, stops ? _ledge!.$2 : 0)))!.dy + 1;
    if (y < p.dy) return;
    _drops.add(InkFlight(p.dx, p.dy, radius, color: color, vy: 30, tail: 1, floor: (_) => y, onLand: (d, _) => _drops.splat(d.x, y, radius * 1.5, color: color)));
    _clock.wake();
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _InkStageScope(
    stage: this,
    child: Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(child: RepaintBoundary(child: CustomPaint(painter: _StagePainter(this)))),
        ),
      ],
    ),
  );
}

class _InkStageScope extends InheritedWidget {
  const _InkStageScope({required this.stage, required super.child});

  final InkStageState stage;

  @override
  bool updateShouldNotify(_InkStageScope old) => false;
}

class _StagePainter extends CustomPainter {
  _StagePainter(this.stage) : super(repaint: stage._clock);

  final InkStageState stage;

  @override
  void paint(Canvas canvas, Size size) => stage._drops.paint(canvas, Palette.navy900);

  @override
  bool shouldRepaint(_StagePainter old) => false;
}

/// Where the drops of the [InkStage] around it land: on the top edge of [child].
class InkFloor extends StatefulWidget {
  const InkFloor({super.key, required this.child});

  final Widget child;

  @override
  State<InkFloor> createState() => _InkFloorState();
}

class _InkFloorState extends State<InkFloor> {
  InkStageState? _stage;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stage = InkStage.of(context)?.._floor = context;
  }

  @override
  void dispose() {
    if (_stage?._floor == context) _stage?._floor = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// What may stand between the messages and the [InkFloor], and stops the small drops while there is something in it:
/// [inset] under its top edge.
class InkLedge extends StatefulWidget {
  const InkLedge({super.key, required this.inset, required this.child});

  final double inset;
  final Widget child;

  @override
  State<InkLedge> createState() => _InkLedgeState();
}

class _InkLedgeState extends State<InkLedge> {
  InkStageState? _stage;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stage = InkStage.of(context)?.._ledge = (context, widget.inset);
  }

  @override
  void dispose() {
    if (_stage?._ledge?.$1 == context) _stage?._ledge = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/motion/tactile_physics.dart' show TactileHaptics;

/// The examples of one group (four looks of the components) take turns: the chosen one ([first]) plays, then the others one
/// by one, again and again while the group is on the screen. Never two at a time on the whole page, so the eye can
/// compare: groups that are both on the screen take turns too. One that is tapped plays at once
/// ([ExampleGroupState.play]). While the page is scrolled everything holds still, so the scroll has the device to itself.
class ExampleGroup extends StatefulWidget {
  const ExampleGroup({super.key, required this.child, this.first});

  final Widget child;
  final Object? first;

  static ExampleGroupState of(BuildContext context) => context.getInheritedWidgetOfExactType<_GroupScope>()!.group;

  @override
  State<ExampleGroup> createState() => ExampleGroupState();
}

class ExampleGroupState extends State<ExampleGroup> {
  static const _first = Duration(milliseconds: 600);
  static const _between = Duration(milliseconds: 500);

  /// How often it looks whether it is on the screen again, or whether there is something to play.
  static const _again = Duration(seconds: 1);

  /// How often it looks whether another group is done; sooner than that one goes on.
  static const _soon = Duration(milliseconds: 200);

  /// The group that plays, and the ones that wait for it, the longest waiting first.
  static ExampleGroupState? _busy;
  static final _waiting = <ExampleGroupState>[];

  final _stages = <_ExampleStageState>[];
  final _playing = ValueNotifier<Object?>(null);
  Object? _last;
  Timer? _next;
  bool _shown = true;
  ValueListenable<bool>? _scrolling;

  @override
  void initState() {
    super.initState();
    _playing.addListener(_mark);
    _next = Timer(_first, _turn);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Off while another page or a full-size preview covers this one.
    _shown = TickerMode.valuesOf(context).enabled && (ModalRoute.isCurrentOf(context) ?? true);
    if (!_shown) SchedulerBinding.instance.addPostFrameCallback((_) => _stop());
    _scrolling = Scrollable.maybeOf(context)?.position.isScrollingNotifier;
  }

  @override
  void dispose() {
    if (_busy == this) _busy = null;
    _waiting.remove(this);
    _next?.cancel();
    _playing.dispose();
    super.dispose();
  }

  /// The id of the example that plays now.
  @visibleForTesting
  Object? get playing => _playing.value;

  void _mark() {
    if (_playing.value != null) {
      _busy = this;
    } else if (_busy == this) {
      _busy = null;
    }
  }

  /// Plays the example with this id now, whatever else is playing.
  void play(Object id) {
    if (_busy != this) _busy?._yield();
    _waiting.remove(this);
    _next?.cancel();
    _last = id;
    if (_playing.value == id) _playing.value = null;
    _playing.value = id;
  }

  void _stop() {
    if (!mounted || _shown) return;
    _waiting.remove(this);
    if (_playing.value == null) return;
    _playing.value = null;
    _next?.cancel();
    _next = Timer(_again, _turn);
  }

  void _yield() => _done(_playing.value!);

  void _done(Object id) {
    if (_playing.value != id) return;
    _playing.value = null;
    _next?.cancel();
    _next = Timer(_between, _turn);
  }

  void _turn() {
    if (!mounted) return;
    final id = _shown && _onScreen ? _following : null;
    if (id == null) {
      _waiting.remove(this);
      _next = Timer(_again, _turn);
      return;
    }
    if (!_waiting.contains(this)) _waiting.add(this);
    if (_busy != null && !_busy!._onScreen) _busy!._yield();
    if (_busy == null && _waiting.first == this && !(_scrolling?.value ?? false)) return play(id);
    _next = Timer(_soon, _turn);
  }

  /// Which example is next; null when none here plays by itself.
  Object? get _following {
    // Before the first turn: one before the first.
    final first = _last == null;
    final from = _stages.indexWhere((s) => s.widget.id == (first ? widget.first : _last)) + (first ? _stages.length - 1 : 0);
    for (var k = 1; k <= _stages.length; k++) {
      final stage = _stages[(from + k) % _stages.length];
      if (!stage.widget.quiet) return stage.widget.id;
    }
    return null;
  }

  /// At least half of it, or half a screen of it, can be seen.
  bool get _onScreen {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return false;
    final screen = MediaQuery.sizeOf(context).height, top = box.localToGlobal(Offset.zero).dy;
    final seen = math.min(screen, top + box.size.height) - math.max(0, top);
    return seen >= math.min(box.size.height, screen) / 2;
  }

  @override
  Widget build(BuildContext context) => _GroupScope(group: this, child: widget.child);
}

class _GroupScope extends InheritedWidget {
  const _GroupScope({required this.group, required super.child});

  final ExampleGroupState group;

  @override
  bool updateShouldNotify(_GroupScope old) => false;
}

/// One touch of an example's script: [at] seconds from its start a finger comes down [where] (in the stage's
/// coordinates; null skips it), and lets go [hold] seconds later.
class ExampleTouch {
  const ExampleTouch(this.at, this.where, {this.hold = 0.14});

  final double at;
  final Offset? Function(RenderBox stage) where;
  final double hold;

  /// In the middle of the widget with this key.
  static Offset? Function(RenderBox stage) on(GlobalKey key) => (stage) {
    final box = key.currentContext?.findRenderObject();
    return box is RenderBox && box.hasSize ? box.localToGlobal(box.size.center(Offset.zero), ancestor: stage) : null;
  };
}

/// A small stage with real components on it, in the look that choosing the example gives, and a finger that touches them
/// by itself ([script]) when it is this example's turn in its [ExampleGroup].
///
/// What is on it is laid out for at least [minWidth] and drawn smaller when there is less room.
class ExampleStage extends StatefulWidget {
  const ExampleStage({
    super.key,
    required this.id,
    required this.look,
    required this.width,
    required this.minWidth,
    required this.height,
    required this.script,
    required this.length,
    required this.builder,
    this.quiet = false,
    this.startsOver = false,
  });

  final Object id;
  final DisplayLook look;

  /// The room it has, and what its content is laid out for.
  final double width;
  final double minWidth;
  final double height;

  final List<ExampleTouch> script;

  /// Seconds until it is the next example's turn.
  final double length;

  final Widget Function(BuildContext context, bool playing) builder;

  /// It does not play by itself, only when chosen: it moves, and the app around it was asked to stand still.
  final bool quiet;

  /// The script ends somewhere else than it began; afterwards the content is built anew.
  final bool startsOver;

  @override
  State<ExampleStage> createState() => _ExampleStageState();
}

class _ExampleStageState extends State<ExampleStage> with SingleTickerProviderStateMixin {
  /// The finger shows this long before it touches.
  static const _coming = 0.2;

  late final Ticker _ticker = createTicker(_tick);
  late ExampleGroupState _group;
  final _stage = GlobalKey();
  final _shown = ValueNotifier<({Offset at, bool down, bool seen})>((at: Offset.zero, down: false, seen: false));

  bool _playing = false;
  Duration _was = Duration.zero;
  double _time = 0;
  int _step = 0;
  PretendFinger? _finger;
  int _run = 0;

  @override
  void initState() {
    super.initState();
    _group = ExampleGroup.of(context);
    _group._stages.add(this);
    _group._playing.addListener(_turned);
  }

  @override
  void dispose() {
    _group._playing.removeListener(_turned);
    _group._stages.remove(this);
    // What it touched is gone already, so there is nobody to tell.
    _finger = null;
    _ticker.dispose();
    _shown.dispose();
    super.dispose();
  }

  void _turned() {
    final mine = _group._playing.value == widget.id;
    if (mine == _playing) return;
    if (mine) {
      _was = Duration.zero;
      _time = 0;
      _step = 0;
      _ticker.start();
    } else {
      _ticker.stop();
      _finger?.cancel();
      _finger = null;
      _shown.value = (at: _shown.value.at, down: false, seen: false);
    }
    setState(() {
      _playing = mine;
      if (!mine && widget.startsOver && _time > 0) _run++;
    });
  }

  void _tick(Duration now) {
    if (_group._scrolling?.value ?? false) {
      _was = now;
      return;
    }
    _time += math.min((now - _was).inMicroseconds / Duration.microsecondsPerSecond, 0.1);
    _was = now;
    final stage = _stage.currentContext?.findRenderObject();
    if (stage is! RenderBox || !stage.hasSize) return;
    if (_step >= widget.script.length) {
      if (_time >= widget.length) _group._done(widget.id);
      return;
    }
    final touch = widget.script[_step];
    if (_time < touch.at - _coming) return;
    final where = touch.where(stage);
    if (where == null) {
      _step++;
      return;
    }
    if (_finger == null) {
      if (_time < touch.at) {
        _shown.value = (at: where, down: false, seen: true);
      } else {
        _shown.value = (at: where, down: true, seen: true);
        _finger = PretendFinger(stage)..down(where, now);
      }
    } else if (_time >= touch.at + touch.hold) {
      _step++;
      _finger!.up(now);
      _finger = null;
      _shown.value = (at: where, down: false, seen: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scale = math.min(1.0, widget.width / widget.minWidth);
    final size = Size(widget.width / scale, widget.height);
    final stage = SizedBox(
      width: widget.width,
      height: size.height * scale,
      child: ClipRect(
        child: FittedBox(
          fit: BoxFit.fill,
          child: SizedBox.fromSize(
            size: size,
            child: MediaQuery(
              // A small screen of its own.
              data: MediaQuery.of(context).copyWith(
                size: size,
                padding: EdgeInsets.zero,
                viewPadding: EdgeInsets.zero,
                viewInsets: EdgeInsets.zero,
                textScaler: TextScaler.noScaling,
              ),
              child: DisplayScope(
                look: widget.look,
                child: Stack(
                  children: [
                    Positioned.fill(
                      key: _stage,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        layoutBuilder: (current, previous) => Stack(fit: StackFit.expand, children: [...previous, ?current]),
                        child: KeyedSubtree(
                          key: ValueKey(_run),
                          child: Builder(builder: (context) => widget.builder(context, _playing)),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: ValueListenableBuilder(valueListenable: _shown, builder: (_, finger, _) => _FingerDot(finger)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // Painted by itself: what plays does not have the others painted again.
    return RepaintBoundary(
      child: ValueListenableBuilder(
        valueListenable: _group._scrolling ?? const AlwaysStoppedAnimation(false),
        builder: (_, scrolling, child) => TickerMode(enabled: !scrolling, child: child!),
        child: stage,
      ),
    );
  }
}

/// Where the example's finger is: a soft round mark that closes in as it touches.
class _FingerDot extends StatelessWidget {
  const _FingerDot(this.finger);

  final ({Offset at, bool down, bool seen}) finger;

  static const _size = 34.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return CustomSingleChildLayout(
      delegate: _At(finger.at - const Offset(_size / 2, _size / 2)),
      child: AnimatedOpacity(
        opacity: finger.seen ? 1 : 0,
        duration: const Duration(milliseconds: 160),
        child: AnimatedScale(
          scale: finger.down ? 0.82 : (finger.seen ? 1 : 1.2),
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          child: Container(
            width: _size,
            height: _size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: c.borderFocus.withValues(alpha: 0.24),
              border: Border.all(color: c.borderFocus.withValues(alpha: 0.7), width: Strokes.thick),
            ),
          ),
        ),
      ),
    );
  }
}

class _At extends SingleChildLayoutDelegate {
  const _At(this.offset);

  final Offset offset;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) => constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) => offset;

  @override
  bool shouldRelayout(_At old) => old.offset != offset;
}

/// A finger only the components inside one box feel. They get the same events a real one gives them, so they answer the
/// way they always do; nothing around the box does, and the device gives no haptics.
class PretendFinger {
  PretendFinger(this.box);

  final RenderBox box;

  /// Far from the numbers real pointers get.
  static int _count = 1 << 24;

  final int _pointer = _count++;
  final _path = <HitTestEntry>[];
  Offset _at = Offset.zero;
  bool _touching = false;

  void down(Offset at, Duration time) {
    final here = Matrix4.tryInvert(box.getTransformTo(null));
    if (here == null) return;
    _at = box.localToGlobal(at);
    final result = BoxHitTestResult();
    result.addWithRawTransform(transform: here, position: _at, hitTest: (result, local) => box.hitTest(result, position: local));
    _path
      ..clear()
      ..addAll(result.path);
    _touching = true;
    _send(PointerDownEvent(pointer: _pointer, position: _at, timeStamp: time));
  }

  void up(Duration time) => _end(PointerUpEvent(pointer: _pointer, position: _at, timeStamp: time));

  void cancel() => _end(PointerCancelEvent(pointer: _pointer, position: _at));

  void _end(PointerEvent event) {
    if (!_touching) return;
    _touching = false;
    _send(event);
  }

  void _send(PointerEvent event) => TactileHaptics.silently(() {
    for (final entry in _path) {
      entry.target.handleEvent(event.transformed(entry.transform), entry);
    }
    // What the binding does for a real pointer after the hit path: the recognizers' own route, and their arena.
    GestureBinding.instance.handleEvent(event, HitTestEntry(GestureBinding.instance));
  });
}

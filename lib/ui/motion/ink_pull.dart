import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../app_desk.dart';
import '../app_glyph.dart';
import 'ink_live.dart';
import 'ink_mesh.dart';
import 'ink_soft.dart' show inkFlows;
import 'ink_spill.dart';
import 'tactile_physics.dart';

/// One thing a pulled row does.
class PullAction {
  const PullAction({required this.label, required this.icon, required this.onDone, this.leaves = false, this.early = false});

  /// One or two words: they stand under the icon on the ink.
  final String label;
  final AppGlyph icon;

  /// Runs once the row has shown that it was done: back in its place, or gone.
  final VoidCallback onDone;

  /// The row goes off the screen with it and its place closes (it is put away).
  final bool leaves;

  /// Runs while the row is still on its way back, so that what changed on it is seen landing.
  final bool early;
}

/// Holds the rows of one list together: one of them is open at a time, and scrolling or a tap on another row closes it.
class PullGroup extends StatefulWidget {
  const PullGroup({super.key, required this.child});

  final Widget child;

  @override
  State<PullGroup> createState() => _PullGroupState();
}

class _PullGroupState extends State<PullGroup> {
  final _open = ValueNotifier<_AppPullRowState?>(null);

  void _opened(_AppPullRowState row) {
    if (_open.value != row) _open.value?._close();
    _open.value = row;
  }

  void _closed(_AppPullRowState row) {
    if (_open.value == row) _open.value = null;
  }

  bool _onScroll(ScrollStartNotification n) {
    if (n.metrics.axis == Axis.vertical) _open.value?._close();
    return false;
  }

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _PullGroupScope(
    group: this,
    child: NotificationListener<ScrollStartNotification>(onNotification: _onScroll, child: widget.child),
  );
}

class _PullGroupScope extends InheritedWidget {
  const _PullGroupScope({required this.group, required super.child});

  final _PullGroupState group;

  @override
  bool updateShouldNotify(_PullGroupScope old) => old.group != group;
}

/// A row that is pulled aside to act on it. The row is paper lying on ink: pulled away it lifts, and the ink under it
/// comes after the finger with the actions written on it. Let go early the row closes, or stays open on its actions; past
/// the middle of the screen the outer ink swallows the inner one, and letting go does the first action of that side.
///
/// In the look without ink the actions are flat blocks. With less motion everything stands where the finger puts it.
/// It answers a finger only; on a computer the same actions belong in a menu and in buttons.
class AppPullRow extends StatefulWidget {
  const AppPullRow({super.key, this.left = const [], this.right = const [], required this.child}) : assert(left.length <= 2 && right.length <= 2);

  /// What a finger moving left, and one moving right, uncovers: the first at the edge of the screen (a full pull does it),
  /// the second beside the row.
  final List<PullAction> left;
  final List<PullAction> right;
  final Widget child;

  /// How wide each action is when the row stays open.
  static const button = 76.0;

  /// How far from the edge a row [width] wide with [actions] actions has to be pulled for letting go to act.
  static double armAt(double width, int actions) => math.max(button * actions + 34, width * 0.54);

  @override
  State<AppPullRow> createState() => _AppPullRowState();
}

class _AppPullRowState extends State<AppPullRow> with SingleTickerProviderStateMixin {
  late final _clock = InkClock(this, _step);
  _PullGroupState? _group;

  /// Where the row is, and the spring that moves it once it is let go.
  double _x = 0;
  final _paper = InkSpring(0, stiffness: 420, damping: 0.82);
  bool _held = false;
  double _from = 0;
  double _pulled = 0;

  /// Which actions show, fixed for as long as the row is away: the finger moved left, or right.
  List<PullAction> _acts = const [];
  int _side = 0;
  Size _size = Size.zero;
  bool _armed = false;

  PullAction? _doing;
  bool _done = false;
  double _since = 0;

  /// 0 to 1: how far the place of a row that left has closed.
  double _fold = 0;

  bool _calm = false;
  InkLook _look = InkLook.lively;

  /// The edge of the ink behind the row, the place where the two inks meet, the icon as it catches, and the drips.
  final _front = InkSpring(0, stiffness: 300, damping: 0.52);
  final _swap = InkSpring(0, stiffness: 230, damping: 0.5);
  final _pop = InkSpring(1, stiffness: 460, damping: 0.4);
  final _run = InkSpring(0, stiffness: 170, damping: 0.42);
  InkWave? _edge;
  InkWave? _meet;

  bool get _away => _side != 0;

  /// Another row of the list is open: a tap here closes that one, as on the phone's own lists.
  bool _other = false;

  void _onOpen() {
    final other = _group?._open.value != null && _group?._open.value != this;
    if (other != _other && mounted) setState(() => _other = other);
  }
  double get _width => _size.width;
  double get _height => _size.height;
  double get _open => AppPullRow.button * _acts.length;
  double get _arm => AppPullRow.armAt(_width, _acts.length);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final group = context.dependOnInheritedWidgetOfExactType<_PullGroupScope>()?.group;
    if (group != _group) {
      _group?._open.removeListener(_onOpen);
      _group = group?.._open.addListener(_onOpen);
    }
    _look = DisplayScope.of(context).components;
    _calm = !inkFlows(context) && (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
  }

  @override
  void dispose() {
    final group = _group;
    group?._open.removeListener(_onOpen);
    if (group?._open.value == this) {
      // The other rows hear of it, which they cannot while the page is being taken apart.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (group!.mounted) group._closed(this);
      });
    }
    _clock.dispose();
    super.dispose();
  }

  // ── the finger ──

  void _start(DragStartDetails d) {
    if (_doing != null) return;
    _group?._opened(this);
    _held = true;
    _from = _x;
    _pulled = 0;
    _clock.wake();
  }

  void _update(DragUpdateDetails d) {
    if (!_held) return;
    _pulled += d.delta.dx;
    var x = _from + _pulled;
    if (!_away) {
      final box = context.findRenderObject()! as RenderBox;
      _size = box.size;
    }
    // A side with nothing on it only gives a little.
    if (_actsAt(x).isEmpty) x = TactileMotionConfig.of(context).rubberBand(x, 26);
    final far = _width * 0.8, w = x.abs();
    if (w > far) x = x.sign * (far + TactileMotionConfig.of(context).rubberBand(w - far, 90));
    _move(x);
    _clock.wake();
  }

  void _end(DragEndDetails d) => _drop(d.velocity.pixelsPerSecond.dx);

  void _drop(double velocity) {
    if (!_held) return;
    _held = false;
    final w = _x.abs(), out = velocity * _x.sign;
    if (_armed && _acts.isNotEmpty) return _commit(_acts.first, velocity);
    final stays = _acts.isNotEmpty && (w > AppPullRow.button && out > -200 || w > 20 && out > 420);
    _go(stays ? _x.sign * _open : 0, velocity);
  }

  List<PullAction> _actsAt(double x) => _away ? (x.sign == _side ? _acts : const []) : (x < 0 ? widget.left : widget.right);

  void _move(double x) {
    _x = x;
    _paper.jump(x);
    final side = x.sign.toInt();
    if (side == 0 || side == _side || x.abs() < 0.5) return;
    // Pulled over to the other side without letting go: the other actions, on fresh ink.
    setState(() {
      _side = side;
      _acts = side < 0 ? widget.left : widget.right;
      _armed = false;
      _front.jump(0);
      _swap.jump(0);
      _pop.jump(1);
      _run.jump(0);
      _edge = _look.flows ? InkWave(_height, points: 14, pull: 120, spread: 520, damping: 3.4) : null;
      _meet = _look.flows ? InkWave(_height, points: 14, pull: 120, spread: 520, damping: 3.4) : null;
    });
  }

  void _go(double to, double velocity) {
    _paper
      ..x = _x
      ..velocity = velocity
      ..to = to;
    if (to == 0) _group?._closed(this);
    _clock.wake();
  }

  void _close() {
    if (_held || _doing != null || !_away) return;
    if (_armed) _catch(false);
    _go(0, 0);
  }

  /// The pull went past the point where letting go acts, or came back from it.
  void _catch(bool on) {
    _armed = on;
    _swap.to = on ? 1 : 0;
    _pop.velocity = on ? 9 : -3;
    _run.to = on ? 1 : 0;
    on ? TactileHaptics.impact() : TactileHaptics.selection();
    if (_calm) return;
    _meet?.hit(_height * 0.3, on ? 420 : -260, 16);
    _meet?.hit(_height * 0.8, on ? -300 : 200);
    _edge?.hit(_height * 0.55, on ? 260 : -120, 20);
  }

  void _press(PullAction action) {
    if (_doing != null || _held) return;
    if (identical(action, _acts.first)) _catch(true);
    _commit(action, 0);
  }

  void _commit(PullAction action, double velocity) {
    setState(() {
      _doing = action;
      _done = false;
      _since = 0;
    });
    if (action.leaves) {
      _paper
        ..stiffness = 210
        ..damping = 1;
      _go(_x.sign * (_width + 30), velocity);
    } else {
      // Only a throw toward its place is kept: a push away would open it again.
      _go(0, velocity * _x.sign < 0 ? velocity : 0);
    }
  }

  void _finish(PullAction action) {
    if (_done) return;
    _done = true;
    action.onDone();
  }

  /// Back in its place, as it was before it was touched.
  void _settle() {
    final doing = _doing;
    _group?._closed(this);
    _paper
      ..stiffness = 420
      ..damping = 0.82
      ..jump(0);
    setState(() {
      _x = 0;
      _side = 0;
      _acts = const [];
      _armed = false;
      _doing = null;
      _fold = 0;
      _edge = _meet = null;
    });
    if (doing != null) _finish(doing);
  }

  // ── every frame ──

  bool _step(double dt) {
    if (!_held) {
      _paper.step(dt);
      if (_paper.still || _calm) _paper.jump(_paper.to);
      _x = _paper.x;
    }
    final w = _x.abs(), doing = _doing;
    if (doing != null) {
      _since += dt;
      if (doing.leaves) {
        // Off it goes; then the rows under it close up.
        final from = _calm ? 0.12 : 0.33;
        if (_since > from) {
          final t = _calm ? 1.0 : ((_since - from) / 0.26).clamp(0.0, 1.0);
          setState(() => _fold = 1 - math.pow(1 - t, 3).toDouble());
          if (t >= 1) {
            _settle();
            return false;
          }
        }
      } else if (doing.early && _since > (_calm ? 0 : 0.13)) {
        _finish(doing);
      }
    }
    if (_held && _acts.isNotEmpty) {
      final on = w > _arm - (_armed ? 14 : 0);
      if (on != _armed) _catch(on);
    }
    if (_calm || !_look.flows) {
      _front.jump(w + 24);
      _run.jump(0);
    }
    if (_calm) {
      _swap.jump(_armed ? 1 : 0);
      _pop.jump(1);
    } else {
      _front.to = w + 24;
      for (final s in [_front, _swap, _pop, _run]) {
        s.step(dt);
      }
      _edge?.step(dt);
      _meet?.step(dt);
    }
    if (_held) return true;
    if (_away && _x == 0 && _paper.to == 0) {
      _settle();
      return false;
    }
    final rests = _paper.still && _front.still && _swap.still && _pop.still && _run.still && (_edge?.still ?? true) && (_meet?.still ?? true);
    return doing != null || !rests;
  }

  // ── drawing ──

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final can = widget.left.isNotEmpty || widget.right.isNotEmpty;
    final paper = context.ground.a == 0 ? c.bgSurface : context.ground;
    final row = Stack(
      clipBehavior: Clip.none,
      children: [
        if (_away)
          Positioned.fill(
            child: CustomPaint(
              painter: _PullPainter(this, _PullInk.of(context, flat: !_look.hasInk, side: _side)),
            ),
          ),
        for (final (i, action) in _acts.indexed) _slot(context, action, i),
        AnimatedBuilder(
          animation: _clock,
          // The row answers nothing while it is away: a tap on it closes it.
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _away
                ? _close
                : _other
                ? () => _group?._open.value?._close()
                : null,
            child: AbsorbPointer(absorbing: _away || _other, child: widget.child),
          ),
          builder: (context, child) {
            final w = _x.abs(), ink = _look.hasInk, lift = ink ? (w / 36).clamp(0.0, 1.0) : 0.0;
            final corner = Radius.circular(ink ? math.min(20, w * 0.36) : 0);
            return Transform.translate(
              offset: Offset(_x, 0),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: _away ? paper : null,
                  borderRadius: _side < 0 ? BorderRadius.horizontal(right: corner) : BorderRadius.horizontal(left: corner),
                  boxShadow: lift == 0
                      ? null
                      : [
                          BoxShadow(color: Palette.navy900.withValues(alpha: 0.2 * lift), offset: const Offset(0, 6), blurRadius: 20, spreadRadius: -2),
                          BoxShadow(color: Palette.navy900.withValues(alpha: 0.14 * lift), offset: const Offset(0, 1), blurRadius: 4),
                        ],
                ),
                child: child,
              ),
            );
          },
        ),
      ],
    );
    return Semantics(
      customSemanticsActions: {
        for (final a in [...widget.left, ...widget.right]) CustomSemanticsAction(label: a.label): a.onDone,
      },
      child: RawGestureDetector(
        gestures: {
          if (can)
            InnerDragRecognizer: GestureRecognizerFactoryWithHandlers<InnerDragRecognizer>(
              () => InnerDragRecognizer(margin: 20, debugOwner: this),
              (r) => r
                ..screen = MediaQuery.sizeOf(context).width
                ..onStart = _start
                ..onUpdate = _update
                ..onEnd = _end
                ..onCancel = (() => _drop(0)),
            ),
        },
        child: Align(alignment: Alignment.topCenter, heightFactor: _fold == 0 ? null : 1 - _fold, child: row),
      ),
    );
  }

  /// An action on its ink. It stands in the middle of its part and grows out of nothing as the part opens.
  Widget _slot(BuildContext context, PullAction action, int i) {
    final ink = _PullInk.of(context, flat: !_look.hasInk, side: _side);
    return Positioned(
      top: 0,
      bottom: 0,
      left: 0,
      width: AppPullRow.button,
      child: AnimatedBuilder(
        animation: _clock,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppGlyphIcon(action.icon, size: 26, color: ink.on),
            const SizedBox(height: 2),
            _SayOpacity(row: this, child: Text(action.label, maxLines: 1, softWrap: false, style: AppText.titleSmall.copyWith(fontSize: 13, height: 16 / 13, color: ink.on))),
          ],
        ),
        builder: (context, child) {
          final w = _x.abs(), s = _swap.x, share = 1 / _acts.length;
          final k = ((w * share - 12) / 38).clamp(0.0, 1.0);
          final wet = _look.hasInk ? ((_front.x - 30) / 40).clamp(0.0, 1.0) : 1.0;
          final gone = _fold == 0 ? 1.0 : (1 - _fold * 1.6).clamp(0.0, 1.0);
          double u, scale, alpha;
          if (i == 0) {
            final part = inkLerp(w * share, w, s.clamp(0.0, 1.0));
            u = inkLerp(part / 2, w - AppPullRow.button / 2 - 6, s.clamp(0.0, 1.0));
            scale = inkLerp(0.5, 1, k) * _pop.x;
            alpha = k * wet;
          } else {
            u = w * 0.75 + 2;
            scale = inkLerp(0.5, 1, k) * (1 - s * 0.7).clamp(0.0, 1.0);
            alpha = k * wet * (1 - s * 1.9).clamp(0.0, 1.0);
          }
          final x = _side < 0 ? _width - u : u;
          return Transform.translate(
            offset: Offset(x - AppPullRow.button / 2, -_height * _fold / 2),
            child: IgnorePointer(
              ignoring: alpha * gone < 0.5,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _press(action),
                child: Transform.scale(
                  scale: math.max(0.01, scale),
                  child: Opacity(opacity: (alpha * gone).clamp(0.0, 1.0), child: child),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The label of an action: it comes once its part of the ink is wide enough for it.
class _SayOpacity extends StatelessWidget {
  const _SayOpacity({required this.row, required this.child});

  final _AppPullRowState row;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: row._clock,
    child: child,
    builder: (_, child) => Opacity(
      opacity: ((row._x.abs() / math.max(1, row._acts.length) - 46) / 18).clamp(0.0, 1.0),
      child: child,
    ),
  );
}

/// The inks of a pulled row: [far] at the edge of the screen, [near] beside the row, a lighter [plate] that shows past
/// them, and what is written [on] them.
class _PullInk {
  const _PullInk({required this.far, required this.near, required this.plate, required this.on, required this.flat});

  factory _PullInk.of(BuildContext context, {required bool flat, required int side}) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final deep = dark ? Palette.navy100 : Palette.navy900, blue = dark ? Palette.azure300 : Palette.azure600;
    final on = dark ? Palette.navy900 : Palette.white;
    if (!flat) return _PullInk(far: deep, near: blue, plate: dark ? Palette.azure600 : Palette.azure300, on: on, flat: false);
    // As blocks the two stand apart by colour alone.
    return side < 0
        ? _PullInk(far: blue, near: dark ? Palette.slate400 : Palette.slate600, plate: blue, on: on, flat: true)
        : _PullInk(far: deep, near: blue, plate: deep, on: on, flat: true);
  }

  final Color far;
  final Color near;
  final Color plate;
  final Color on;
  final bool flat;

  @override
  bool operator ==(Object other) => other is _PullInk && other.far == far && other.near == near && other.plate == plate && other.flat == flat;

  @override
  int get hashCode => Object.hash(far, near, plate, flat);
}

class _PullPainter extends CustomPainter {
  _PullPainter(this.row, this.ink) : super(repaint: row._clock);

  final _AppPullRowState row;
  final _PullInk ink;

  /// Where the drips hang along the ink, and how long and wide they are.
  static const _drips = [(0.2, 17.0, 7.5), (0.46, 9.0, 5.5), (0.72, 13.0, 6.5)];

  /// Swaps the two directions, so that the front of the ink, which stands, is drawn as a surface that lies.
  static final _standing = Float64List.fromList([0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]);

  /// Everything is measured from the edge of the screen toward the row that was pulled away.
  @override
  void paint(Canvas canvas, Size size) {
    // The place of a row that left closes: the ink on it gets as low as the place is.
    final w = row._x.abs(), height = row._height, h = height * (1 - row._fold);
    if (w < 0.3 || h < 1 || row._acts.isEmpty) return;
    canvas.save();
    if (row._side < 0) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final s = row._swap.x, share = 1 / row._acts.length, two = row._acts.length > 1;
    if (ink.flat) {
      final block = Paint();
      if (two) canvas.drawRect(Rect.fromLTWH(0, 0, w + 1, h), block..color = ink.near);
      canvas.drawRect(Rect.fromLTWH(0, 0, math.min(w + 1, two ? inkLerp(w * share, w + 1, s) : w + 1), h), block..color = ink.far);
      canvas.restore();
      return;
    }
    final amp = row._look.flows && !row._calm ? (w / 60).clamp(0.0, 1.0) : 0.0, under = w + 24;
    // Friction holds the ink back at the top and at the bottom of the row.
    final lag = (row._front.velocity * 0.011).clamp(-13.0, 13.0) * (row._look.flows && !row._calm ? 1 : 0);
    double front(double y) {
      final q = (y / height - 0.5) * 2;
      return (row._front.x + lag * (0.45 - q * q) + (row._edge?.at(y) ?? 0)).clamp(0.0, under);
    }

    double meet(double y) {
      final at = inkLerp(two ? w * 0.5 : under, under, s) + (row._meet?.at(y) ?? 0) + amp * 2.2 * math.sin(y * 0.09 + 1.4) * (1 - s.clamp(0.0, 1.0));
      return at.clamp(0.0, front(y));
    }

    double foot(double u) => h - 1 + amp * (1.5 * math.sin(u * 0.055 + 1) + 0.7 * math.sin(u * 0.13));
    // The front as a line down the row, then the wavy lower edge under it.
    void pool(Color color, double Function(double y) edge, [double lower = 0]) {
      canvas
        ..save()
        ..transform(_standing);
      drawInkField(canvas, color, left: 0, right: math.max(1, h - 3), foot: -2, edge: edge, step: 4);
      canvas.restore();
      final to = edge(h);
      if (to > 1 && h > 8) drawInkField(canvas, color, left: -2, right: to, foot: h - 6, edge: (u) => foot(u) + lower);
    }

    pool(ink.plate, (_) => under, 3 * amp);
    if (two) pool(ink.near, front);
    pool(ink.far, two ? meet : front);
    // Ink that has nowhere to go runs over the row below, only at the moment of decision.
    final run = row._look == InkLook.lively ? row._run.x * (h / height).clamp(0.0, 1.0) * ((w - 24) / 70).clamp(0.0, 1.0) : 0.0;
    if (run > 0.03) {
      final fill = Paint()..color = ink.far;
      for (final (at, length, width) in _drips) {
        canvas.drawPath(inkDrip(w * at, foot(w * at) - 0.6, length * run, width, root: 4), fill);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PullPainter old) => old.ink != ink || old.row != row;
}

/// A sideways drag that starts away from the sides of the screen: there it belongs to the phone's own "back".
class InnerDragRecognizer extends HorizontalDragGestureRecognizer {
  InnerDragRecognizer({required this.margin, super.debugOwner}) : super(supportedDevices: const {PointerDeviceKind.touch, PointerDeviceKind.stylus});

  /// How far from the sides it starts to listen.
  final double margin;

  /// How wide the screen is.
  double screen = double.infinity;

  /// Whether a pointer that went down there is its business; null for all.
  bool Function(PointerDownEvent event)? where;

  @override
  bool isPointerAllowed(PointerEvent event) {
    final x = event.position.dx;
    if (x < margin || x > screen - margin) return false;
    if (event is PointerDownEvent && !(where?.call(event) ?? true)) return false;
    return super.isPointerAllowed(event);
  }
}

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../app_desk.dart';
import '../app_message_mark.dart';
import '../app_messaging.dart' show MessageSender;
import 'ink_live.dart';
import 'ink_mesh.dart';
import 'ink_soft.dart' show inkFlows;
import 'ink_stage.dart';
import 'message_room.dart';

/// The colours of a bubble and of what is written in it.
class BubbleTones {
  const BubbleTones({required this.ink, required this.wet, required this.on, required this.quiet, required this.paper, required this.words, required this.edge, required this.red, this.line});

  /// The bubble's own colour, and the same ink while it is wet.
  final Color ink;
  final Color wet;

  /// Words on the ink, and the time beside them.
  final Color on;
  final Color quiet;

  /// The bubble while there is no ink in it, and words on that.
  final Color paper;
  final Color words;

  /// Around paper: its outline, and the ring of a message that failed.
  final Color edge;
  final Color red;

  /// The outline of a bubble that has one also when it is full.
  final Color? line;

  /// Light words on dark ink cannot be read on the paper under it, nor dark ones on light ink at night.
  bool get turns => on != words;

  /// The room the outline of a phone's bubble takes inside it.
  static EdgeInsets outline(MessageSender sender) => EdgeInsets.all(sender == MessageSender.client ? 1 : 0);

  static BubbleTones of(BuildContext context, MessageSender sender) {
    final c = context.colors, desk = context.onDesk, dark = Theme.of(context).brightness == Brightness.dark;
    final bot = dark ? Palette.azure700 : Palette.azure200;
    return switch (sender) {
      MessageSender.client => BubbleTones(
        ink: desk ? c.bgSubtle : c.bgSurface,
        wet: Color.lerp(c.bgAccentSubtle, bot, 0.5)!,
        on: c.textPrimary,
        quiet: desk ? c.textSecondary : c.textTertiary,
        paper: c.bgSurface,
        words: c.textPrimary,
        edge: c.borderDefault,
        red: c.actionDanger,
        line: desk ? null : c.borderDefault,
      ),
      MessageSender.bot => BubbleTones(
        ink: c.bgAccentSubtle,
        wet: bot,
        on: c.textPrimary,
        quiet: c.textSecondary,
        paper: c.bgSurface,
        words: c.textPrimary,
        edge: c.borderDefault,
        red: c.actionDanger,
      ),
      MessageSender.staff => BubbleTones(
        ink: c.actionPrimary,
        wet: dark ? Palette.azure200 : Palette.navy600,
        on: c.textOnPrimary,
        quiet: c.textOnPrimary.withValues(alpha: desk ? 0.8 : 0.72),
        paper: c.bgSurface,
        words: c.textPrimary,
        edge: c.borderDefault,
        red: c.actionDanger,
      ),
    };
  }

  /// Turns what is drawn for the ink into the same drawn for the paper: from [on] to [words] and from [ink] to [paper],
  /// and whatever lies between them in between.
  ColorFilter get onPaper {
    double light(Color c) => 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b;
    final from = light(ink), span = light(on) - from;
    List<double> row(double paper, double words) {
      final k = (words - paper) / span;
      return [0.2126 * k, 0.7152 * k, 0.0722 * k, 0, (paper - from * k) * 255];
    }

    return ColorFilter.matrix([...row(paper.r, words.r), ...row(paper.g, words.g), ...row(paper.b, words.b), 0, 0, 0, 1, 0]);
  }
}

/// The ground of a message bubble. The bubble is paper and ink fills it, and how high the ink stands says how far the
/// message got: two thirds on its way, full once it was sent, and none when it failed. A message that comes in is filled
/// at once, and its ink dries to the bubble's own colour.
///
/// In the looks where ink does not move ([InkLook.none], [InkLook.regular]) the bubble springs to its place instead, and
/// one that failed shakes. With less motion nothing moves: it is there, with its words fading in.
///
/// What is in the bubble is drawn once more in the colours of the paper wherever there is no ink; what has colours of
/// its own, like a picture, goes in a [KeptColors].
class BubbleFill extends StatefulWidget {
  const BubbleFill({super.key, required this.sender, this.status, this.radius = Radii.lg, this.full = false, required this.child});

  final MessageSender sender;

  /// Null for a message with nothing to say about it: the customer's, an example in the settings.
  final DeliveryStatus? status;
  final double radius;

  /// Filled to the top also on its way: what is in it says by itself how far it got.
  final bool full;
  final Widget child;

  @override
  State<BubbleFill> createState() => _BubbleFillState();
}

enum _Motion {
  /// Its words fade in.
  fade,

  /// The bubble itself moves.
  spring,

  /// The ink in it does.
  ink,
}

class _BubbleFillState extends State<BubbleFill> with SingleTickerProviderStateMixin {
  /// How high the ink of a message on its way stands: about two thirds, between two lines and not across one.
  static const _twoThirds = 0.66;
  double _onItsWay = _twoThirds;
  bool _read = false;

  late final _clock = InkClock(this, _step);

  /// Null at rest.
  _Motion? _motion;
  final _level = InkSpring(1, stiffness: 95, damping: 0.72);

  /// How far the bubble is on its way to its own size.
  final _grown = InkSpring(1, stiffness: 420, damping: 0.62);
  final _shake = InkSpring(0, stiffness: 900, damping: 0.16);
  InkWave? _wave;

  /// The bubble's size as it was last laid out.
  Size _box = Size.zero;

  /// Seconds since this began; under 0 its turn did not come yet.
  double _time = 0;
  double _wet = 0;
  double _ring = 0;

  /// It comes in now, and the typing bubble it comes out of.
  bool _born = false;
  Size? _from;
  bool _empties = false;
  int _drops = 0;
  bool _begun = false;

  /// Whether ink moves here, and whether anything does.
  bool _flows = false;
  bool _calm = false;
  bool _paperFails = false;

  bool get _sending => widget.status == DeliveryStatus.sending;
  bool get _failed => widget.status == DeliveryStatus.failed;
  bool get _staff => widget.sender == MessageSender.staff;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _calm = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final flowed = _flows;
    _flows = inkFlows(context);
    _paperFails = DisplayScope.of(context).components.flows;
    if (!_begun) {
      _begun = true;
      final arrival = MessageArrival.of(context);
      if (arrival != null) {
        _come(arrival);
      } else {
        _rest();
      }
    } else if (flowed != _flows) {
      _rest();
    }
  }

  @override
  void didUpdateWidget(BubbleFill old) {
    super.didUpdateWidget(old);
    if (old.status == widget.status) return;
    final failed = old.status == DeliveryStatus.failed, sent = old.status == DeliveryStatus.sending;
    if (_failed) {
      _fail();
    } else if (failed) {
      _again();
    } else if (sent && _motion == _Motion.ink) {
      _level
        ..to = 1.05
        ..stiffness = 130
        ..damping = 0.6;
      _waveNow?.hit(_box.width / 2, 90, 40);
      _clock.wake();
    } else if (_sending) {
      _rest();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  // ── what happens to it ──

  /// As it stands when nothing happens. A message on its way never stands still where ink moves.
  void _rest() {
    _motion = null;
    _born = _empties = false;
    _from = null;
    _time = _wet = 0;
    _ring = _failed ? 1 : 0;
    _grown.jump(1);
    _shake.jump(0);
    _level.jump(_failed && _paperFails ? 0 : 1);
    if (!_sending || !_flows) return;
    _motion = _Motion.ink;
    _wet = 1;
    _level.jump(widget.full ? 1.05 : _onItsWay);
    _clock.wake();
  }

  void _come(MessageArrival arrival) {
    _rest();
    _time = -arrival.after;
    _born = true;
    _from = _calm ? null : arrival.from;
    _motion = _calm
        ? _Motion.fade
        : _flows
        ? _Motion.ink
        : _Motion.spring;
    if (!_calm) {
      _grown
        ..stiffness = _from == null ? 420 : 330
        ..damping = _from == null ? 0.62 : 0.7;
      if (_from != null || !_flows) {
        _grown
          ..jump(0)
          ..to = 1;
      }
    }
    if (_flows) {
      _wet = 1;
      if (_from == null) _fillFromEmpty();
    }
    _clock.wake();
  }

  void _fillFromEmpty() => _level
    ..jump(0)
    ..to = _sending && !widget.full ? _onItsWay : 1.05
    ..stiffness = 95
    ..damping = 0.72;

  void _fail() {
    final from = _level.x;
    _rest();
    if (_calm) return;
    _ring = 0;
    if (!_flows) {
      _motion = _Motion.spring;
      _shake.velocity = 260;
    } else {
      _motion = _Motion.ink;
      _empties = true;
      _wet = 1;
      _drops = 0;
      _level
        ..jump(math.min(1, from))
        ..to = -0.06
        ..stiffness = 42
        ..damping = 1;
    }
    _clock.wake();
  }

  /// It is sent again.
  void _again() {
    _rest();
    if (_calm) return;
    _ring = 1;
    if (_flows) {
      _motion = _Motion.ink;
      _wet = 1;
      _fillFromEmpty();
    } else {
      _motion = _Motion.spring;
      _grown
        ..jump(0.6)
        ..to = 1;
    }
    _clock.wake();
  }

  InkWave? get _waveNow {
    if (_box.isEmpty) return null;
    if (_wave?.width != _box.width) _wave = InkWave(_box.width, points: 26, pull: 90, spread: 620, damping: 3.6);
    return _wave;
  }

  bool _step(double dt) {
    _time += dt;
    if (_time <= 0) return true;
    _ring = (_ring + (_failed ? dt : -dt) / 0.22).clamp(0.0, 1.0);
    final ringing = _ring != (_failed ? 1 : 0);
    switch (_motion) {
      case null:
        return false;
      case _Motion.fade:
        if (_time < 0.14) return true;
      case _Motion.spring:
        _grown.step(dt);
        _shake.step(dt);
        if (ringing || !_grown.still || !_shake.still) return true;
      case _Motion.ink:
        _grown.step(dt);
        _level.step(dt);
        final wave = _waveNow?..step(dt);
        if (_empties) {
          _drip();
          if (_level.x > 0 || ringing) return true;
          break;
        }
        if (_sending) {
          if (!_read && !widget.full) _findPlace();
          _wet = 1;
          return true;
        }
        if (_from == null ? _level.x > 0.96 : _grown.x > 0.9) _wet = math.max(0, _wet - dt / (_staff ? 0.42 : 0.55));
        // Dry, and nothing of its surface can be seen any more.
        final over = _box.height * (_level.x - 1), under = wave == null ? 0.0 : wave.height.reduce(math.min);
        if (_wet > 0 || ringing || !_grown.still || !_level.still || over + under < 0) return true;
    }
    _rest();
    return _motion != null;
  }

  /// The ink that leaves a message that failed.
  void _drip() {
    if (_drops > 3 || _time < 0.11 * _drops || _level.x < 0.05) return;
    final box = context.findRenderObject();
    if (box is RenderBox && box.hasSize) {
      final at = box.localToGlobal(Offset(_box.width * const [0.2, 0.62, 0.4, 0.8][_drops], _box.height - 1));
      InkStage.of(context)?.drip(at, BubbleTones.of(context, widget.sender).wet, const [3.4, 2.8, 3.0, 2.4][_drops]);
    }
    _drops++;
  }

  void _laid(Size size) {
    _box = size;
    _read = false;
  }

  /// Looks once after each layout where the lines are.
  void _findPlace() {
    _read = true;
    final before = _onItsWay, rests = _level.x == before;
    _onItsWay = _between();
    if (_level.to != before) return;
    rests ? _level.jump(_onItsWay) : _level.to = _onItsWay;
  }

  /// The level nearest to two thirds where no words are.
  double _between() {
    final inside = context.findRenderObject()!, lines = <Rect>[];
    void read(RenderObject at) {
      if (at is! RenderParagraph) return at.visitChildren(read);
      final from = at.localToGlobal(Offset.zero, ancestor: inside);
      for (final box in at.getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: at.text.toPlainText().length))) {
        lines.add(box.toRect().shift(from));
      }
    }

    read(inside);
    lines.sort((a, b) => a.top.compareTo(b.top));
    final high = _box.height;
    double? best;
    var foot = double.nan;
    for (final line in lines) {
      // Beside the one before it, not under it.
      final under = foot.isNaN || line.center.dy > foot;
      final level = 1 - (foot.isNaN ? line.top : (foot + line.top) / 2) / high;
      if (under && level > 0.35 && level < 0.92 && (best == null || (level - _twoThirds).abs() < (best - _twoThirds).abs())) best = level;
      foot = foot.isNaN ? line.bottom : math.max(foot, line.bottom);
    }
    return best ?? _twoThirds;
  }

  // ── how it looks now ──

  double get _coming => _born ? inkSmooth(inkSegment(_time, 0.02, 0.2)) : 1;
  double get _rise => _born && _from == null && _motion == _Motion.ink ? 12 * (1 - inkEaseOut(inkSegment(_time, 0, 0.3))) : 0;

  /// The height of the ink's surface at [x].
  double _surface(double x) {
    final top = _box.height * (1 - _level.x);
    if (_level.x >= 1.04 && _wave == null) return top;
    return top - (_wave?.at(x) ?? 0) - 2.6 * _wet * (math.sin(x * 0.045 + _time * 5.2) + 0.5 * math.sin(x * 0.09 - _time * 7.1));
  }

  @override
  Widget build(BuildContext context) => _Fill(
    state: this,
    tones: BubbleTones.of(context, widget.sender),
    look: (widget.status, _paperFails, widget.radius),
    endAtLeft: Directionality.of(context) == TextDirection.rtl,
    child: widget.child,
  );
}

class _Fill extends SingleChildRenderObjectWidget {
  const _Fill({required this.state, required this.tones, required this.look, required this.endAtLeft, super.child});

  final _BubbleFillState state;
  final BubbleTones tones;

  /// What the state is drawn from besides the clock.
  final Object look;
  final bool endAtLeft;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFill(state, tones, look, endAtLeft);

  @override
  void updateRenderObject(BuildContext context, _RenderFill render) => render.update(tones, look, endAtLeft);
}

class _RenderFill extends RenderProxyBox {
  _RenderFill(this._state, this._tones, this._look, this._endAtLeft);

  final _BubbleFillState _state;
  BubbleTones _tones;
  Object _look;
  bool _endAtLeft;
  late ColorFilter _onPaper = _tones.onPaper;

  /// While what is inside is drawn in parts: who keeps its own colours, and where it goes afterwards.
  Map<_RenderKept, Offset>? _kept;
  int _keepers = 0;

  void update(BubbleTones tones, Object look, bool endAtLeft) {
    if (tones.ink != _tones.ink || tones.on != _tones.on || tones.paper != _tones.paper || tones.line != _tones.line) {
      _tones = tones;
      _onPaper = tones.onPaper;
      markNeedsPaint();
    }
    if (look != _look || endAtLeft != _endAtLeft) {
      _look = look;
      _endAtLeft = endAtLeft;
      markNeedsPaint();
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _state._clock.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _state._clock.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void performLayout() {
    super.performLayout();
    _state._laid(size);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final s = _state, child = this.child;
    if (child == null || s._time < 0) return;
    final whole = offset & size, rounded = RRect.fromRectAndRadius(whole, Radius.circular(s.widget.radius));
    final from = s._from, staff = s._staff;
    final ink = Color.lerp(_tones.ink, _tones.wet, inkSmooth(s._wet) * (from == null ? 1 : 0.7))!;

    if (from != null) {
      // The bubble of the typing grows into this one, out of the corner they share.
      final q = s._grown.x.clamp(0.0, 1.08);
      final wide = inkLerp(from.width, size.width, q), high = inkLerp(from.height, size.height, q);
      final now = Rect.fromLTWH(_endAtLeft ? whole.left : whole.right - wide, whole.bottom - high, wide, high);
      final grown = RRect.fromRectAndRadius(now, Radius.circular(s.widget.radius));
      _ground(context.canvas, grown, ink);
      context.pushClipRRect(needsCompositing, Offset.zero, now, grown, (context, _) {
        _shown(context, whole, inkSmooth(inkSegment(q, 0.45, 0.85)), (context) => context.paintChild(child, offset));
      });
      return;
    }

    if (s._motion == _Motion.spring) {
      final p = s._grown.x, atLeft = _endAtLeft == (s.widget.sender != MessageSender.client);
      final foot = Offset(atLeft ? whole.left : whole.right, whole.bottom), small = inkLerp(staff ? 0.86 : 0.5, 1, p);
      final place = Matrix4.translationValues(foot.dx + s._shake.x, foot.dy + (1 - p) * (staff ? 18 : 6), 0)
        ..scaleByDouble(small, small, 1, 1)
        ..translateByDouble(-foot.dx, -foot.dy, 0, 1);
      context.pushTransform(needsCompositing, Offset.zero, place, (context, _) {
        _shown(context, whole.inflate(5), s._born ? (p * 2.2).clamp(0.0, 1.0) : 1, (context) {
          _ground(context.canvas, rounded, ink);
          _outerRing(context.canvas, rounded, s._ring);
          context.paintChild(child, offset);
        });
      });
      return;
    }

    // Without ink that moves the bubble is full; one that failed is only paper in the looks that have it.
    final empty = s._paperFails && (s._failed || s._empties);
    if (s._motion != _Motion.ink && !(empty && _tones.turns)) {
      if (empty) {
        _paper(context.canvas, rounded, 1);
        _innerRing(context.canvas, rounded, 1);
      } else {
        _ground(context.canvas, rounded, ink);
        _outerRing(context.canvas, rounded, s._ring);
      }
      _shown(context, whole, s._motion == _Motion.fade ? (s._time / 0.14).clamp(0.0, 1.0) : 1, (context) => context.paintChild(child, offset));
      return;
    }

    // Paper, and as much ink in it as there is.
    final up = Offset(0, s._rise), at = offset + up, box = whole.shift(up), edge = rounded.shift(up), level = s._level.x;
    void ground(Canvas canvas) {
      // A bubble without an outline of its own loses the paper's as it fills.
      _paper(canvas, edge, _tones.line != null || s._sending || empty ? 1 : 1 - inkSmooth(inkSegment(level, 0.7, 1)));
      if (level > 0) {
        canvas
          ..save()
          ..clipRRect(edge)
          ..translate(at.dx, at.dy);
        drawInkField(canvas, ink, left: -1, right: size.width + 1, foot: size.height + 2, edge: s._surface);
        canvas.restore();
      }
      final line = _tones.line;
      if (line != null && s._wet < 1) _outline(canvas, edge, line.withValues(alpha: line.a * (1 - s._wet)));
      if (s._ring > 0) _innerRing(canvas, edge, s._ring);
    }

    final canvas = context.canvas, arrives = s._born ? inkSmooth(inkSegment(s._time, 0, 0.16)) : 1.0;
    if (arrives < 1) canvas.saveLayer(box.inflate(2), Paint()..color = Color.fromRGBO(0, 0, 0, arrives));
    ground(canvas);
    if (arrives < 1) canvas.restore();
    _words(context, child, at, box, s._coming);
  }

  /// What is in the bubble: in the colours of the paper over the ink's surface, and in its own under it.
  void _words(PaintingContext context, RenderBox child, Offset at, Rect box, double shown) {
    if (shown <= 0) return;
    // Something in it has a layer of its own, and only what is kept for the end may.
    if (child.needsCompositing && _keepers == 0) return _shown(context, box, shown, (context) => context.paintChild(child, at));
    final canvas = context.canvas, kept = _kept = {};
    if (shown < 1) canvas.saveLayer(box, Paint()..color = Color.fromRGBO(0, 0, 0, shown));
    if (!_tones.turns) {
      context.paintChild(child, at);
    } else {
      const parts = 24;
      final surface = [for (var i = 0; i <= parts; i++) Offset(at.dx - 1 + (size.width + 2) * i / parts, at.dy + _state._surface(size.width * i / parts))];
      Path side(double y) => Path()..addPolygon([...surface, Offset(box.right + 1, y), Offset(box.left - 1, y)], true);
      final dry = surface.any((p) => p.dy > box.top);
      if (dry) {
        canvas
          ..save()
          ..clipPath(side(box.top - 1))
          ..saveLayer(box, Paint()..colorFilter = _onPaper);
        context.paintChild(child, at);
        canvas
          ..restore()
          ..restore();
      }
      if (surface.any((p) => p.dy < box.bottom)) {
        canvas.save();
        if (dry) canvas.clipPath(side(box.bottom + 1));
        context.paintChild(child, at);
        canvas.restore();
      }
    }
    if (shown < 1) canvas.restore();
    _kept = null;
    for (final MapEntry(key: picture, value: place) in kept.entries) {
      _shown(context, box, shown, (context) => picture.paintKept(context, place));
    }
  }

  void _shown(PaintingContext context, Rect box, double shown, void Function(PaintingContext context) draw) {
    if (shown <= 0) return;
    if (shown >= 1) return draw(context);
    if (needsCompositing) {
      context.pushOpacity(Offset.zero, (shown * 255).round(), (context, _) => draw(context));
      return;
    }
    context.canvas.saveLayer(box, Paint()..color = Color.fromRGBO(0, 0, 0, shown));
    draw(context);
    context.canvas.restore();
  }

  void _ground(Canvas canvas, RRect box, Color ink) {
    canvas.drawRRect(box, Paint()..color = ink);
    if (_tones.line != null) _outline(canvas, box, _tones.line!);
  }

  void _paper(Canvas canvas, RRect box, double line) {
    canvas.drawRRect(box, Paint()..color = _tones.paper);
    if (line > 0) _outline(canvas, box, _tones.edge.withValues(alpha: _tones.edge.a * line));
  }

  void _outline(Canvas canvas, RRect box, Color color, [double width = 1]) => canvas.drawRRect(
    box.deflate(width / 2),
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width,
  );

  /// Around paper the red takes the place of the outline; around a filled bubble it stands off it.
  void _innerRing(Canvas canvas, RRect box, double shown) => _outline(canvas, box, _tones.red.withValues(alpha: inkSmooth(shown)), 1.5);
  void _outerRing(Canvas canvas, RRect box, double shown) {
    if (shown > 0) _outline(canvas, box.inflate(3.5), _tones.red.withValues(alpha: inkSmooth(shown)), 1.5);
  }
}

/// Something in a [BubbleFill] that looks the same on paper and on ink: a picture.
class KeptColors extends SingleChildRenderObjectWidget {
  const KeptColors({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderKept();
}

class _RenderKept extends RenderProxyBox {
  _RenderFill? _bubble;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    var up = parent;
    while (up != null && up is! _RenderFill) {
      up = up.parent;
    }
    _bubble = up as _RenderFill?;
    _bubble?._keepers++;
  }

  @override
  void detach() {
    _bubble?._keepers--;
    _bubble = null;
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final later = _bubble?._kept;
    if (later == null) return super.paint(context, offset);
    later[this] = offset;
  }

  void paintKept(PaintingContext context, Offset offset) => super.paint(context, offset);
}

import 'dart:math' as math;

import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_bubble.dart' show wordsDirection;
import 'app_button.dart';
import 'app_desk.dart';
import 'app_glyph.dart';
import 'app_icons.dart';
import 'app_lift.dart';
import 'app_menu.dart';
import 'app_messaging.dart' show MessageSender;
import 'app_picker_popover.dart';
import 'motion/ink_live.dart';
import 'motion/ink_pull.dart' show InnerDragRecognizer;
import 'motion/ink_spill.dart';
import 'motion/ink_stage.dart';
import 'motion/tactile_physics.dart';
import 'pressable.dart';

/// What a message answers, shown over its own words.
class BubbleQuote {
  const BubbleQuote({required this.name, String? to, required this.text, this.icon, this.onTap}) : to = to ?? 'ל$name';

  final String name;

  /// The name with "to" before it: "לדנה", "לבוט".
  final String to;
  final String text;

  /// For something that is not words: a picture, a recording.
  final AppGlyph? icon;

  /// Goes to the message it came from.
  final VoidCallback? onTap;
}

/// What the page adds to a bubble without the bubble knowing what: the quote over its words, and all that touches it.
class BubbleScope extends InheritedWidget {
  const BubbleScope({super.key, this.quote, required this.wrap, required super.child});

  final BubbleQuote? quote;

  /// Gets the bubble at its own size, whatever is in it.
  final Widget Function(Widget bubble) wrap;

  static BubbleScope? of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<BubbleScope>();
  static Widget framed(BuildContext context, Widget bubble) => of(context)?.wrap(bubble) ?? bubble;

  @override
  bool updateShouldNotify(BubbleScope old) => true;
}

/// A bubble on its side of the page: the customer's where reading starts, the studio's at the other end.
class BubbleSide extends StatelessWidget {
  const BubbleSide({super.key, required this.sender, required this.child});

  final MessageSender sender;
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: sender == MessageSender.client ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
    child: BubbleScope.framed(context, child),
  );
}

/// What is written in a bubble. With a [quote] among it the bubble is as wide as the longer of the two, and the quote as
/// wide as the bubble.
class BubbleWords extends StatelessWidget {
  const BubbleWords({super.key, required this.quote, this.spacing = 0, required this.children});

  final BubbleQuote? quote;
  final double spacing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final words = Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, spacing: spacing, children: children);
    return quote == null ? words : IntrinsicWidth(child: words);
  }
}

/// The quote of a [BubbleQuote]: who said it and up to two lines of it, on a block a shade away from the bubble.
class QuoteBlock extends StatelessWidget {
  const QuoteBlock(this.quote, {super.key, this.onPrimary = false, this.fill = true});

  final BubbleQuote quote;

  /// Inside the filled bubble of staff.
  final bool onPrimary;

  /// As wide as the bubble, or only as wide as its words.
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final ink = onPrimary ? c.textOnPrimary : c.textSecondary;
    return Pressable(
      onTap: quote.onTap,
      borderRadius: 10,
      motion: PressMotion.none,
      semanticLabel: 'מעבר להודעה שמצוטטת, ${quote.name}: ${quote.text}',
      builder: (_, pressed) => Container(
        width: fill ? double.infinity : null,
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 7),
        decoration: BoxDecoration(
          color: onPrimary ? c.textOnPrimary.withValues(alpha: pressed ? 0.24 : 0.16) : c.textPrimary.withValues(alpha: pressed ? 0.11 : 0.06),
          borderRadius: Radii.circular(10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(quote.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.caption.copyWith(color: onPrimary ? c.textOnPrimary : c.textBrand, fontWeight: FontWeight.w700)),
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: Space.xs,
              children: [
                if (quote.icon != null) AppGlyphIcon(quote.icon!, size: 14, color: ink),
                Flexible(
                  child: Text(quote.text, maxLines: 2, overflow: TextOverflow.ellipsis, textDirection: wordsDirection(quote.text), style: AppText.bodySmall.copyWith(color: ink)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Over the composer while the next message will answer another one: whom, what they said, and the way out of it. It
/// rises out of the composer and sinks back into it.
class AnswerStrip extends StatefulWidget {
  const AnswerStrip({super.key, required this.answering, required this.onClose});

  /// Null when nothing is being answered.
  final BubbleQuote? answering;
  final VoidCallback onClose;

  @override
  State<AnswerStrip> createState() => _AnswerStripState();
}

class _AnswerStripState extends State<AnswerStrip> {
  BubbleQuote? _last;

  @override
  Widget build(BuildContext context) {
    final c = context.colors, desk = context.onDesk;
    final now = widget.answering;
    if (now != null) _last = now;
    final quote = _last, calm = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: now == null ? 0 : 1),
      duration: calm ? Duration.zero : Duration(milliseconds: now == null ? 160 : 320),
      curve: AppMotion.curve,
      builder: (context, up, _) => up == 0 || quote == null
          ? const SizedBox(width: double.infinity)
          : ClipRect(
              child: Align(
                alignment: Alignment.topCenter,
                heightFactor: up,
                child: Opacity(
                  opacity: up,
                  child: Container(
                    height: 58,
                    margin: desk ? const EdgeInsets.only(bottom: Space.sm) : null,
                    padding: EdgeInsetsDirectional.only(start: desk ? 14 : Space.lg, end: desk ? Space.xs : Space.sm),
                    decoration: desk
                        ? BoxDecoration(color: context.inset, borderRadius: Radii.circular(Radii.inner))
                        : BoxDecoration(border: Border(top: BorderSide(color: c.borderDefault))),
                    child: Row(
                      spacing: Space.sm,
                      children: [
                        AppGlyphIcon(AppIcons.reply, size: 22, color: c.textBrand),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text('תשובה ${quote.to}', maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelMedium.copyWith(color: c.textBrand)),
                              Text(quote.text, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
                            ],
                          ),
                        ),
                        AppIconButton(icon: AppIcons.close, onPressed: widget.onClose, semanticLabel: 'ביטול התשובה'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

/// What a finger, or a mouse, does with one message: pulls it left to answer it, holds it for its menu, taps it twice for
/// the emoji. It also draws what goes with the bubble: its quote, the emoji on it, and the light when somebody jumps to it.
class MessageTouch extends StatefulWidget {
  const MessageTouch({
    super.key,
    required this.sender,
    this.quote,
    this.customerReaction,
    this.studioReaction,
    this.onAnswer,
    this.entries,
    this.reactions,
    this.words = false,
    this.lit = false,
    required this.child,
  });

  final MessageSender sender;
  final BubbleQuote? quote;
  final String? customerReaction;
  final String? studioReaction;

  /// Null for a message that cannot be answered.
  final VoidCallback? onAnswer;
  final List<AppMenuEntry> Function()? entries;

  /// Null for a message that cannot get an emoji now.
  final LiftReactions? Function()? reactions;

  /// Only words: a single tap does nothing, so two can open the emoji. The quote then stands inside the bubble.
  final bool words;

  /// Somebody jumped to it.
  final bool lit;

  /// One of the bubbles, across the page.
  final Widget child;

  @override
  State<MessageTouch> createState() => _MessageTouchState();
}

class _MessageTouchState extends State<MessageTouch> with SingleTickerProviderStateMixin {
  static const _arm = 58.0;

  /// How far the emoji hang out under the bubble.
  static const _pillHangs = 14.0;

  late final _clock = InkClock(this, _step);
  final _bubble = GlobalKey();
  final _back = InkSpring(0, damping: 0.72);
  final _pop = InkSpring(1, stiffness: 460, damping: 0.38);
  final _big = InkSpring(0, stiffness: 260, damping: 0.5);

  double _x = 0;
  double _pulled = 0;
  double _time = 0;
  bool _held = false;
  bool _armed = false;

  /// The blot left as a drop.
  bool _gone = false;
  bool _moving = false;

  /// The right edge of the bubble and its middle, and how wide the page is here.
  double _right = 0;
  double _middle = 0;
  double _width = 0;

  bool _hover = false;

  /// The emoji on it changed just now.
  bool _fresh = false;

  bool get _calm => MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  InkLook get _look => DisplayScope.of(context).components;

  @override
  void didUpdateWidget(MessageTouch old) {
    super.didUpdateWidget(old);
    if (old.customerReaction == widget.customerReaction && old.studioReaction == widget.studioReaction) return;
    _fresh = true;
    // Once is enough: what lifts off the page is a copy, and its emoji would fall again.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _fresh = false);
    });
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  void _start(DragStartDetails _) {
    final box = context.findRenderObject()! as RenderBox, bubble = _bubble.currentContext?.findRenderObject();
    if (bubble is! RenderBox) return;
    final at = bubble.localToGlobal(Offset.zero, ancestor: box);
    _right = at.dx + bubble.size.width - _x;
    _middle = at.dy + bubble.size.height / 2;
    _width = box.size.width;
    _pulled = -_x;
    _held = true;
    _gone = false;
    setState(() => _moving = true);
    _clock.wake();
  }

  void _update(DragUpdateDetails d) {
    if (!_held) return;
    _pulled -= d.delta.dx;
    final w = math.max(0.0, _pulled);
    _x = -(w > _arm ? _arm + TactileMotionConfig.of(context).rubberBand(w - _arm, 34) : w);
    _back.jump(_x);
    final on = w > (_armed ? _arm - 8 : _arm);
    if (on != _armed) {
      _armed = on;
      _big.to = on ? 1 : 0;
      if (on) {
        _pop.velocity = 10;
        TactileHaptics.impact();
        InkStage.of(context)?.spray(_spotOnScreen, _colors.$1);
      } else {
        TactileHaptics.selection();
      }
    }
    _clock.wake();
  }

  void _drop() {
    if (!_held) return;
    _held = false;
    _back.to = 0;
    _clock.wake();
    if (!_armed) return;
    _armed = false;
    final answer = widget.onAnswer!;
    _gone = InkStage.of(context)?.fall(_spotOnScreen, _colors.$1, answer) ?? false;
    if (!_gone) answer();
  }

  /// Where the blot is: behind the message, in the room it left.
  Offset get _spot => Offset(math.min(_width - 26, _right + _x + 38), _middle);
  Offset get _spotOnScreen => (context.findRenderObject()! as RenderBox).localToGlobal(_spot);

  /// The ink, the lighter ink that shows past it, and what is drawn on it.
  (Color, Color, Color) get _colors => Theme.of(context).brightness == Brightness.dark
      ? (Palette.navy100, Palette.azure600, Palette.navy900)
      : (Palette.navy900, Palette.azure300, Palette.white);

  bool _step(double dt) {
    if (!_held) {
      _back.step(dt);
      if (_back.still || _calm) _back.jump(0);
      _x = _back.x;
    }
    _time += dt;
    if (_calm) {
      _pop.jump(1);
      _big.jump(_armed ? 1 : 0);
    } else {
      _pop.step(dt);
      _big.step(dt);
    }
    if (_held) return true;
    if (_x == 0 && _back.to == 0) {
      _big.jump(0);
      _pop.jump(1);
      setState(() => _moving = false);
      return false;
    }
    return true;
  }

  // ── drawing ──

  @override
  Widget build(BuildContext context) {
    final desk = context.onDesk, answer = widget.onAnswer;
    final quote = widget.quote, marked = widget.customerReaction != null || widget.studioReaction != null;
    final client = widget.sender == MessageSender.client;
    Widget body = BubbleScope(quote: widget.words ? quote : null, wrap: _frame, child: widget.child);
    if (quote != null && !widget.words) {
      // A picture, a file or a recording keeps its bubble whole: what it answers stands over it.
      body = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: client ? CrossAxisAlignment.start : CrossAxisAlignment.end,
        spacing: Space.xs,
        children: [
          ConstrainedBox(constraints: const BoxConstraints(maxWidth: 248), child: QuoteBlock(quote, fill: false)),
          SizedBox(width: double.infinity, child: body),
        ],
      );
    }
    final (ink, plate, on) = _colors;
    body = Stack(
      clipBehavior: Clip.none,
      children: [
        if (_moving) ...[
          Positioned.fill(
            child: CustomPaint(painter: _BlotPainter(this, ink: _look.hasInk ? ink : null, plate: plate, block: context.colors.actionPrimary)),
          ),
          AnimatedBuilder(
            animation: _clock,
            child: AppGlyphIcon(AppIcons.reply, size: 22, color: _look.hasInk ? on : context.colors.textOnPrimary),
            builder: (_, child) {
              final k = (_x.abs() / _arm).clamp(0.0, 1.0);
              return Positioned(
                left: _spot.dx - 11,
                top: _spot.dy - 11,
                child: Opacity(
                  opacity: _gone ? 0 : ((k - 0.45) * 3).clamp(0.0, 1.0),
                  child: Transform.scale(scale: math.max(0.01, inkLerp(0.4, 1, k) * _pop.x), child: child),
                ),
              );
            },
          ),
        ],
        // Always there, so nothing in the bubble starts over when it is pulled (a loaded picture, a playing recording).
        AnimatedBuilder(
          animation: _clock,
          child: body,
          builder: (_, child) => Transform.translate(offset: Offset(_x, 0), child: child),
        ),
      ],
    );
    body = Padding(padding: EdgeInsets.only(bottom: marked ? _pillHangs + 4 : 0), child: body);
    if (desk && (answer != null || widget.reactions != null)) {
      body = MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: body,
      );
    }
    return Semantics(
      customSemanticsActions: {if (answer != null) const CustomSemanticsAction(label: 'תשובה להודעה'): answer},
      child: RawGestureDetector(
        gestures: {
          if (answer != null)
            InnerDragRecognizer: GestureRecognizerFactoryWithHandlers<InnerDragRecognizer>(
              () => InnerDragRecognizer(margin: 20, debugOwner: this),
              (r) => r
                ..screen = MediaQuery.sizeOf(context).width
                ..onStart = _start
                ..onUpdate = _update
                ..onEnd = ((_) => _drop())
                ..onCancel = _drop,
            ),
        },
        child: body,
      ),
    );
  }

  /// The bubble itself: held, lit, with the emoji on it, and on a computer with its buttons beside it.
  Widget _frame(Widget bubble) {
    final c = context.colors, desk = context.onDesk;
    final client = widget.sender == MessageSender.client;
    final entries = widget.entries;
    final marked = widget.customerReaction != null || widget.studioReaction != null;
    Widget out = bubble;
    if (marked) {
      out = Stack(
        clipBehavior: Clip.none,
        children: [
          out,
          PositionedDirectional(
            bottom: -_pillHangs,
            start: 10,
            child: ReactionPill(customer: widget.customerReaction, studio: widget.studioReaction, fresh: _fresh),
          ),
        ],
      );
    }
    if (entries != null) {
      out = AppContextMenu(
        entries: desk ? entries() : const [],
        child: AppLift(
          entries: entries,
          reactions: widget.reactions,
          twice: widget.words,
          atEnd: !client,
          hangs: marked ? _pillHangs : 0,
          child: out,
        ),
      );
    }
    // Outside of what lifts: a copy of that stands over the page for a while, and a key can only be in one place.
    out = KeyedSubtree(key: _bubble, child: out);
    final light = AnimatedOpacity(
      opacity: widget.lit ? 1 : 0,
      duration: const Duration(milliseconds: 220),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: Radii.circular(Radii.lg + 3),
          border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Palette.azure600 : Palette.azure300, width: 3),
        ),
      ),
    );
    out = Stack(
      clipBehavior: Clip.none,
      children: [
        out,
        Positioned.fill(left: -4, top: -4, right: -4, bottom: -4, child: IgnorePointer(child: light)),
      ],
    );
    if (!desk) return out;
    // The far side stays open, with the buttons or without them.
    if (widget.onAnswer == null && widget.reactions == null) return Padding(padding: EdgeInsetsDirectional.only(start: client ? 0 : 40, end: client ? 40 : 0), child: out);
    final tools = Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.xs),
      child: _BubbleTools(shown: _hover, onAnswer: widget.onAnswer, reactions: widget.reactions, ink: c.iconSecondary),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: client ? [Flexible(child: out), tools] : [tools, Flexible(child: out)],
    );
  }
}

/// The ink that wells up behind a message that is pulled aside, and spreads into a blot when it is enough.
class _BlotPainter extends CustomPainter {
  _BlotPainter(this.state, {required this.ink, required this.plate, required this.block}) : super(repaint: state._clock);

  final _MessageTouchState state;

  /// Null in the look without ink: a plain disc in the colour [block].
  final Color? ink;
  final Color plate;
  final Color block;

  static final _blot = InkBlob(0, 0, 18, 23, points: 26, rough: 0.07, spikes: 4, spikeLength: 0.22);

  @override
  void paint(Canvas canvas, Size size) {
    final k = (state._x.abs() / _MessageTouchState._arm).clamp(0.0, 1.0), s = state._gone ? 0.0 : inkSmooth(k);
    if (s <= 0.02) return;
    final at = state._spot, pop = state._pop.x, big = state._big.x, color = ink;
    if (color == null) {
      canvas.drawCircle(at, 17 * inkLerp(0.5, 1, k) * pop, Paint()..color = block.withValues(alpha: s));
      return;
    }
    final flows = state._look.flows && !state._calm;
    final size0 = inkLerp(0.25, 1, s) * inkLerp(1, 1.16, big) * pop;
    // The neck that still ties it to the message, until it is a blot of its own.
    final neck = flows ? 11 * s * (1 - big * 1.6).clamp(0.0, 1.0) : 0.0;
    final from = state._right + state._x - 3, to = at.dx - 13 * size0;
    void blot(Color color, Offset shift) {
      final fill = Paint()..color = color;
      canvas
        ..save()
        ..translate(at.dx + shift.dx, at.dy + shift.dy)
        ..drawPath(_blot.path(scale: size0, time: flows ? state._time * 2 : 0, wobble: flows ? 0.03 + 0.05 * (1 - s) : 0), fill)
        ..restore();
      if (neck <= 0.5) return;
      final y = at.dy + shift.dy, x = at.dx + shift.dx;
      canvas.drawPath(
        Path()
          ..moveTo(from, y - neck * 1.3)
          ..quadraticBezierTo((from + to) / 2, y - neck * 0.25, x, y - 12 * size0)
          ..lineTo(x, y + 12 * size0)
          ..quadraticBezierTo((from + to) / 2, y + neck * 0.25, from, y + neck * 1.3)
          ..close(),
        fill,
      );
    }

    blot(plate, const Offset(2.5, 3));
    blot(color, Offset.zero);
  }

  @override
  bool shouldRepaint(_BlotPainter old) => old.ink != ink || old.plate != plate || old.block != block;
}

/// The emoji on a message, on a chip that hangs from its lower edge. The same emoji from both sides is shown once, with
/// their number.
class ReactionPill extends StatefulWidget {
  const ReactionPill({super.key, this.customer, this.studio, this.fresh = false});

  final String? customer;
  final String? studio;

  /// It was put there just now: it falls into its place.
  final bool fresh;

  @override
  State<ReactionPill> createState() => _ReactionPillState();
}

class _ReactionPillState extends State<ReactionPill> with SingleTickerProviderStateMixin {
  late final _drop = AnimationController(vsync: this, duration: const Duration(milliseconds: 420), value: 1);

  @override
  void initState() {
    super.initState();
    if (widget.fresh) _drop.forward(from: 0);
  }

  @override
  void didUpdateWidget(ReactionPill old) {
    super.didUpdateWidget(old);
    if (old.customer != widget.customer || old.studio != widget.studio) _drop.forward(from: 0);
  }

  @override
  void dispose() {
    _drop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors, customer = widget.customer, studio = widget.studio;
    final same = customer != null && customer == studio;
    final calm = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final pill = Container(
      height: 24,
      constraints: const BoxConstraints(minWidth: 32),
      padding: const EdgeInsets.symmetric(horizontal: 7),
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: Radii.circular(12),
        border: Border.all(color: c.borderDefault),
        boxShadow: Theme.of(context).brightness == Brightness.dark ? null : const [BoxShadow(color: Color(0x240A1F4D), offset: Offset(0, 2), blurRadius: 5)],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 3,
        children: [
          Text([?customer, if (!same) ?studio].join(' '), textScaler: TextScaler.noScaling, style: const TextStyle(fontSize: 14, height: 1.2)),
          if (same) Text('2', style: AppText.caption.copyWith(color: c.textSecondary)),
        ],
      ),
    );
    return Semantics(
      label: [if (customer != null) 'תגובת הלקוח: $customer', if (studio != null) 'התגובה שלכם: $studio'].join(', '),
      excludeSemantics: true,
      child: calm
          ? pill
          : AnimatedBuilder(
              animation: _drop,
              child: pill,
              builder: (_, child) {
                final t = inkSpringAt(_drop.value * 0.42, stiffness: 520, damping: 0.62);
                return Opacity(
                  opacity: (_drop.value * 5).clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(0, _drop.isCompleted ? 0 : -40 * (1 - t)),
                    child: Transform.scale(scale: _drop.isCompleted ? 1 : inkLerp(2, 1, t), child: child),
                  ),
                );
              },
            ),
    );
  }
}

/// Beside a bubble under the mouse: answer it, put an emoji on it. They keep their room, so nothing moves when they show.
class _BubbleTools extends StatefulWidget {
  const _BubbleTools({required this.shown, required this.onAnswer, required this.reactions, required this.ink});

  final bool shown;
  final VoidCallback? onAnswer;
  final LiftReactions? Function()? reactions;
  final Color ink;

  @override
  State<_BubbleTools> createState() => _BubbleToolsState();
}

class _BubbleToolsState extends State<_BubbleTools> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final reactions = widget.reactions?.call(), answer = widget.onAnswer;
    return AnimatedOpacity(
      opacity: widget.shown || _open ? 1 : 0,
      duration: const Duration(milliseconds: 120),
      child: ExcludeFocus(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (answer != null) AppIconButton(icon: AppIcons.reply, onPressed: answer, semanticLabel: 'תשובה', quiet: true),
            if (reactions != null)
              AppPopover(
                builder: (context, toggle, open) {
                  if (open != _open) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? setState(() => _open = open) : null);
                  return AppIconButton(icon: AppIcons.smile, onPressed: toggle, semanticLabel: 'תגובה', quiet: true);
                },
                panel: (context, close) => SizedBox(
                  width: 8 * 44,
                  child: Wrap(
                    children: [
                      for (final emoji in reactions.more.isEmpty ? reactions.choices : reactions.more)
                        EmojiButton(
                          emoji,
                          picked: emoji == reactions.picked,
                          onTap: () {
                            close();
                            reactions.onPick(emoji == reactions.picked ? null : emoji);
                          },
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

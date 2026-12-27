import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_desk.dart';
import 'app_glyph.dart';
import 'app_icons.dart';
import 'app_menu.dart';
import 'app_overlays.dart';
import 'motion/tactile_physics.dart';
import 'pressable.dart';

/// The emoji that can be put on what is held.
class LiftReactions {
  const LiftReactions({required this.onPick, this.picked, this.choices = usual, this.more = const []});

  /// Told the emoji that was chosen, or null when the one that is there was tapped again: it is taken off.
  final ValueChanged<String?> onPick;

  /// The one that is there now.
  final String? picked;
  final List<String> choices;

  /// Behind the plus at the end; none leaves it out.
  final List<String> more;

  static const usual = ['👍', '🖤', '😂', '😮', '🙏', '🔥'];

  static const all = [
    ...usual, //
    '❤️', '😍', '🥰', '😊', '😉', '😎', '🤩', '🥹', '😅', '🤔', '😢', '🙈', //
    '👌', '👏', '🙌', '🤝', '💪', '✌️', '🤞', '👀', '✅', '💯', '⭐', '✨', //
    '🎉', '🖋️', '🎨', '📍', '📅', '⏰',
  ];
}

/// Something a finger can hold: after a moment it lifts off the page, the page goes dim, and what can be done with it
/// opens beside it. A tap beside it puts it back.
///
/// It answers a finger only. On a computer the same entries belong under the right mouse button ([AppContextMenu]).
class AppLift extends StatefulWidget {
  const AppLift({super.key, required this.entries, this.reactions, this.inset = 0, this.radius = 0, this.twice = false, this.atEnd = false, this.hangs = 0, required this.child});

  /// Asked for when it opens, so that they say how things are then. None, and it does not lift.
  final List<AppMenuEntry> Function() entries;
  final LiftReactions? Function()? reactions;

  /// How much narrower it gets on each side, and its corners, while it is off the page: a row that spans the page turns
  /// into a card. Without them it has a form of its own.
  final double inset;
  final double radius;

  /// Two quick taps open the [reactions] alone. A single tap inside then has to wait for a second one, so this is for
  /// something that a tap does nothing with.
  final bool twice;

  /// It stands at the end side of the page, and its menu hangs from there.
  final bool atEnd;

  /// How much of it hangs out under its own box: the menu keeps clear of that.
  final double hangs;
  final Widget child;

  /// How long to hold.
  static const hold = Duration(milliseconds: 420);

  @override
  State<AppLift> createState() => _AppLiftState();
}

class _AppLiftState extends State<AppLift> {
  final _box = GlobalKey();
  bool _lifted = false;

  /// Where it stands on the screen now; null once it is gone.
  Rect? _place() {
    final box = mounted ? _box.currentContext?.findRenderObject() : null;
    return box is RenderBox && box.attached && box.hasSize ? MatrixUtils.transformRect(box.getTransformTo(null), Offset.zero & box.size) : null;
  }

  Future<void> _open({bool emojiOnly = false}) async {
    final place = _place();
    if (place == null || _lifted) return;
    final entries = emojiOnly ? const <AppMenuEntry>[] : widget.entries(), reactions = widget.reactions?.call();
    if (entries.isEmpty && reactions == null) return;
    TactileHaptics.impact();
    final route = _LiftRoute(
      label: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      from: place,
      place: _place,
      entries: entries,
      reactions: reactions,
      inset: widget.inset,
      radius: widget.radius,
      atEnd: widget.atEnd,
      hangs: widget.hangs,
      child: DeskScope(desk: Desk.of(context), child: InheritedTheme.captureAll(context, widget.child)),
    );
    setState(() => _lifted = true);
    Navigator.of(context, rootNavigator: true).push(route).ignore();
    await route.completed;
    if (mounted) setState(() => _lifted = false);
  }

  @override
  Widget build(BuildContext context) {
    const touch = {PointerDeviceKind.touch, PointerDeviceKind.stylus};
    return RawGestureDetector(
      gestures: {
        LongPressGestureRecognizer: GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
          () => LongPressGestureRecognizer(duration: AppLift.hold, supportedDevices: touch, debugOwner: this),
          (r) => r.onLongPress = _open,
        ),
        if (widget.twice && widget.reactions != null)
          DoubleTapGestureRecognizer: GestureRecognizerFactoryWithHandlers<DoubleTapGestureRecognizer>(
            () => DoubleTapGestureRecognizer(supportedDevices: touch, debugOwner: this),
            (r) => r.onDoubleTap = (() => _open(emojiOnly: true)),
          ),
      },
      child: Visibility(
        key: _box,
        visible: !_lifted,
        maintainSize: true,
        maintainAnimation: true,
        maintainState: true,
        maintainSemantics: true,
        child: widget.child,
      ),
    );
  }
}

class _LiftRoute extends PopupRoute<void> {
  _LiftRoute({
    required this.label,
    required this.from,
    required this.place,
    required this.entries,
    required this.reactions,
    required this.inset,
    required this.radius,
    required this.atEnd,
    required this.hangs,
    required this.child,
  }) : super(requestFocus: false);

  final String label;
  final Rect from;
  final Rect? Function() place;
  final List<AppMenuEntry> entries;
  final LiftReactions? reactions;
  final double inset;
  final double radius;
  final bool atEnd;
  final double hangs;
  final Widget child;

  @override
  Color get barrierColor => Palette.night950.withValues(alpha: 0.42);

  @override
  bool get barrierDismissible => true;

  @override
  String get barrierLabel => label;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 460);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 200);

  // The page is dim long before the last of the springs is still.
  @override
  Curve get barrierCurve => const Interval(0, 0.4, curve: Curves.easeOut);

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) => _LiftPage(route: this, animation: animation);
}

/// Up to its place, a little over it, and still at the end: a spring as a curve.
class _Bounce extends Curve {
  const _Bounce();

  @override
  double transformInternal(double t) => 1 - math.exp(-7 * t) * math.cos(7.5 * t);
}

class _LiftPage extends StatelessWidget {
  const _LiftPage({required this.route, required this.animation});

  final _LiftRoute route;
  final Animation<double> animation;

  static const _gap = 10.0, _line = 46.0, _width = 252.0, _bar = 50.0;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context), screen = media.size, c = context.colors;
    final calm = media.disableAnimations;
    final entries = route.entries, reactions = route.reactions, from = route.from;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // Everything has a known height, so it is placed before it is drawn.
    final top = media.padding.top + Space.sm + (reactions == null ? 0.0 : _bar + _gap);
    final bottom = screen.height - math.max(media.viewInsets.bottom, media.padding.bottom) - Space.md;
    final whole = entries.isEmpty ? 0.0 : entries.length * _line + (entries.length - 1) + 8;
    final under = route.hangs + _gap;
    final held = math.min(from.height, math.max(96.0, bottom - top - (entries.isEmpty ? 0.0 : under + whole)));
    final menu = math.min(whole, math.max(_line * 2, bottom - top - held - under));
    final y = from.top.clamp(top, math.max(top, bottom - held - (entries.isEmpty ? 0 : under + menu))).toDouble();
    final to = Rect.fromLTWH(from.left + route.inset, y, from.width - route.inset * 2, held);
    // The menu and the emoji hang from the side the held thing stands at.
    final right = rtl != route.atEnd;
    final buttons = reactions == null ? 0 : reactions.choices.length + (reactions.more.isEmpty ? 0 : 1);
    final button = math.min(44.0, (screen.width - 34) / math.max(1, buttons));
    double x(double width) => (right ? to.right - width : to.left).clamp(Space.md, math.max(Space.md, screen.width - Space.md - width));

    void pick(VoidCallback done) {
      Navigator.of(context).pop();
      done();
    }

    final up = CurvedAnimation(parent: animation, curve: calm ? const Threshold(0) : const _Bounce(), reverseCurve: Curves.easeInOutCubic);
    final shown = CurvedAnimation(parent: animation, curve: const Interval(0, 0.35, curve: Curves.easeOut), reverseCurve: const Interval(0.3, 1));
    final night = Theme.of(context).brightness == Brightness.dark;
    final shadow = BoxShadow(color: const Color(0xFF050B1C).withValues(alpha: 0.42), offset: const Offset(0, 14), blurRadius: 34, spreadRadius: -8);

    final card = route.radius == 0
        ? route.child
        : DecoratedBox(
            decoration: BoxDecoration(color: c.bgSurface, borderRadius: Radii.circular(route.radius), boxShadow: [shadow]),
            child: ClipRRect(borderRadius: Radii.circular(route.radius), child: route.child),
          );

    return Stack(
      children: [
        AnimatedBuilder(
          animation: up,
          child: IgnorePointer(
            child: Material(
              type: MaterialType.transparency,
              // Too tall for the screen (a long message): its beginning.
              child: ClipRect(
                clipper: held < from.height ? null : const _NoClip(),
                child: OverflowBox(alignment: Alignment.topCenter, minHeight: held, maxHeight: held < from.height ? from.height : held, child: card),
              ),
            ),
          ),
          builder: (context, child) {
            final back = animation.status == AnimationStatus.reverse || animation.status == AnimationStatus.dismissed;
            // On the way back it goes to where the thing is by now: what was chosen may have moved it, or taken it away.
            final home = back ? route.place() : from;
            final t = up.value, at = Rect.lerp(home ?? to, to, t)!;
            final small = calm || back ? 1.0 : 0.96 + 0.04 * t;
            return Positioned(
              left: at.left,
              top: at.top,
              width: at.width,
              height: held,
              child: Opacity(opacity: home == null ? t.clamp(0.0, 1.0) : 1, child: Transform.scale(scale: small, child: child)),
            );
          },
        ),
        if (entries.isNotEmpty)
          Positioned(
            left: x(_width),
            top: to.bottom + under,
            width: _width,
            height: menu,
            child: _Grown(
              up: up,
              shown: shown,
              calm: calm,
              from: 0.6,
              slide: -14,
              alignment: right ? Alignment.topRight : Alignment.topLeft,
              child: Semantics(
                scopesRoute: true,
                explicitChildNodes: true,
                child: Container(
                  decoration: BoxDecoration(
                    color: c.bgSurface,
                    borderRadius: Radii.circular(18),
                    border: night ? Border.all(color: c.borderDefault) : null,
                    boxShadow: [shadow],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Material(
                    type: MaterialType.transparency,
                    child: ListView.separated(
                      padding: EdgeInsets.symmetric(vertical: night ? 3 : 4),
                      physics: menu < whole ? null : const NeverScrollableScrollPhysics(),
                      itemCount: entries.length,
                      separatorBuilder: (_, _) => Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: Space.lg), color: c.borderDefault),
                      itemBuilder: (_, i) => AppMenuItem(entry: entries[i], height: _line, onTap: () => pick(entries[i].onSelected)),
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (reactions != null)
          Positioned(
            left: x(button * buttons + 10),
            top: to.top - _bar - _gap,
            width: button * buttons + 10,
            height: _bar,
            child: _Grown(
              up: up,
              shown: shown,
              calm: calm,
              from: 0.5,
              slide: 16,
              alignment: right ? const Alignment(0.6, 1) : const Alignment(-0.6, 1),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(color: c.bgSurface, borderRadius: Radii.circular(_bar / 2), border: night ? Border.all(color: c.borderDefault) : null, boxShadow: [shadow]),
                child: Material(
                  type: MaterialType.transparency,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final (i, emoji) in reactions.choices.indexed)
                        _popIn(
                          i,
                          calm,
                          EmojiButton(
                            emoji,
                            size: button - (night ? 1 : 0),
                            picked: emoji == reactions.picked,
                            onTap: () => pick(() => reactions.onPick(emoji == reactions.picked ? null : emoji)),
                          ),
                        ),
                      if (reactions.more.isNotEmpty)
                        _popIn(
                          reactions.choices.length,
                          calm,
                          Pressable(
                            semanticLabel: 'עוד תגובות',
                            borderRadius: Radii.full,
                            onTap: () {
                              // The page under this one: this one is on its way out.
                              final page = Navigator.of(context).context;
                              pick(() => showEmojiSheet(page, reactions));
                            },
                            builder: (_, pressed) => Container(
                              width: button - (night ? 1 : 0),
                              height: 44,
                              alignment: Alignment.center,
                              child: Container(
                                width: 32,
                                height: 32,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(color: pressed ? c.bgAccentSubtle : c.bgSubtle, shape: BoxShape.circle),
                                child: AppGlyphIcon(AppIcons.plus, size: 20, color: c.iconPrimary),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// The emoji come out one after another.
  Widget _popIn(int i, bool calm, Widget child) => calm
      ? child
      : ScaleTransition(
          scale: CurvedAnimation(parent: animation, curve: Interval(0.08 + i * 0.05, math.min(1, 0.62 + i * 0.05), curve: const _Bounce()), reverseCurve: const Threshold(0)),
          child: child,
        );
}

/// Shows a thing that is as large as it is, beyond its box: its shadow.
class _NoClip extends CustomClipper<Rect> {
  const _NoClip();

  @override
  Rect getClip(Size size) => (Offset.zero & size).inflate(80);

  @override
  bool shouldReclip(_NoClip old) => false;
}

/// Grows out of the side it hangs from.
class _Grown extends StatelessWidget {
  const _Grown({required this.up, required this.shown, required this.calm, required this.from, required this.slide, required this.alignment, required this.child});

  final Animation<double> up;
  final Animation<double> shown;
  final bool calm;
  final double from;
  final double slide;
  final Alignment alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: shown,
    child: calm
        ? child
        : AnimatedBuilder(
            animation: up,
            child: child,
            builder: (context, child) => Transform.translate(
              offset: Offset(0, slide * (1 - up.value)),
              child: Transform.scale(scale: from + (1 - from) * up.value, alignment: alignment, child: child),
            ),
          ),
  );
}

/// One emoji to choose; [picked] is the one that is there now.
class EmojiButton extends StatelessWidget {
  const EmojiButton(this.emoji, {super.key, required this.onTap, this.size = 44, this.picked = false});

  final String emoji;
  final double size;
  final bool picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: picked,
    child: Pressable(
      onTap: onTap,
      borderRadius: Radii.full,
      semanticLabel: picked ? 'הסרת התגובה $emoji' : 'תגובה $emoji',
      builder: (_, pressed) => Container(
        width: size,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: picked || pressed ? context.colors.bgAccentSubtle : null, borderRadius: Radii.circular(Radii.full)),
        child: ExcludeSemantics(
          child: Text(emoji, textAlign: TextAlign.center, textScaler: TextScaler.noScaling, style: const TextStyle(fontSize: 25, height: 1.2)),
        ),
      ),
    ),
  );
}

/// All the emoji there are to choose from.
Future<void> showEmojiSheet(BuildContext context, LiftReactions reactions) => showAppSheet<void>(
  context,
  title: 'תגובה להודעה',
  body: Builder(builder: (context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: Space.xs,
    runSpacing: Space.xs,
    children: [
      for (final emoji in reactions.more)
        EmojiButton(
          emoji,
          size: 48,
          picked: emoji == reactions.picked,
          onTap: () {
            Navigator.of(context).pop();
            reactions.onPick(emoji == reactions.picked ? null : emoji);
          },
        ),
    ],
  )),
);

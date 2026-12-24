import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'motion/ink_soft.dart' show inkFlows;
import 'motion/ink_wash.dart';
import 'motion/press_touch.dart';
import 'motion/tactile_physics.dart';
import 'motion/tactile_spring_wrapper.dart';

/// How a [Pressable] moves under the finger.
enum PressMotion {
  /// Squeezes, leans toward the finger and springs back (buttons, chips, cards, icon buttons).
  spring,

  /// Only squeezes (things that should not drift, such as a field that opens a picker).
  squeeze,

  /// Stays still; the pressed colour is the only feedback (rows that span a list, items of a bar that moves its own
  /// indicator).
  none,
}

/// Tap target with pressed, mouse-hover and keyboard-focus states, used by every
/// interactive component so they share one behaviour on touch, mouse and keys.
///
/// A press is physical (see [TactileSpringWrapper] and [motion]) and works the way iOS buttons do: letting go anywhere
/// over the target, or a little outside it, is a tap, even after the finger moved; dragging well away cancels it; a
/// scroll or a sheet drag that takes the gesture cancels it too. A tap that takes effect gives a light haptic tick.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.builder,
    this.onTap,
    this.borderRadius = Radii.md,
    this.semanticLabel,
    this.isButton = true,
    this.motion = PressMotion.spring,
    this.hoverTint = true,
    this.wash = false,
    this.onFocusLit,
  });

  final Widget Function(BuildContext context, bool pressed) builder;
  final VoidCallback? onTap;
  final double borderRadius;
  final String? semanticLabel;
  final bool isButton;
  final PressMotion motion;

  /// Under a mouse pointer the target takes a light tint, so a computer shows what a click would hit. Components that
  /// draw their own hover state turn it off.
  final bool hoverTint;

  /// A card: where the ink itself moves, a press spreads thinned ink inside it from the finger ([InkWash]) instead of
  /// the pressed colour.
  final bool wash;

  /// For a target that shows the keyboard's focus by itself (a field lights its own frame): told when to, and no ring is
  /// drawn around the whole of it.
  final ValueChanged<bool>? onFocusLit;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;
  bool _focused = false;
  bool _hovered = false;
  final _touch = PressTouch();

  bool get _enabled => widget.onTap != null;

  void _set(bool v) {
    if (_pressed != v) setState(() => _pressed = v);
  }

  @override
  void dispose() {
    _touch.dispose();
    super.dispose();
  }

  void _tapDown(TapDownDetails details) {
    _set(true);
    _touch.down(details.localPosition);
  }

  void _tapCancel() {
    _set(false);
    _touch.up(cancelled: true);
  }

  void _tapUp(TapUpDetails details) {
    _set(false);
    _touch.up();
    final box = context.findRenderObject();
    if (box is! RenderBox) return;
    final margin = TactileMotionConfig.of(context).pressCancelMargin;
    if (!(Offset.zero & box.size).inflate(margin).contains(details.localPosition)) return;
    if (widget.motion != PressMotion.none) TactileHaptics.impact();
    PressTouch.tapped(details.globalPosition);
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final washes = widget.wash && inkFlows(context);
    Widget body = widget.builder(context, _pressed && !washes);
    if (washes) body = InkWash(radius: widget.borderRadius, child: body);
    Widget content = DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: Radii.circular(widget.borderRadius),
        color: _hovered && widget.hoverTint && _enabled ? c.textPrimary.withValues(alpha: 0.05) : null,
        border: _focused ? Border.all(color: c.borderFocus, width: Strokes.thick) : null,
      ),
      child: PressTouchScope(touch: _touch, child: body),
    );
    if (widget.motion != PressMotion.none) {
      content = TactileSpringWrapper(enabled: _enabled, follow: widget.motion == PressMotion.spring, child: content);
    }
    return Semantics(
      button: widget.isButton,
      enabled: _enabled,
      label: widget.semanticLabel,
      child: FocusableActionDetector(
        enabled: _enabled,
        mouseCursor: _enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onShowFocusHighlight: widget.onFocusLit ?? (v) => setState(() => _focused = v),
        onShowHoverHighlight: (v) => setState(() => _hovered = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap?.call()),
          // What Enter sends in a browser; the space bar sends the one above.
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(onInvoke: (_) => widget.onTap?.call()),
        },
        child: RawGestureDetector(
          behavior: HitTestBehavior.opaque,
          gestures: {
            if (_enabled)
              TapGestureRecognizer: GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                // No slop: moving the finger does not cancel the tap. Only another recognizer (a scroll, a drag)
                // winning the arena does, and [_tapUp] ignores a release far outside the target.
                () => TapGestureRecognizer(preAcceptSlopTolerance: null, postAcceptSlopTolerance: null, debugOwner: this),
                (r) => r
                  ..onTapDown = _tapDown
                  ..onTapUp = _tapUp
                  ..onTapCancel = _tapCancel,
              ),
          },
          child: content,
        ),
      ),
    );
  }
}

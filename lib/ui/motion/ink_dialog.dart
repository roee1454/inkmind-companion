import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../brand/ink_curtain.dart';
import '../app_desk.dart';
import '../dialog_enter.dart';
import 'ink_live.dart';
import 'ink_mesh.dart';
import 'ink_soft.dart';
import 'ink_spill.dart';
import 'press_touch.dart';

/// Shows a dialog on the app's surface with [builder]'s content. In the looks that flow it comes in ink: gently, a rim of
/// ink runs out from under it and back; lively, a blot grows from where the screen was touched into the dialog, and the
/// ink runs down off it.
Future<T?> showInkDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  required BoxConstraints constraints,
  bool useRootNavigator = true,
  Color? color,
  Color? barrierColor,
}) {
  final flows = inkFlows(context);
  final surface = color ?? context.colors.bgSurface;
  // Read here: the dialog itself opens over the whole app, outside the page's scope.
  final onDesk = context.onDesk;
  Widget content(BuildContext context) =>
      onDesk ? DeskScope(desk: Desk.card, child: DialogEnter(child: Builder(builder: builder))) : Builder(builder: builder);
  List<BoxShadow> shadows(BuildContext context) => onDesk ? DeskShadows.float(context) : const [];
  return showDialog<T>(
    context: context,
    useRootNavigator: useRootNavigator,
    barrierColor: barrierColor ?? (onDesk ? context.colors.bgOverlay : null),
    builder: (dialogContext) => Dialog(
      backgroundColor: flows ? Colors.transparent : surface,
      surfaceTintColor: Colors.transparent,
      elevation: flows || onDesk ? 0 : null,
      insetPadding: const EdgeInsets.all(Space.xl),
      shape: RoundedRectangleBorder(borderRadius: Radii.circular(Radii.xl)),
      clipBehavior: flows || onDesk ? Clip.none : Clip.antiAlias,
      child: ConstrainedBox(
        constraints: constraints,
        child: flows
            ? InkDialogCard(color: surface, radius: Radii.xl, shadows: shadows(dialogContext), from: PressTouch.recent, child: Builder(builder: content))
            : onDesk
            ? _card(surface, Radii.xl, shadows(dialogContext), Builder(builder: content))
            : Builder(builder: content),
      ),
    ),
    // The card brings its own way in, so the route shows it at once; it still fades out with the route.
    animationStyle: flows ? const AnimationStyle(duration: Duration(milliseconds: 160), curve: Threshold(0), reverseCurve: Curves.easeIn) : null,
  );
}

Widget _card(Color color, double radius, List<BoxShadow> shadows, Widget child) {
  final card = Material(color: color, borderRadius: Radii.circular(radius), clipBehavior: Clip.antiAlias, child: child);
  return shadows.isEmpty ? card : DecoratedBox(decoration: BoxDecoration(borderRadius: Radii.circular(radius), boxShadow: shadows), child: card);
}

/// The card of a dialog that comes in ink, once, when it first appears.
class InkDialogCard extends StatefulWidget {
  const InkDialogCard({super.key, required this.color, required this.radius, required this.child, this.from, this.shadows = const []});

  final Color color;
  final double radius;

  /// Under the card, once it stands: what floats over a computer's page.
  final List<BoxShadow> shadows;

  /// Where on the screen it was asked for; the middle of the card when null.
  final Offset? from;
  final Widget child;

  @override
  State<InkDialogCard> createState() => _InkDialogCardState();
}

class _InkDialogCardState extends State<InkDialogCard> with SingleTickerProviderStateMixin {
  late final _clock = InkClock(this, _step);
  double _since = 0;
  bool _lively = false;
  InkWave? _edge;
  final _drops = InkDrops(gravity: 1500);
  bool _let = false;
  Offset? _from;

  /// The drips under the card, for one 342 wide: where, how long, how wide.
  static const _hanging = [(58.0, 30.0, 12.0), (128.0, 18.0, 9.0), (214.0, 38.0, 14.0), (292.0, 22.0, 10.0)];
  static const _wide = 342.0;

  /// When the drips let go in the lively look, and when each look is done.
  static const _letGo = 0.74;
  double get _end => _lively ? 0.78 : 0.9;

  @override
  void initState() {
    super.initState();
    _clock.wake();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _lively = DisplayScope.of(context).components == InkLook.lively;
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  bool _step(double dt) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return true;
    final size = box.size;
    if (_edge == null) {
      _edge = InkWave(size.width, pull: 40, damping: 2.4)
        ..hit(size.width * 0.23, 150, 40)
        ..hit(size.width * 0.76, -120, 50);
      final from = widget.from;
      _from = from == null ? size.center(Offset.zero) : box.globalToLocal(from);
    }
    _since += dt;
    _edge!.step(dt);
    if (_lively && !_let && _since > _letGo) {
      _let = true;
      for (final (x, length, width) in _hanging) {
        _drops.add(InkFlight(size.width * x / _wide, size.height + length - width / 2, width / 2, tail: 2.2, vy: 30, dries: 120));
      }
    }
    _drops.step(dt);
    return _since < _end || !_drops.still;
  }

  @override
  Widget build(BuildContext context) {
    final curtain = inkCurtainColors(context);
    final card = _card(widget.color, widget.radius, widget.shadows, widget.child);
    return CustomPaint(
      painter: _RimPainter(this, ink: curtain.ink, splash: curtain.splash),
      foregroundPainter: _CoverPainter(this, ink: curtain.ink, splash: curtain.splash),
      child: AnimatedBuilder(
        animation: _clock,
        child: card,
        builder: (_, child) => _lively
            // Under the ink until the blot covers its place.
            ? Opacity(opacity: _since > 0.2 ? 1 : 0, child: child)
            : Opacity(
                opacity: inkSegment(_since, 0, 0.1),
                child: Transform.scale(scale: _scale, child: child),
              ),
      ),
    );
  }

  double get _scale => _since >= _end ? 1 : 0.93 + 0.07 * inkSpringAt(_since, damping: 0.62);
}

/// The gentle look: ink and paint that run out from under the card and draw back.
class _RimPainter extends CustomPainter {
  _RimPainter(this.state, {required this.ink, required this.splash}) : super(repaint: state._clock);

  final _InkDialogCardState state;
  final Color ink;
  final Color splash;

  @override
  void paint(Canvas canvas, Size size) {
    final s = state._since;
    if (state._lively || s >= state._end) return;
    final out = inkEaseOut(inkSegment(s, 0.08, 0.4)) * (1 - inkSmooth(inkSegment(s, 0.46, 0.86)));
    if (out < 0.01) return;
    final outline = inkBoxOutline(Offset.zero & size, state.widget.radius), mid = size.height / 2;
    final k = state._scale, c = size.center(Offset.zero);
    canvas
      ..save()
      ..translate(c.dx, c.dy)
      ..scale(k)
      ..translate(-c.dx, -c.dy);
    drawInkShape(canvas, [for (final (p, _) in outline) Offset(p.dx + 2 * out, p.dy + (p.dy > mid ? 8 * out : 0))], splash);
    drawInkShape(canvas, [for (final (p, _) in outline) Offset(p.dx, p.dy + (p.dy > mid ? (5 + 1.6 * math.sin(p.dx * 0.09)) * out : 0))], ink);
    final fill = Paint()..color = ink;
    for (final (x, length, width) in _InkDialogCardState._hanging) {
      canvas.drawPath(inkDrip(size.width * x / _InkDialogCardState._wide, size.height + 4 * out, length * out * 0.9, width * 0.85, root: 8), fill);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RimPainter old) => old.ink != ink || old.splash != splash;
}

/// The lively look: the blot that becomes the card, running down off it.
class _CoverPainter extends CustomPainter {
  _CoverPainter(this.state, {required this.ink, required this.splash}) : super(repaint: state._clock);

  final _InkDialogCardState state;
  final Color ink;
  final Color splash;

  static final _rough = InkBlob(0, 0, 1, 23, points: 40, spikes: 7, spikeLength: 0.28);

  @override
  void paint(Canvas canvas, Size size) {
    if (!state._lively) return;
    final s = state._since, edge = state._edge;
    final fill = Paint()..color = ink;
    if (s < state._end && edge != null) {
      final c = size.center(Offset.zero), from = state._from ?? c;
      final p = inkSpringAt(s, stiffness: 230, damping: 0.82);
      final run = inkEaseInOut(inkSegment(s, 0.17, 0.74));
      final reach = inkLerp(12, c.distance, p.clamp(0.0, 1.0)), square = inkSmooth(inkSegment(p, 0.3, 0.95));
      final at = Offset.lerp(from, c, (p * 1.3).clamp(0.0, 1.0))!;
      final outline = inkBoxOutline(Offset.zero & size, state.widget.radius);
      final body = [
        for (final (q, _) in outline)
          if (square >= 0.999)
            q
          else
            () {
              final angle = (q - c).direction;
              return Offset.lerp(at + Offset.fromDirection(angle, reach * _rough.reachAt(angle)), q, square)!;
            }(),
      ];
      void cover(double below, Color color) {
        if (run < 0.0005) return drawInkStar(canvas, Offset.lerp(at, c, square)!, body, color);
        // What is left of the ink: everything under a line that runs down the card.
        drawInkBelow(
          canvas,
          body,
          (x) => below + run * (size.height + 74) + edge.at(x) * math.min(1, run * 4) + 7 * math.sin(x * 0.03 + 2) * math.min(1, run * 3),
          color,
        );
      }

      cover(-14, splash);
      cover(0, ink);
      final long = inkEaseOut(inkSegment(s, 0.3, 0.7));
      if (long > 0 && !state._let) {
        // Once the ink has run off, the drips hang from under the card.
        canvas
          ..save()
          ..clipRect(Rect.fromLTRB(-40, size.height - (run > 0.8 ? 0 : 6), size.width + 40, size.height + 200));
        for (final (x, length, width) in _InkDialogCardState._hanging) {
          canvas.drawPath(inkDrip(size.width * x / _InkDialogCardState._wide, size.height - 1, length * long, width, root: 6), fill);
        }
        canvas.restore();
      }
    }
    state._drops.paint(canvas, ink);
  }

  @override
  bool shouldRepaint(_CoverPainter old) => old.ink != ink || old.splash != splash;
}

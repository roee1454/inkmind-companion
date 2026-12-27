import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';
import '../../theme/display_look.dart';
import '../../theme/tactile_motion_config.dart';
import 'ink_sheet.dart';
import 'ink_soft.dart' show inkFlows;
import 'tactile_physics.dart';

/// Makes a sheet, drawer or panel follow the finger one to one, give with rubber-band resistance when pulled past
/// fully open, narrow a little at speed, and, when let go, either spring open again or close, decided by where it is
/// and how fast it was thrown.
///
/// [controller] is the panel's openness: 0 closed, 1 open, past 1 while pulled or overshooting. Use an unbounded
/// controller (a route made by [showElasticSheet] passes its own). The wrapper moves [child] toward [closeDirection]
/// by its own size times (1 - openness), and paints [overflowColor] behind its closing edge so a pull or an overshoot
/// never shows a gap.
///
/// ```dart
/// ElasticSheetWrapper(
///   controller: panel, // AnimationController.unbounded(vsync: this, value: 1)
///   onDismiss: () => setState(() => open = false),
///   overflowColor: Colors.white,
///   child: const MyPanel(),
/// )
/// ```
class ElasticSheetWrapper extends StatefulWidget {
  const ElasticSheetWrapper({
    super.key,
    required this.controller,
    required this.onDismiss,
    required this.child,
    this.closeDirection = AxisDirection.down,
    this.overflowColor,
    this.enabled = true,
    this.onStretch,
  });

  final AnimationController controller;

  /// Called once a drag decides to close; the close spring has already started with the release speed.
  final VoidCallback onDismiss;
  final Widget child;

  /// The edge the panel leaves through: down for a bottom sheet, left or right for a side drawer.
  final AxisDirection closeDirection;

  final Color? overflowColor;
  final bool enabled;

  /// The current narrowing (0 at rest), for parts that want to echo it, such as a drag handle.
  final ValueChanged<double>? onStretch;

  @override
  State<ElasticSheetWrapper> createState() => _ElasticSheetWrapperState();
}

class _ElasticSheetWrapperState extends State<ElasticSheetWrapper> {
  late TactileMotionConfig _config;
  final _velocity = SmoothedVelocity();
  double _raw = 1;
  bool _dragging = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _config = TactileMotionConfig.of(context);
  }

  bool get _vertical => widget.closeDirection == AxisDirection.down || widget.closeDirection == AxisDirection.up;

  /// +1 when a positive finger delta (right or down) moves toward closing.
  double get _sign => widget.closeDirection == AxisDirection.down || widget.closeDirection == AxisDirection.right ? 1 : -1;

  // The panel's size along the drag, measured outside build (a box's size cannot be read while building).
  double _extent = 600;

  void _measure() {
    final box = context.findRenderObject();
    if (box is RenderBox && box.hasSize) _extent = math.max(_vertical ? box.size.height : box.size.width, 1);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _measure();
    });
  }

  double _along(Offset o) => (_vertical ? o.dy : o.dx) * _sign;

  void _start(DragStartDetails d) {
    _measure();
    widget.controller.stop();
    _raw = widget.controller.value;
    _dragging = true;
    _velocity.reset();
    _velocity.add(Offset.zero, d.sourceTimeStamp ?? Duration.zero);
  }

  void _update(DragUpdateDetails d) {
    if (!_dragging) return;
    final extent = _extent;
    _raw -= _along(d.delta) / extent;
    final over = (_raw - 1) * extent;
    if (d.sourceTimeStamp != null) _velocity.add(d.delta, d.sourceTimeStamp!);
    widget.controller.value = _raw > 1 ? 1 + _config.rubberBand(over, _config.sheetOverdrag) / extent : _raw;
  }

  void _end(DragEndDetails d) {
    if (!_dragging) return;
    _dragging = false;
    final extent = _extent;
    final speed = _along(d.velocity.pixelsPerSecond); // toward closing, px/s
    final value = widget.controller.value;
    final close = speed > _config.sheetFlingVelocity || (speed > -_config.sheetFlingVelocity && value < 1 - _config.sheetCloseFraction);
    if (close) {
      widget.controller.animateBackWith(
        SpringSimulation(_config.spring(stiffnessFactor: 1.1, minDampingRatio: 0.9), value, 0, -speed / extent),
      );
      widget.onDismiss();
    } else {
      widget.controller.animateWith(SpringSimulation(_config.spring(stiffnessFactor: 0.95), value, 1, -speed / extent));
      TactileHaptics.impact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final overflow = widget.overflowColor;
    final drag = widget.enabled
        ? GestureDetector(
            behavior: HitTestBehavior.translucent,
            onVerticalDragStart: _vertical ? _start : null,
            onVerticalDragUpdate: _vertical ? _update : null,
            onVerticalDragEnd: _vertical ? _end : null,
            onHorizontalDragStart: _vertical ? null : _start,
            onHorizontalDragUpdate: _vertical ? null : _update,
            onHorizontalDragEnd: _vertical ? null : _end,
            child: widget.child,
          )
        : widget.child;
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, child) {
        final open = widget.controller.value;
        final speedPx = _dragging ? _velocity.value.distance : (widget.controller.velocity * _extent).abs();
        final squash = (speedPx / _config.stretchVelocity * 0.9).clamp(0.0, 1.0) * _config.sheetSquash;
        widget.onStretch?.call(squash);
        final shift = (1 - open) * _sign;
        return FractionalTranslation(
          translation: _vertical ? Offset(0, shift) : Offset(shift, 0),
          child: Transform(
            alignment: switch (widget.closeDirection) {
              AxisDirection.down => Alignment.bottomCenter,
              AxisDirection.up => Alignment.topCenter,
              AxisDirection.left => Alignment.centerLeft,
              AxisDirection.right => Alignment.centerRight,
            },
            transform: _vertical ? Matrix4.diagonal3Values(1 - squash, 1, 1) : Matrix4.diagonal3Values(1, 1 - squash, 1),
            child: child,
          ),
        );
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (overflow != null)
            // Behind the closing edge: what shows when the panel is pulled or overshoots past open.
            switch (widget.closeDirection) {
              AxisDirection.down => Positioned(left: 0, right: 0, bottom: -240, height: 264, child: ColoredBox(color: overflow)),
              AxisDirection.up => Positioned(left: 0, right: 0, top: -240, height: 264, child: ColoredBox(color: overflow)),
              AxisDirection.left => Positioned(top: 0, bottom: 0, left: -240, width: 264, child: ColoredBox(color: overflow)),
              AxisDirection.right => Positioned(top: 0, bottom: 0, right: -240, width: 264, child: ColoredBox(color: overflow)),
            },
          drag,
        ],
      ),
    );
  }
}

/// The phone's bottom sheet: the app's sheet look (surface colour, rounded top, drag handle), opened and closed by
/// springs and dragged through [ElasticSheetWrapper]. Takes the same options as `showModalBottomSheet`.
Future<T?> showElasticSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool useRootNavigator = false,
  bool isScrollControlled = false,
  bool useSafeArea = false,
  BoxConstraints? constraints,
  Color? backgroundColor,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  return navigator.push(
    ElasticSheetRoute<T>(
      builder: builder,
      capturedThemes: InheritedTheme.capture(from: context, to: navigator.context),
      isScrollControlled: isScrollControlled,
      useSafeArea: useSafeArea,
      constraints: constraints,
      backgroundColor: backgroundColor,
      barrierLabel: MaterialLocalizations.of(context).scrimLabel,
    ),
  );
}

/// A popup route whose openness runs on springs: it opens with a small overshoot, and a drag that closes it hands its
/// release speed to the closing spring.
class ElasticSheetRoute<T> extends PopupRoute<T> {
  ElasticSheetRoute({
    required this.builder,
    required this.capturedThemes,
    this.isScrollControlled = false,
    this.useSafeArea = false,
    this.constraints,
    this.backgroundColor,
    this.barrierLabel,
    super.settings,
  });

  final WidgetBuilder builder;
  final CapturedThemes capturedThemes;
  final bool isScrollControlled;
  final bool useSafeArea;
  final BoxConstraints? constraints;
  final Color? backgroundColor;

  @override
  final String? barrierLabel;

  // The scrim is drawn by the page, from the clamped openness; the route's own barrier only catches taps.
  @override
  Color? get barrierColor => const Color(0x00000000);

  @override
  bool get barrierDismissible => true;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 400);

  /// The route's openness, which the sheet's drag writes and springs.
  AnimationController get openness => controller!;

  @override
  AnimationController createAnimationController() {
    final context = navigator!.context;
    final config = TactileMotionConfig.of(context);
    // Where the ink moves the sheet takes a moment longer, so the ink that brings it can be seen.
    final ink = inkFlows(context) ? DisplayScope.of(context).components : InkLook.regular;
    return _SpringRouteController(
      vsync: navigator!,
      open: switch (ink) {
        InkLook.lively => config.spring(stiffnessFactor: 0.6),
        InkLook.gentle => config.spring(stiffnessFactor: 0.78),
        _ => config.spring(stiffnessFactor: 0.95),
      },
      close: config.spring(stiffnessFactor: 1.1, minDampingRatio: 0.9),
    );
  }

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
    final sheet = _ElasticSheetFrame<T>(route: this);
    final content = DisplayFeatureSubScreen(
      child: Builder(
        builder: (context) => useSafeArea
            ? SafeArea(bottom: false, child: sheet)
            : MediaQuery.removePadding(context: context, removeTop: true, child: sheet),
      ),
    );
    return capturedThemes.wrap(content);
  }
}

/// Runs a route's opening and closing as springs that keep the current speed, so a drag's release carries through.
class _SpringRouteController extends AnimationController {
  _SpringRouteController({required super.vsync, required this.open, required this.close})
    : super.unbounded(duration: const Duration(milliseconds: 400), reverseDuration: const Duration(milliseconds: 300));

  final SpringDescription open;
  final SpringDescription close;

  static const _tolerance = Tolerance(distance: 0.001, velocity: 0.01);

  @override
  TickerFuture forward({double? from}) {
    if (from != null) value = from;
    return animateWith(SpringSimulation(open, value, 1, velocity, tolerance: _tolerance));
  }

  @override
  TickerFuture reverse({double? from}) {
    if (from != null) value = from;
    return animateBackWith(SpringSimulation(close, value, 0, velocity, tolerance: _tolerance));
  }
}

class _ElasticSheetFrame<T> extends StatefulWidget {
  const _ElasticSheetFrame({super.key, required this.route});

  final ElasticSheetRoute<T> route;

  @override
  State<_ElasticSheetFrame<T>> createState() => _ElasticSheetFrameState<T>();
}

class _ElasticSheetFrameState<T> extends State<_ElasticSheetFrame<T>> {
  final _handleStretch = ValueNotifier<double>(0);

  @override
  void dispose() {
    _handleStretch.dispose();
    super.dispose();
  }

  void _dismiss() {
    if (widget.route.isCurrent) Navigator.of(context).pop();
  }

  Widget _surface({required bool flows, required Color color, required ShapeBorder shape, required Widget child}) => flows
      ? InkSheetSurface(controller: widget.route.openness, color: color, radius: Radii.xl, child: child)
      : Material(color: color, surfaceTintColor: Colors.transparent, shape: shape, clipBehavior: Clip.antiAlias, child: child);

  @override
  Widget build(BuildContext context) {
    final route = widget.route;
    final controller = route.openness;
    final theme = Theme.of(context);
    final sheetTheme = theme.bottomSheetTheme;
    final color = route.backgroundColor ?? sheetTheme.modalBackgroundColor ?? sheetTheme.backgroundColor ?? theme.colorScheme.surface;
    final scrim = sheetTheme.modalBarrierColor ?? const Color(0x66000000);
    final shape = sheetTheme.shape ?? const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28)));
    final localizations = MaterialLocalizations.of(context);
    final flows = inkFlows(context);
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: controller,
              builder: (_, _) => ColoredBox(color: scrim.withValues(alpha: scrim.a * controller.value.clamp(0.0, 1.0))),
            ),
          ),
        ),
        LayoutBuilder(
          builder: (context, box) {
            final maxHeight = route.isScrollControlled ? box.maxHeight : box.maxHeight * 9 / 16;
            var limits = (route.constraints ?? sheetTheme.constraints ?? const BoxConstraints(maxWidth: 640))
                .enforce(BoxConstraints(maxWidth: box.maxWidth, maxHeight: maxHeight));
            // The keyboard takes the lower half of the screen, so a sheet being typed in may use the rest up to the top.
            if (route.isScrollControlled && route.isCurrent && MediaQuery.viewInsetsOf(context).bottom > 0) {
              limits = limits.copyWith(maxHeight: math.max(limits.maxHeight, box.maxHeight - Space.sm));
            }
            return Align(
              alignment: Alignment.bottomCenter,
              child: ConstrainedBox(
                constraints: limits.copyWith(minWidth: limits.maxWidth),
                child: Semantics(
                  scopesRoute: true,
                  namesRoute: true,
                  label: localizations.bottomSheetLabel,
                  explicitChildNodes: true,
                  child: ElasticSheetWrapper(
                    controller: controller,
                    onDismiss: _dismiss,
                    // The ink's surface goes on below the sheet by itself.
                    overflowColor: flows ? null : color,
                    onStretch: (v) => _handleStretch.value = v,
                    child: _surface(
                      flows: flows,
                      color: color,
                      shape: shape,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _DragHandle(
                            color: sheetTheme.dragHandleColor ?? theme.colorScheme.onSurfaceVariant,
                            size: sheetTheme.dragHandleSize ?? const Size(32, 4),
                            stretch: _handleStretch,
                            onDismiss: _dismiss,
                            label: localizations.modalBarrierDismissLabel,
                          ),
                          Flexible(child: route.builder(context)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// The handle at the top of the sheet; it widens a little as the sheet narrows at speed.
class _DragHandle extends StatelessWidget {
  const _DragHandle({required this.color, required this.size, required this.stretch, required this.onDismiss, required this.label});

  final Color color;
  final Size size;
  final ValueNotifier<double> stretch;
  final VoidCallback onDismiss;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    button: true,
    onTap: onDismiss,
    container: true,
    child: SizedBox(
      height: kMinInteractiveDimension,
      child: Center(
        child: ValueListenableBuilder<double>(
          valueListenable: stretch,
          builder: (_, s, child) => Transform(
            alignment: Alignment.center,
            transform: Matrix4.diagonal3Values(1 + s * 14, 1, 1),
            child: child,
          ),
          child: Container(
            width: size.width,
            height: size.height,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(size.height / 2)),
          ),
        ),
      ),
    ),
  );
}

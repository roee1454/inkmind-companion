import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import 'ink_live.dart';
import 'ink_soft.dart';

/// Brings the parts of a page in one after the other on a computer, from the navigation's side and from the top, when
/// another [page] is chosen there. The parts say so themselves ([ArrivingPart]). In the gentle look they only rise a
/// little; in the looks that hold still, and with less motion, the page is simply there.
class PageArrival extends StatefulWidget {
  const PageArrival({super.key, required this.page, required this.child});

  /// Which page is chosen.
  final Object page;
  final Widget child;

  static PageArrivalState? maybeOf(BuildContext context) => context.getInheritedWidgetOfExactType<_ArrivalScope>()?.state;

  @override
  State<PageArrival> createState() => PageArrivalState();
}

class PageArrivalState extends State<PageArrival> with SingleTickerProviderStateMixin {
  late final _clock = InkClock(this, _step);
  double _time = _over;
  bool _lively = false;

  /// Counts the arrivals, so a part knows that it has to look where it stands again.
  int _run = 0;

  /// Seconds one part takes, and how much later the last part starts than the first.
  static const _each = 0.36;
  static const _spread = 0.42;
  static const _over = _each + _spread;

  /// Lets the page that is there now arrive, [after] some seconds.
  void start({double after = 0}) {
    if (!inkFlows(context)) return;
    _lively = DisplayScope.of(context).components == InkLook.lively;
    _time = -after;
    setState(() => _run++);
    _clock.wake();
  }

  bool _step(double dt) {
    _time += dt;
    return _time < _over;
  }

  /// How far a part has arrived, 0 to 1. [order] is 0 for the first and 1 for the last.
  double _partAt(double order) => inkSmooth(inkSegment(_time - order * (_lively ? _spread : _spread / 2), 0, _each));

  @override
  void didUpdateWidget(PageArrival old) {
    super.didUpdateWidget(old);
    if (old.page != widget.page) start();
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _ArrivalScope(state: this, run: _run, child: widget.child);
}

class _ArrivalScope extends InheritedWidget {
  const _ArrivalScope({required this.state, required this.run, required super.child});

  final PageArrivalState state;
  final int run;

  @override
  bool updateShouldNotify(_ArrivalScope old) => old.state != state || old.run != run;
}

/// A part of a page that arrives by itself: a pane, a card, a heading. A part inside another one comes with it. Outside
/// a [PageArrival] (on a phone) it is only its [child].
class ArrivingPart extends StatefulWidget {
  const ArrivingPart({super.key, required this.child});

  final Widget child;

  @override
  State<ArrivingPart> createState() => _ArrivingPartState();
}

class _ArrivingPartState extends State<ArrivingPart> {
  int _run = -1;
  double _order = 0;

  /// The nearer to the navigation and to the top, the sooner. Null while it has no place yet.
  double? _orderIn(PageArrivalState arrival) {
    if (_run == arrival._run) return _order;
    final page = arrival.context.findRenderObject(), box = context.findRenderObject();
    if (page is! RenderBox || box is! RenderBox || !box.attached || !box.hasSize || !page.hasSize || arrival._time <= 0) return null;
    final at = box.localToGlobal(Offset.zero, ancestor: page) & box.size;
    final aside = Directionality.of(context) == TextDirection.rtl ? page.size.width - at.right : at.left;
    _run = arrival._run;
    return _order = inkSegment(aside * 0.35 + at.top * 0.65, page.size.width * 0.08, page.size.width * 0.3 + page.size.height * 0.5);
  }

  @override
  Widget build(BuildContext context) {
    final arrival = context.dependOnInheritedWidgetOfExactType<_ArrivalScope>()?.state;
    if (arrival == null || context.getInheritedWidgetOfExactType<_InPart>() != null) return widget.child;
    final side = Directionality.of(context) == TextDirection.rtl ? 1.0 : -1.0;
    return AnimatedBuilder(
      animation: arrival._clock,
      builder: (context, child) {
        var part = 1.0;
        if (arrival._time < PageArrivalState._over) {
          final order = _orderIn(arrival);
          part = order == null ? 0 : arrival._partAt(order);
        }
        return Opacity(
          opacity: part,
          alwaysIncludeSemantics: true,
          child: Transform.translate(
            offset: arrival._lively ? Offset(26 * side * (1 - part), 0) : Offset(0, 8 * (1 - part)),
            child: child,
          ),
        );
      },
      child: _InPart(child: widget.child),
    );
  }
}

class _InPart extends InheritedWidget {
  const _InPart({required super.child});

  @override
  bool updateShouldNotify(_InPart old) => false;
}

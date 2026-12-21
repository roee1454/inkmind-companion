import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import 'ink_squiggle.dart';
import 'tactile_physics.dart';

/// Pull to refresh, in the app's ink: pulling down at the top of a list writes the squiggle by the distance pulled, half
/// a pull half a line. Past the line's end (the threshold, with a light tick) letting go starts [onRefresh], and the
/// squiggle runs by itself until it finishes, then fades. Pulling back before the end cancels.
///
/// Works with both kinds of scrolling: one that stops at the edge (Android, the web) and one that bounces (iPhone). The
/// child must be able to scroll even when short ([AlwaysScrollableScrollPhysics]), as with [RefreshIndicator].
class AppRefresh extends StatefulWidget {
  const AppRefresh({super.key, required this.onRefresh, required this.child});

  final Future<void> Function() onRefresh;
  final Widget child;

  /// The pull, in logical pixels, that writes the whole line and arms the refresh.
  static const threshold = 88.0;

  @override
  State<AppRefresh> createState() => AppRefreshState();
}

enum _Mode { idle, pulling, refreshing, finishing }

class AppRefreshState extends State<AppRefresh> with SingleTickerProviderStateMixin {
  _Mode _mode = _Mode.idle;
  double _pull = 0;
  bool _armed = false;

  /// Fades the indicator out when a refresh ends or a pull is let go short.
  late final AnimationController _fade = AnimationController(vsync: this, duration: const Duration(milliseconds: 200), value: 1);

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  /// Runs [AppRefresh.onRefresh] with the indicator showing, as if pulled (tests, a refresh button).
  Future<void> show() => _start();

  bool _atTop(ScrollMetrics m) => m.pixels <= m.minScrollExtent + 0.5;

  void _setPull(double v) {
    final pull = math.max(0.0, v);
    final armed = pull >= AppRefresh.threshold;
    if (armed && !_armed) TactileHaptics.selection();
    setState(() {
      _pull = pull;
      _armed = armed;
    });
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    if (_mode == _Mode.refreshing || _mode == _Mode.finishing) return false;
    switch (n) {
      case ScrollStartNotification(dragDetails: _?) when _atTop(n.metrics) || n.metrics.pixels < n.metrics.minScrollExtent:
        _fade.value = 1;
        setState(() {
          _mode = _Mode.pulling;
          _pull = 0;
          _armed = false;
        });
      case ScrollUpdateNotification() when _mode == _Mode.pulling:
        if (n.dragDetails == null) {
          // The finger is off (a bouncing list springs back): that is the release.
          _release();
        } else if (n.metrics.pixels < n.metrics.minScrollExtent) {
          // A bouncing list: the overscroll is how far past the top it is.
          _setPull(n.metrics.minScrollExtent - n.metrics.pixels);
        } else if (_pull > 0 && n.scrollDelta != null && n.scrollDelta! > 0) {
          // A clamping list pulled back up: the list moves only once the pull is used up.
          _setPull(_pull - n.scrollDelta!);
        } else if (!_atTop(n.metrics)) {
          _cancel();
        }
      case OverscrollNotification() when _mode == _Mode.pulling && n.overscroll < 0 && n.dragDetails != null:
        _setPull(_pull - n.overscroll);
      case ScrollEndNotification() when _mode == _Mode.pulling:
        _release();
      default:
        break;
    }
    return false;
  }

  void _release() {
    if (_armed) {
      unawaited(_start());
    } else {
      _cancel();
    }
  }

  void _cancel() {
    if (_mode == _Mode.idle) return;
    if (_pull <= 0) {
      setState(() => _mode = _Mode.idle);
      return;
    }
    setState(() => _mode = _Mode.finishing);
    _fade.reverse(from: 1).whenComplete(() {
      if (mounted && _mode == _Mode.finishing) setState(() => _mode = _Mode.idle);
    });
  }

  Future<void> _start() async {
    if (_mode == _Mode.refreshing) return;
    _fade.value = 1;
    setState(() {
      _mode = _Mode.refreshing;
      _pull = AppRefresh.threshold;
      _armed = true;
    });
    try {
      await widget.onRefresh();
    } finally {
      if (mounted) {
        setState(() => _mode = _Mode.finishing);
        await _fade.reverse(from: 1);
        if (mounted) {
          setState(() {
            _mode = _Mode.idle;
            _pull = 0;
            _armed = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final showing = _mode != _Mode.idle && _pull > 0;
    final fraction = (_pull / AppRefresh.threshold).clamp(0.0, 1.0);
    // The indicator comes down with the pull, a little slower than the finger, and stops at its resting place.
    final top = Space.sm + 40 * Curves.easeOut.transform(fraction);
    return NotificationListener<OverscrollIndicatorNotification>(
      onNotification: (n) {
        // No stretch or glow while the pull draws the line.
        if (n.depth == 0 && _mode != _Mode.idle && n.leading) n.disallowIndicator();
        return false;
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: Stack(
          children: [
            widget.child,
            if (showing)
              Positioned(
                top: top,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Center(
                    child: FadeTransition(
                      opacity: _fade,
                      child: Opacity(
                        opacity: _mode == _Mode.refreshing ? 1 : math.min(1, fraction * 3),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm),
                          decoration: BoxDecoration(
                            color: c.bgSurface,
                            borderRadius: Radii.circular(Radii.full),
                            boxShadow: [
                              BoxShadow(color: const Color(0xFF0A1F4D).withValues(alpha: 0.12), blurRadius: 12, offset: const Offset(0, 2)),
                            ],
                          ),
                          child: Semantics(
                            label: _mode == _Mode.refreshing ? 'מרענן' : null,
                            child: InkSquiggle(
                              width: 36,
                              strokeWidth: 2.4,
                              drawn: _mode == _Mode.refreshing ? null : fraction,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

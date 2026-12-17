import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';

/// Cards side by side that snap one at a time, with the next card peeking at the edge. The carousel is as tall as the
/// card in front and eases between heights while it moves, so a short card leaves no gap above what follows.
///
/// [index] and [onChanged] keep it in step with the tabs: a swipe reports the new card, and a tab moves the carousel.
class CostsCarousel extends StatefulWidget {
  const CostsCarousel({super.key, required this.children, required this.index, required this.onChanged});

  final List<Widget> children;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  State<CostsCarousel> createState() => _CostsCarouselState();
}

class _CostsCarouselState extends State<CostsCarousel> {
  PageController? _controller;
  double? _fraction;
  late List<double> _heights = List.filled(widget.children.length, 0);
  double _page = 0;

  /// The space between two cards, and the inset of the first one from the screen's edge (which keeps the system's back
  /// swipe free on iPhone).
  static const _gap = Space.md;
  static const _peek = 28.0;

  @override
  void didUpdateWidget(CostsCarousel old) {
    super.didUpdateWidget(old);
    if (widget.children.length != _heights.length) _heights = List.filled(widget.children.length, 0);
    final c = _controller;
    if (c != null && c.hasClients && widget.index != (c.page ?? c.initialPage).round()) {
      c.animateToPage(widget.index, duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  PageController _controllerFor(double width) {
    final fraction = (width - _peek) / width;
    if (_controller == null || _fraction != fraction) {
      _controller?.dispose();
      _fraction = fraction;
      _page = widget.index.toDouble();
      _controller = PageController(viewportFraction: fraction, initialPage: widget.index)
        ..addListener(() {
          final p = _controller!.page;
          if (p != null && p != _page) setState(() => _page = p);
        });
    }
    return _controller!;
  }

  void _measured(int i, double h) {
    if (_heights[i] == h) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _heights[i] = h);
    });
  }

  double get _height {
    final lo = _page.floor().clamp(0, _heights.length - 1);
    final hi = _page.ceil().clamp(0, _heights.length - 1);
    final t = _page - _page.floor();
    final h = _heights[lo] + (_heights[hi] - _heights[lo]) * t;
    return h > 0 ? h : 320;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final controller = _controllerFor(box.maxWidth);
        return SizedBox(
          height: _height,
          child: PageView.builder(
            controller: controller,
            padEnds: false,
            itemCount: widget.children.length,
            onPageChanged: widget.onChanged,
            itemBuilder: (context, i) => Padding(
              // The first and last cards keep the screen inset at their outer edge; the last one rests at the end edge.
              padding: EdgeInsetsDirectional.only(
                start: i == 0 ? Space.lg : _gap / 2,
                end: i == widget.children.length - 1 ? Space.lg : _gap / 2,
              ),
              child: OverflowBox(
                alignment: Alignment.topCenter,
                minHeight: 0,
                maxHeight: double.infinity,
                child: _Measure(onSize: (h) => _measured(i, h), child: widget.children[i]),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Reports its child's height after each layout.
class _Measure extends SingleChildRenderObjectWidget {
  const _Measure({required this.onSize, required super.child});

  final ValueChanged<double> onSize;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderMeasure(onSize);

  @override
  void updateRenderObject(BuildContext context, _RenderMeasure renderObject) => renderObject.onSize = onSize;
}

class _RenderMeasure extends RenderProxyBox {
  _RenderMeasure(this.onSize);

  ValueChanged<double> onSize;

  @override
  void performLayout() {
    super.performLayout();
    onSize(size.height);
  }
}

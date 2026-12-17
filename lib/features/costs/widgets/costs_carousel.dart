import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';

/// Cards side by side that snap one at a time, with the next card peeking at the edge. Every card is as tall as the
/// tallest one, so the row reads as one set and nothing below it moves while swiping.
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

  /// The space between two cards, and the inset of the first and last ones from the screen's edge (which keeps the
  /// system's back swipe free on iPhone).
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
      _controller = PageController(viewportFraction: fraction, initialPage: widget.index);
    }
    return _controller!;
  }

  void _measured(int i, double h) {
    if (_heights[i] == h) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _heights[i] = h);
    });
  }

  EdgeInsetsDirectional _padding(int i) => EdgeInsetsDirectional.only(
    start: i == 0 ? Space.lg : _gap / 2,
    end: i == widget.children.length - 1 ? Space.lg : _gap / 2,
  );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final controller = _controllerFor(box.maxWidth);
        final pageWidth = box.maxWidth - _peek;
        final tallest = _heights.fold<double>(0, math.max);
        final height = tallest > 0 ? tallest : 320.0;
        return Stack(
          children: [
            // Every card laid out once at its own width, never shown: the pages a swipe has not built yet still count
            // toward the tallest.
            Offstage(
              child: Column(
                children: [
                  for (var i = 0; i < widget.children.length; i++)
                    SizedBox(
                      width: pageWidth - _padding(i).horizontal,
                      child: _Measure(onSize: (h) => _measured(i, h), child: widget.children[i]),
                    ),
                ],
              ),
            ),
            SizedBox(
              height: height,
              child: PageView.builder(
                controller: controller,
                padEnds: false,
                itemCount: widget.children.length,
                onPageChanged: widget.onChanged,
                itemBuilder: (context, i) => Padding(
                  padding: _padding(i),
                  child: OverflowBox(
                    alignment: Alignment.topCenter,
                    minHeight: height,
                    maxHeight: double.infinity,
                    child: widget.children[i],
                  ),
                ),
              ),
            ),
          ],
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

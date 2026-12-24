import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_button.dart' show AppIconButton;
import 'app_desk.dart';
import 'app_icons.dart';
import 'motion/ink_island.dart' show InkBlotPainter;
import 'pressable.dart';

/// Which page numbers a pager shows, from 0. All of them while they fit in [max] places; past that the first, the last and
/// the ones around [page], with a null where numbers were left out. [max] is 5 or 7.
List<int?> pagerSlots({required int page, required int pages, int max = 7}) {
  assert(max >= 5 && max.isOdd);
  if (pages <= max) return [for (var i = 0; i < pages; i++) i];
  final edge = max - 2;
  if (page < edge - 1) return [for (var i = 0; i < edge; i++) i, null, pages - 1];
  if (page > pages - edge) return [0, null, for (var i = pages - edge; i < pages; i++) i];
  final half = (max - 4) ~/ 2;
  return [0, null, for (var i = page - half; i <= page + half; i++) i, null, pages - 1];
}

/// The pages of a list on a computer: back, the page numbers and forward, in one row under the list. The page that is open
/// stands on ink (or on a filled circle in the look without ink).
///
/// It fits itself to its width: seven numbers across a page, five in a pane beside an open item, and in a very narrow
/// place only "עמוד 2 מתוך 9" between the arrows. On a card it is the card's foot, under a hairline.
class AppPager extends StatelessWidget {
  const AppPager({super.key, required this.page, required this.pages, required this.onPage, this.more = false});

  /// The open page, from 0.
  final int page;

  /// How many pages are known.
  final int pages;
  final ValueChanged<int> onPage;

  /// The list goes on past what is loaded: three dots follow the last number.
  final bool more;

  static const double height = 56;
  static const double _slot = 36;
  static const double _between = 2;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final known = more ? 'עמוד ${page + 1}' : 'עמוד ${page + 1} מתוך $pages';
    return Semantics(
      container: true,
      label: known,
      child: Container(
        height: height,
        decoration: context.onCard ? BoxDecoration(border: Border(top: BorderSide(color: c.borderHair))) : null,
        child: LayoutBuilder(
          builder: (context, box) {
            // Two arrows, the numbers and the dots of a list that goes on.
            final places = ((box.maxWidth - 2 * Space.md - 2 * Sizes.controlSm) / (_slot + _between)).floor() - 1;
            final max = places >= 7 ? 7 : (places >= 5 ? 5 : 0);
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: _between,
              children: [
                AppIconButton(icon: AppIcons.back, onPressed: page > 0 ? () => onPage(page - 1) : null, semanticLabel: 'העמוד הקודם'),
                if (max == 0)
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Space.sm),
                      child: ExcludeSemantics(
                        child: Text(known, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelMedium.copyWith(color: c.textSecondary)),
                      ),
                    ),
                  )
                else ...[
                  for (final slot in pagerSlots(page: page, pages: pages, max: max))
                    slot == null ? const _Gap() : _Number(slot, current: slot == page, onTap: () => onPage(slot)),
                  if (more) const _Gap(),
                ],
                AppIconButton(icon: AppIcons.forward, onPressed: page < pages - 1 ? () => onPage(page + 1) : null, semanticLabel: 'העמוד הבא'),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// One page number of an [AppPager].
class _Number extends StatelessWidget {
  const _Number(this.index, {required this.current, required this.onTap});
  final int index;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final ink = DisplayScope.of(context).components.hasInk;
    final label = Container(
      constraints: const BoxConstraints(minWidth: AppPager._slot),
      height: AppPager._slot,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: Space.xs),
      decoration: current && !ink ? BoxDecoration(color: c.actionPrimary, borderRadius: Radii.circular(Radii.full)) : null,
      child: Text('${index + 1}', style: AppText.numberSmall.copyWith(color: current ? c.textOnPrimary : c.textSecondary)),
    );
    return Semantics(
      selected: current,
      child: Pressable(
        // The open page is not a button: there is nowhere to go.
        onTap: current ? null : onTap,
        borderRadius: Radii.full,
        motion: PressMotion.none,
        semanticLabel: 'עמוד ${index + 1}',
        builder: (_, pressed) => current && ink
            ? CustomPaint(
                painter: InkBlotPainter(color: c.textBrand, radius: AppPager._slot / 2 - 1, rough: 0.8, fleck: false),
                child: label,
              )
            : pressed
            ? DecoratedBox(
                decoration: BoxDecoration(color: c.actionTertiaryPressed, borderRadius: Radii.circular(Radii.full)),
                child: label,
              )
            : label,
      ),
    );
  }
}

/// Where an [AppPager] left numbers out.
class _Gap extends StatelessWidget {
  const _Gap();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: AppPager._slot,
    height: AppPager._slot,
    child: Center(
      child: ExcludeSemantics(child: Text('…', style: AppText.numberSmall.copyWith(color: context.colors.textTertiary))),
    ),
  );
}

/// The open page of a [PagedList], kept outside it: the row the page starts with, and the [PagedList.resetKey] it was
/// opened under (a page of one search means nothing in another).
///
/// Every copy of a list that shares it shows the same page. On a computer opening a record moves to another copy of its
/// list page, and without this the list would jump to its first page under the click.
class PagedListPosition extends ValueNotifier<(Object?, int)> {
  PagedListPosition() : super((null, 0));
}

/// A list on a computer, cut into pages instead of scrolling: each page holds as many rows as the height has room for, and
/// the [AppPager] stands under them. Nothing is cut off: the rows are measured as they are laid out, so a page ends at
/// the last row that fits whole, whatever each row's height. A list that fits in one page has no pager and looks like any
/// list. A phone keeps its scrolling list; use this only from [Breakpoints.desktop] wide.
///
/// * [header] stays above the rows on every page (a filter). [more] stands after the last loaded row while the server
///   has more of them, and is built as soon as a page reaches that row (so a footer that asks for the next rows when it is
///   built has them ready before "next" is pressed).
/// * When the window changes size, the first row on screen stays first and the pages are cut again around it.
/// * A new [resetKey] (another search, filter or sort) goes back to the first page.
///
/// [PagedList.table] is for rows that live inside one widget per page (the rows of an [AppTable], grouped under
/// headings): the page is built from a range of rows, and their heights are given instead of measured.
class PagedList extends StatefulWidget {
  const PagedList({
    super.key,
    required this.count,
    required Widget Function(BuildContext context, int index) this.itemBuilder,
    required this.extent,
    this.keyOf,
    this.header,
    this.more,
    this.moreExtent = 64,
    this.padding = EdgeInsets.zero,
    this.gap = 0,
    this.resetKey,
    this.position,
    this.reveal,
  }) : pageBuilder = null,
       extentOf = null;

  const PagedList.table({
    super.key,
    required this.count,
    required Widget Function(BuildContext context, int start, int end) this.pageBuilder,
    required double Function(int index, bool first) this.extentOf,
    this.header,
    this.more,
    this.moreExtent = 64,
    this.padding = EdgeInsets.zero,
    this.resetKey,
    this.position,
  }) : itemBuilder = null,
       extent = 0,
       keyOf = null,
       reveal = null,
       gap = 0;

  /// How many rows are loaded.
  final int count;
  final Widget Function(BuildContext context, int index)? itemBuilder;

  /// A row's usual height: the guess for rows that were not on screen yet. It only sets how the pages that were not
  /// opened are counted; the open page is always measured.
  final double extent;

  /// What a row is (an id), so its measured height and its state stay with it when the list changes. The index when null.
  final Object Function(int index)? keyOf;

  /// The rows from [start] up to [end] as one widget.
  final Widget Function(BuildContext context, int start, int end)? pageBuilder;

  /// The height a row takes in a page built by [pageBuilder]; [first] when it is the page's first row (a row that
  /// opens the page carries its group's heading, whatever came before it).
  final double Function(int index, bool first)? extentOf;

  final Widget? header;
  final Widget? more;

  /// The height of [more].
  final double moreExtent;

  /// Around the rows; the pager and the header run edge to edge.
  final EdgeInsets padding;

  /// Between two rows.
  final double gap;
  final Object? resetKey;

  /// Keeps the open page outside the list, for a list that is on screen in more than one copy.
  final PagedListPosition? position;

  /// The [keyOf] of a row somebody came for by its address: when it is not on the open page, the list turns to it. Once for
  /// each value, so paging away from it stays possible.
  final Object? reveal;

  @override
  State<PagedList> createState() => _PagedListState();
}

class _PagedListState extends State<PagedList> {
  /// The first row of the open page.
  int _anchor = 0;

  /// Counts every change of what the page is cut from, so a layout's answer is only used for the page it measured.
  int _generation = 0;
  _Fit? _fit;
  double _headerHeight = 0;
  double? _width;

  /// Rows that were laid out, by [PagedList.keyOf].
  final _heights = <Object, double>{};

  /// The last [PagedList.reveal] that was looked for.
  Object? _revealed;

  /// Where the pages start, as the last build counted them.
  List<int> _starts = const [];

  /// What the given heights of the open page add up to, for the check in [_onFit].
  double? _declared;

  static const _moreKey = #more;

  /// The row [PagedList.position] keeps for this list, when it was kept for the same search and filter.
  int get _kept => switch (widget.position?.value) {
    (final key, final row) when key == widget.resetKey => row,
    _ => 0,
  };

  @override
  void initState() {
    super.initState();
    _anchor = _kept;
    widget.position?.addListener(_follow);
  }

  @override
  void dispose() {
    widget.position?.removeListener(_follow);
    super.dispose();
  }

  /// Another copy of the list turned its page.
  void _follow() {
    if (widget.position!.value.$1 != widget.resetKey || _kept == _anchor) return;
    setState(() {
      _anchor = _kept;
      _generation++;
    });
  }

  @override
  void didUpdateWidget(PagedList old) {
    super.didUpdateWidget(old);
    if (old.position != widget.position) {
      old.position?.removeListener(_follow);
      widget.position?.addListener(_follow);
    }
    if (old.reveal != widget.reveal) {
      // The page is only measured again when it changes, which may be the reader turning it: a row that was opened from the
      // page itself is ticked off now, or the next page would jump back to it.
      SchedulerBinding.instance.addPostFrameCallback((_) {
        final fit = _fit;
        if (mounted && fit != null && fit.token == _generation) _turnToRevealed(fit);
      });
    }
    if (old.resetKey != widget.resetKey) {
      _anchor = _kept;
      _generation++;
      // Not during a build: the other copies listen.
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.position?.value = (widget.resetKey, _anchor);
      });
      // Without ids a height was kept by place in the list, and the places now hold other rows.
      if (widget.keyOf == null) _heights.clear();
    }
  }

  Object _key(int i) => i >= widget.count ? _moreKey : (widget.keyOf?.call(i) ?? i);

  void _go(int anchor) {
    setState(() {
      _anchor = anchor;
      _generation++;
    });
    widget.position?.value = (widget.resetKey, anchor);
  }

  void _onFit(_Fit fit) {
    if (!mounted) return;
    // A page of given heights is cut on trust. Heights that are off leave room empty or make the page scroll, so a
    // debug build says so as soon as a page is laid out. (Text enlarged by the device is the one honest reason for a
    // taller row; the page then scrolls the little it is over.)
    assert(() {
      final given = _declared;
      if (widget.pageBuilder == null || given == null || fit.token != _generation || fit.heights.length != 1) return true;
      if (MediaQuery.textScalerOf(context) != TextScaler.noScaling) return true;
      final real = fit.heights.single;
      if ((real - given).abs() <= 0.5) return true;
      throw FlutterError(
        'PagedList.table: the page that starts at row ${fit.first} is $real high, and extentOf (with moreExtent) adds up to $given.\n'
        'The heights given for the rows must be the heights they are built with.',
      );
    }());
    var changed = fit.header != _headerHeight;
    _headerHeight = fit.header;
    if (widget.itemBuilder != null) {
      for (var j = 0; j < fit.heights.length; j++) {
        final key = _key(fit.first + j);
        if (_heights[key] != fit.heights[j]) {
          _heights[key] = fit.heights[j];
          changed = true;
        }
      }
    }
    if (fit.token == _generation && fit != _fit) {
      _fit = fit;
      changed = true;
    }
    if (fit.token == _generation && _turnToRevealed(fit)) return;
    if (changed) setState(() {});
  }

  /// Turns to the page of [PagedList.reveal] when [fit] does not show it.
  bool _turnToRevealed(_Fit fit) {
    final wanted = widget.reveal;
    if (wanted == null || wanted == _revealed) return false;
    final row = [for (var i = 0; i < widget.count; i++) _key(i)].indexOf(wanted);
    if (row < 0) return false;
    if (row >= fit.first && row < fit.first + fit.fitted) {
      _revealed = wanted;
      return false;
    }
    // Its page as far as the pages are known, so the last rows do not open alone on a page of their own. When the heights
    // turn out otherwise and it is still not there, the page starts with the row itself.
    final start = _starts.lastWhere((s) => s <= row, orElse: () => row);
    if (start == fit.first || start == row) _revealed = wanted;
    _go(start == fit.first ? row : start);
    return true;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      // A row's height hangs on its width (a line that wraps): what was measured at another width is forgotten.
      if (_width != box.maxWidth) {
        _width = box.maxWidth;
        _heights.clear();
      }
      final height = box.maxHeight.isFinite ? box.maxHeight : MediaQuery.sizeOf(context).height;
      final header = widget.header;
      final full = math.max(0.0, height - (header == null ? 0 : _headerHeight) - widget.padding.vertical);
      final room = math.max(0.0, full - AppPager.height);
      final page = widget.itemBuilder != null ? _measured(context, full, room) : _given(context, full, room);
      _starts = page.starts;
      return SingleChildScrollView(
        // Only a single row taller than the window scrolls: every other page fits.
        primary: false,
        child: _FitRows(
          height: height,
          padding: widget.padding,
          gap: widget.gap,
          hasHeader: header != null,
          canBeSingle: page.canBeSingle,
          token: _generation,
          first: page.first,
          onFit: _onFit,
          children: [
            ?header,
            ...page.rows,
            AppPager(page: page.page, pages: page.starts.length, more: widget.more != null, onPage: (i) => _go(page.starts[i])),
          ],
        ),
      );
    },
  );

  /// The open page of measured rows, and where the other pages start as far as is known.
  _Page _measured(BuildContext context, double full, double room) {
    final count = widget.count;
    final more = widget.more;
    // The footer of a list that goes on is one more row, after the last.
    final rows = count + (more == null ? 0 : 1);
    final usual = _heights.isEmpty ? widget.extent : _heights.values.reduce((a, b) => a + b) / _heights.length;
    double of(int i) => _heights[_key(i)] ?? (i >= count ? widget.moreExtent : usual);

    /// Where the pages that end before [end] start, cut backwards from it.
    List<int> before(int end) {
      final starts = <int>[];
      while (end > 0) {
        var i = end - 1;
        var used = of(i);
        while (i > 0 && used + widget.gap + of(i - 1) <= room + 0.5) {
          i--;
          used += widget.gap + of(i);
        }
        end = i;
        starts.add(end);
      }
      return starts.reversed.toList();
    }

    /// How many rows from [start] fit in [space].
    int fits(int start, double space) {
      var i = start;
      var used = 0.0;
      while (i < rows) {
        final next = used + (i == start ? 0 : widget.gap) + of(i);
        if (i > start && next > space + 0.5) break;
        used = next;
        i++;
      }
      return i - start;
    }

    // Rows that left the list (a filter, a deleted row) take the open page back to the last one there is.
    if (_anchor >= rows) _anchor = rows == 0 ? 0 : before(rows).last;
    final anchor = _anchor;

    // The rows to lay out: until the height is over, taking every row not seen yet for the shortest seen. The layout
    // shows the ones that fit.
    final shortest = math.max(16.0, _heights.isEmpty ? widget.extent : math.min(widget.extent, _heights.values.reduce(math.min)));
    var end = anchor;
    var used = 0.0;
    while (end < rows && used <= full) {
      used += (end == anchor ? 0 : widget.gap) + (_heights[_key(end)] ?? (end >= count ? widget.moreExtent : shortest));
      end++;
    }
    final canBeSingle = anchor == 0 && end == rows;
    final fit = _fit?.token == _generation ? _fit : null;
    final int shown = fit != null ? math.min(fit.fitted, rows - anchor) : fits(anchor, canBeSingle && fits(0, full) == rows ? full : room);

    final starts = [...before(anchor), anchor];
    for (int next = anchor + math.max(1, shown); next < rows; next += math.max(1, fits(next, room))) {
      starts.add(next);
    }
    return _Page(
      first: anchor,
      page: starts.indexOf(anchor),
      starts: starts,
      canBeSingle: canBeSingle,
      rows: [
        for (var i = anchor; i < end; i++)
          KeyedSubtree(
            key: ValueKey(_key(i)),
            // A row that did not fit is laid out and not shown: the keyboard must not reach it either.
            child: ExcludeFocus(excluding: i - anchor >= shown, child: i >= count ? more! : widget.itemBuilder!(context, i)),
          ),
      ],
    );
  }

  /// The open page of rows whose heights are given.
  _Page _given(BuildContext context, double full, double room) {
    final count = widget.count;
    final more = widget.more;
    final rows = count + (more == null ? 0 : 1);
    double of(int i, bool first) => i >= count ? widget.moreExtent : widget.extentOf!(i, first);

    var all = 0.0;
    for (var i = 0; i < rows; i++) {
      all += of(i, i == 0);
    }
    final starts = <int>[0];
    if (all > full + 0.5) {
      var used = of(0, true);
      for (var i = 1; i < rows; i++) {
        if (used + of(i, false) > room + 0.5) {
          starts.add(i);
          used = of(i, true);
        } else {
          used += of(i, false);
        }
      }
    }
    if (_anchor >= rows) _anchor = starts.last;
    final page = starts.lastIndexWhere((s) => s <= _anchor);
    final start = starts[page];
    final end = page + 1 < starts.length ? starts[page + 1] : rows;
    final last = math.min(end, count);
    var given = 0.0;
    for (var i = start; i < end; i++) {
      given += of(i, i == start);
    }
    _declared = given;
    return _Page(
      first: start,
      page: page,
      starts: starts,
      canBeSingle: starts.length == 1,
      rows: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [if (last > start) widget.pageBuilder!(context, start, last), if (end > count) more!],
        ),
      ],
    );
  }
}

/// The open page as it is handed to the layout.
class _Page {
  const _Page({required this.first, required this.page, required this.starts, required this.canBeSingle, required this.rows});

  /// The index of the first row in [rows].
  final int first;
  final int page;

  /// The first row of every page.
  final List<int> starts;

  /// Every row of the list is in [rows]: when they all fit there is no pager.
  final bool canBeSingle;
  final List<Widget> rows;
}

/// What a layout of [_FitRows] held.
@immutable
class _Fit {
  const _Fit({required this.token, required this.first, required this.fitted, required this.header, required this.heights});
  final int token;
  final int first;

  /// How many rows are shown.
  final int fitted;
  final double header;

  /// Of every row that was laid out, shown or not.
  final List<double> heights;

  @override
  bool operator ==(Object other) =>
      other is _Fit && other.token == token && other.first == first && other.fitted == fitted && other.header == header && listEquals(other.heights, heights);

  @override
  int get hashCode => Object.hash(token, first, fitted, header, Object.hashAll(heights));
}

/// Lays out a header, rows and a pager in [height]: the header on top, then the rows that fit whole one under the other,
/// and the pager at the bottom. Rows that do not fit are laid out (to learn their height) and neither painted nor
/// touchable. When every row fits without the pager's height and [canBeSingle], the pager is the one left out.
class _FitRows extends MultiChildRenderObjectWidget {
  const _FitRows({
    required this.height,
    required this.padding,
    required this.gap,
    required this.hasHeader,
    required this.canBeSingle,
    required this.token,
    required this.first,
    required this.onFit,
    required super.children,
  });

  final double height;
  final EdgeInsets padding;
  final double gap;

  /// The first child is the header. The last child is always the pager.
  final bool hasHeader;
  final bool canBeSingle;
  final int token;
  final int first;
  final ValueChanged<_Fit> onFit;

  @override
  _RenderFitRows createRenderObject(BuildContext context) => _RenderFitRows()..configure(this);

  @override
  void updateRenderObject(BuildContext context, _RenderFitRows renderObject) => renderObject.configure(this);
}

class _FitParentData extends ContainerBoxParentData<RenderBox> {
  bool shown = true;
}

class _RenderFitRows extends RenderBox with ContainerRenderObjectMixin<RenderBox, _FitParentData>, RenderBoxContainerDefaultsMixin<RenderBox, _FitParentData> {
  late _FitRows _config;
  _Fit? _reported;

  void configure(_FitRows config) {
    _config = config;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _FitParentData) child.parentData = _FitParentData();
  }

  static _FitParentData _data(RenderBox child) => child.parentData! as _FitParentData;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(Size(constraints.maxWidth, _config.height));

  @override
  void performLayout() {
    final config = _config;
    final padding = config.padding;
    final width = constraints.maxWidth;
    final across = BoxConstraints.tightFor(width: width);
    final inner = BoxConstraints.tightFor(width: math.max(0.0, width - padding.horizontal));

    RenderBox? header;
    final pager = lastChild!;
    final rows = <RenderBox>[];
    for (var child = firstChild; child != null && child != pager; child = childAfter(child)) {
      if (config.hasHeader && child == firstChild) {
        header = child;
      } else {
        rows.add(child);
      }
    }

    var headerHeight = 0.0;
    if (header != null) {
      header.layout(across, parentUsesSize: true);
      headerHeight = header.size.height;
      _data(header)
        ..offset = Offset.zero
        ..shown = true;
    }
    pager.layout(across, parentUsesSize: true);
    final heights = [
      for (final row in rows) (row..layout(inner, parentUsesSize: true)).size.height,
    ];

    /// How many rows fit in [space]. The first always does: a page is never empty.
    int fits(double space) {
      var n = 0;
      var used = 0.0;
      for (final h in heights) {
        final next = used + (n == 0 ? 0 : config.gap) + h;
        if (n > 0 && next > space + 0.5) break;
        used = next;
        n++;
      }
      return n;
    }

    final full = math.max(0.0, config.height - headerHeight - padding.vertical);
    final all = fits(full);
    final single = config.canBeSingle && all == rows.length;
    final fitted = single ? all : fits(math.max(0.0, full - pager.size.height));

    var y = headerHeight + padding.top;
    for (var i = 0; i < rows.length; i++) {
      final data = _data(rows[i]);
      data.shown = i < fitted;
      if (i >= fitted) continue;
      if (i > 0) y += config.gap;
      data.offset = Offset(padding.left, y);
      y += heights[i];
    }
    // One row taller than the window: the box grows with it, and the page scrolls.
    final tall = math.max(config.height, y + padding.bottom + (single ? 0 : pager.size.height));
    _data(pager)
      ..shown = !single
      ..offset = Offset(0, tall - pager.size.height);
    size = constraints.constrain(Size(width, tall));

    final fit = _Fit(token: config.token, first: config.first, fitted: fitted, header: headerHeight, heights: heights);
    if (fit != _reported) {
      _reported = fit;
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (attached && _reported == fit) _config.onFit(fit);
      });
    }
  }

  @override
  bool paintsChild(RenderBox child) => _data(child).shown;

  @override
  void paint(PaintingContext context, Offset offset) {
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final data = _data(child);
      if (data.shown) context.paintChild(child, data.offset + offset);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (var child = lastChild; child != null; child = childBefore(child)) {
      final data = _data(child);
      if (!data.shown) continue;
      final target = child;
      if (result.addWithPaintOffset(offset: data.offset, position: position, hitTest: (result, at) => target.hitTest(result, position: at))) return true;
    }
    return false;
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (_data(child).shown) visitor(child);
    }
  }
}

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_badge.dart';
import 'app_button.dart' show AppIconButton;
import 'app_glyph.dart';
import 'app_icons.dart';
import 'app_menu.dart';
import 'app_tabs.dart' show AppTabData, TabToneDot;
import 'app_text_field.dart' show AppSearchField;
import 'motion/ink_line.dart';
import 'motion/scrubbable_nav_wrapper.dart';
import 'pressable.dart';

/// Search in the top bar: an icon that opens the field under the row. Closing it clears what was typed.
class TopBarSearch {
  const TopBarSearch({required this.hint, required this.controller, required this.onChanged});
  final String hint;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
}

/// The top of a list screen: a row with the screen's name at the start and its icon actions at the end, and under it the
/// filters (the [tabs]) sharing the width equally, on one surface that runs up under the status bar. A page with a single
/// tab has just the row, its name being that tab's label. Nothing scrolls: with more than [maxTabs] filters they become
/// one button next to the name that opens a menu.
///
/// It is built to grow: any number of [actions] can follow the name, [search] adds the search icon and its field under the
/// row (above the tabs), and [below] opens any other region under the tabs.
/// The notice bar for a state of the whole screen (offline) sits above the row.
///
/// The bar's lower edge is a line of ink ([InkLinePainter]). The ink gathers under the chosen filter, where it is the
/// filters' indicator and follows the finger; on a bar without filters it gathers under the screen's name. A drip
/// hangs from the gathered ink over the page: it is drawn in the overlay, because the page is painted after the bar.
class AppTopBar extends StatefulWidget {
  const AppTopBar({
    super.key,
    required this.tabs,
    required this.index,
    this.title,
    required this.onChanged,
    this.actions = const [],
    this.search,
    this.onBack,
    this.notice,
    this.below,
    this.maxWidth,
  });

  final List<AppTabData> tabs;
  final int index;

  /// The screen's name, in the first row. With it, [tabs] are a filter row under it, sharing the width equally; a bar with
  /// more tabs than fit (over [maxTabs]) turns them into one button that opens a menu instead, so nothing ever scrolls.
  /// Without it (or with a single tab) the first tab's label is the title.
  final String? title;

  static const int maxTabs = 5;
  final ValueChanged<int> onChanged;

  /// Icon buttons at the end of the row, after the search icon.
  final List<Widget> actions;

  final TopBarSearch? search;

  /// For a page that is one level down: shows the back button before the tabs (such a page has a single tab, its name) and
  /// owns what "back" does, for the button and for the system back (Android back, the browser's) alike.
  ///
  /// When the page has something under it in its navigator, the system back is left alone and pops as usual; when it has
  /// nothing (opened by address), the system back runs [onBack] too, so it goes where the button goes instead of leaving
  /// the app.
  final VoidCallback? onBack;

  /// A bar above the row.
  final Widget? notice;

  /// A region under the row (under the search field if both are open).
  final Widget? below;

  /// Keeps the content of the bar to a column on a wide window; the surface itself stays edge to edge.
  final double? maxWidth;

  static const double height = 52;

  /// The filters' row.
  static const double tabsHeight = 44;

  @override
  State<AppTopBar> createState() => _AppTopBarState();
}

class _AppTopBarState extends State<AppTopBar> {
  late bool _searchOpen = widget.search?.controller.text.isNotEmpty ?? false;

  // The drips under the gathered ink hang below the bar, in the overlay. They follow the row the ink gathers in.
  final _row = LayerLink();
  final _gather = ValueNotifier<InkGather>((centre: 0, width: 0, drip: 0));

  /// How wide the ink gathers under the screen's name, and how far its middle is from the bar's start edge.
  static const double _nameGather = 70;
  static const double _nameAt = 40;
  static const double _nameAtAfterBack = 84;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _gather.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    final s = widget.search!;
    if (_searchOpen && s.controller.text.isNotEmpty) {
      s.controller.clear();
      s.onChanged('');
    }
    setState(() => _searchOpen = !_searchOpen);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final search = widget.search;
    final multi = widget.tabs.length > 1;
    final titled = multi && widget.title != null;
    final useMenu = titled && widget.tabs.length > AppTopBar.maxTabs;
    final heading = titled ? widget.title! : widget.tabs.first.label;
    final showTabs = multi && !useMenu;
    final ink = c.textBrand;
    final splash = AppGlyphIcon.splashFor(ink);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final routeShown = ModalRoute.of(context)?.animation ?? kAlwaysCompleteAnimation;
    // Without filters the ink gathers under the screen's name, which stands at the bar's start edge.
    final nameAt = widget.onBack != null ? _nameAtAfterBack : _nameAt;
    if (!showTabs) _gather.value = (centre: rtl ? -nameAt : nameAt, width: _nameGather, drip: 1);
    Widget nameRow(Widget row) => showTabs
        ? row
        : CompositedTransformTarget(
            link: _row,
            child: LayoutBuilder(
              builder: (context, box) => CustomPaint(
                foregroundPainter: InkGatherPainter(ink: ink, centre: rtl ? box.maxWidth - nameAt : nameAt, width: _nameGather),
                child: row,
              ),
            ),
          );
    Widget bar = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ?widget.notice,
        nameRow(SizedBox(
          height: AppTopBar.height,
          child: Row(
            children: [
              if (widget.onBack != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: Space.xs),
                  child: AppIconButton(icon: AppIcons.back, onPressed: widget.onBack, semanticLabel: 'חזרה'),
                ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: Space.lg),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            heading,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.titleMedium.copyWith(color: c.textPrimary),
                          ),
                        ),
                        if (useMenu) ...[
                          const SizedBox(width: Space.md),
                          Flexible(
                            child: _FilterMenu(tabs: widget.tabs, index: widget.index, onChanged: widget.onChanged),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              if (search != null)
                AppIconButton(
                  icon: _searchOpen ? AppIcons.close : AppIcons.search,
                  onPressed: _toggleSearch,
                  semanticLabel: _searchOpen ? 'סגירת החיפוש' : 'חיפוש',
                  badge: !_searchOpen && search.controller.text.isNotEmpty,
                ),
              ...widget.actions,
              const SizedBox(width: Space.xs),
            ],
          ),
        )),
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: double.infinity,
            child: search != null && _searchOpen
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(Space.lg, Space.xs, Space.lg, Space.md),
                    child: AppSearchField(autofocus: true, hint: search.hint, controller: search.controller, onChanged: search.onChanged),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ),
        if (showTabs)
          _TabRow(
            count: widget.tabs.length,
            child: ScrubbableNavWrapper(
              itemCount: widget.tabs.length,
              selectedIndex: widget.index,
              onSelected: widget.onChanged,
              indicatorHeight: InkLine.band,
              indicatorTop: AppTopBar.tabsHeight - InkLine.band,
              lift: false,
              // The gathered ink is drawn across the row, on the bar's line; its drips hang below the row.
              trackBuilder: (context, centre, width, rest) {
                final gather = (centre: centre, width: width * 0.78, drip: InkLine.dripFor(width, rest));
                _gather.value = gather;
                return CompositedTransformTarget(
                  link: _row,
                  child: CustomPaint(painter: InkGatherPainter(ink: ink, centre: gather.centre, width: gather.width)),
                );
              },
              builder: (context, current) => Row(
                children: [
                  for (var i = 0; i < widget.tabs.length; i++)
                    Expanded(
                      child: _Tab(widget.tabs[i], selected: i == current, onTap: () => widget.onChanged(i)),
                    ),
                ],
              ),
            ),
          ),
        ?widget.below,
        // The drips' place in the overlay. It stands on its own, with no child of the bar inside it: an overlay portal is
        // a place of its own for screen readers, and one around the row would merge the back button with the name.
        if (Overlay.maybeOf(context) != null)
          _InkDripsPortal(
            link: _row,
            gather: _gather,
            ink: ink,
            splash: splash,
            // With filters the gathered ink is measured from the row's left edge; under the name, from the bar's start.
            anchor: showTabs || !rtl ? Alignment.bottomLeft : Alignment.bottomRight,
            shown: routeShown,
          ),
      ],
    );
    if (widget.maxWidth != null) {
      bar = Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: widget.maxWidth!),
          child: bar,
        ),
      );
    }
    Widget surface = ColoredBox(
      color: c.bgSurface,
      child: CustomPaint(
        foregroundPainter: InkLinePainter(ink: ink, splash: splash),
        child: SafeArea(bottom: false, child: bar),
      ),
    );
    final onBack = widget.onBack;
    if (onBack != null) {
      // The system back (Android back, the browser's) goes where the button goes when the page has nothing under it to
      // pop to; otherwise the navigator pops as usual, with its own transition.
      surface = PopScope(
        canPop: Navigator.canPop(context),
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) onBack();
        },
        child: surface,
      );
    }
    return surface;
  }
}

/// The filters' row. On a phone, and in a narrow pane, the filters share the width. A bar running across a computer's
/// page would stretch three filters to a third of the screen each, far from their names: there they keep a tab's width
/// at the start edge, under the page's name.
class _TabRow extends StatelessWidget {
  const _TabRow({required this.count, required this.child});
  final int count;
  final Widget child;

  static const double desktopTabWidth = 160;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width < Breakpoints.desktop) return child;
    return LayoutBuilder(
      builder: (context, box) {
        final natural = count * desktopTabWidth;
        if (box.maxWidth <= natural * 1.5) return child;
        return Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: Space.sm),
            child: SizedBox(width: natural, child: child),
          ),
        );
      },
    );
  }
}

/// One filter of the row under the title: the label centred in its share of the width. The underline under the chosen one
/// is the row's indicator, which can be scrubbed across the filters.
class _Tab extends StatelessWidget {
  const _Tab(this.data, {required this.selected, required this.onTap});
  final AppTabData data;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      borderRadius: Radii.none,
      semanticLabel: data.label,
      motion: PressMotion.none,
      builder: (_, _) => Container(
        height: AppTopBar.tabsHeight,
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                data.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.labelMedium.copyWith(color: selected ? c.textBrand : c.textSecondary),
              ),
            ),
            if (data.count != null) ...[const SizedBox(width: 4), CountBadge(data.count!)],
            if (data.tone != null) ...[const SizedBox(width: 6), TabToneDot(data.tone!)],
          ],
        ),
      ),
    );
  }
}

/// For a bar with too many filters to share the width: the chosen one as a button that opens the list.
class _FilterMenu extends StatelessWidget {
  const _FilterMenu({required this.tabs, required this.index, required this.onChanged});
  final List<AppTabData> tabs;
  final int index;
  final ValueChanged<int> onChanged;

  static String _text(AppTabData t) => t.count == null ? t.label : '${t.label} · ${t.count}';

  @override
  Widget build(BuildContext context) {
    final current = tabs[index];
    return AppMenuPill(
      label: _text(current),
      semanticLabel: 'סינון: ${current.label}',
      entries: [
        for (var i = 0; i < tabs.length; i++) AppMenuEntry(label: _text(tabs[i]), onSelected: () => onChanged(i), icon: i == index ? AppIcons.check : null),
      ],
    );
  }
}

/// What sits under an [AppTopBar]. The bar takes the status bar's height itself, but the page around it still reports that
/// height as its top padding, and a list with no padding of its own would leave an empty band of that height under the bar
/// (on a phone with a notch; nowhere else). Wrap the part of the page below the bar in this.
class UnderTopBar extends StatelessWidget {
  const UnderTopBar({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery.removePadding(context: context, removeTop: true, child: child);
}

/// The place of a bar's drips in the overlay, above the page: they follow [link] (the bar's lower edge) from there.
///
/// It keeps its own controller, so the portal and its controller always come and go together: the bar's children change
/// (filters, a row below), and a portal made anew beside a controller that outlived the last one loses hold of it.
class _InkDripsPortal extends StatefulWidget {
  const _InkDripsPortal({
    required this.link,
    required this.gather,
    required this.ink,
    required this.splash,
    required this.anchor,
    required this.shown,
  });

  final LayerLink link;
  final ValueListenable<InkGather> gather;
  final Color ink;
  final Color splash;
  final Alignment anchor;
  final Animation<double> shown;

  @override
  State<_InkDripsPortal> createState() => _InkDripsPortalState();
}

class _InkDripsPortalState extends State<_InkDripsPortal> {
  final _portal = OverlayPortalController();

  @override
  void initState() {
    super.initState();
    _portal.show();
  }

  @override
  Widget build(BuildContext context) => OverlayPortal(
    controller: _portal,
    overlayChildBuilder: (_) => Positioned(
      left: 0,
      top: 0,
      child: ExcludeSemantics(
        child: IgnorePointer(
          child: CompositedTransformFollower(
            link: widget.link,
            showWhenUnlinked: false,
            targetAnchor: widget.anchor,
            // The page's own way in and out (a fade, a slide) carries the bar; the drips fade with it.
            child: FadeTransition(
              opacity: widget.shown,
              child: CustomPaint(
                size: const Size.square(1),
                painter: InkLineDripsPainter(ink: widget.ink, splash: widget.splash, gather: widget.gather),
              ),
            ),
          ),
        ),
      ),
    ),
    // Nothing of the bar goes inside: an overlay portal is a place of its own for screen readers, and one around the
    // row would merge the back button with the name.
    child: const SizedBox.shrink(),
  );
}

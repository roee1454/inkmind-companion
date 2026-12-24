import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_badge.dart';
import 'app_button.dart' show AppBackButton, AppIconButton;
import 'app_desk.dart';
import 'app_icons.dart';
import 'app_menu.dart';
import 'app_segmented_control.dart';
import 'app_tabs.dart' show AppTabData, TabToneDot;
import 'app_text_field.dart' show AppSearchField;
import 'motion/ink_island.dart';
import 'motion/page_arrival.dart';
import 'motion/scrubbable_nav_wrapper.dart';
import 'pressable.dart';

/// Search in the top bar: an icon that opens the field under the row. Closing it clears what was typed.
class TopBarSearch {
  const TopBarSearch({required this.hint, required this.controller, required this.onChanged, this.pinned = false});
  final String hint;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  /// The field is always there in the computer's card look, for a list that is mostly searched.
  final bool pinned;
}

/// The top of a screen: the screen's name, large, at the start and its icon actions at the end, and under it the
/// filters (the [tabs]) in a floating capsule. It has no bar of its own: the name stands on the page. A page with a
/// single tab has just the name, which is that tab's label. Nothing scrolls: with more than [maxTabs] filters they
/// become one button next to the name that opens a menu.
///
/// It is built to grow: any number of [actions] can follow the name, [search] adds the search icon and its field under the
/// row (above the tabs), and [below] opens any other region under the tabs.
/// The notice bar for a state of the whole screen (offline) sits above the row.
///
/// The ink is in what you touch: the chosen filter stands on a blot that follows the finger across the capsule, and
/// the way back from a page one level down is a small island of ink.
///
/// In the computer's card look ([Desk]) it is a page's heading, or the head of a pane: the name and the actions on one
/// line, with the filters beside the name on a page and under it in a pane.
///
/// In the look without ink ([InkLook.none]) it is a white bar that runs up under the status bar, a little lower, with a
/// line under the chosen filter.
class AppTopBar extends StatefulWidget {
  const AppTopBar({
    super.key,
    required this.tabs,
    required this.index,
    this.title,
    this.subtitle,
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

  /// In the computer's card look, a sentence under the name that says what the page is.
  final String? subtitle;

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

  /// Keeps the content of the bar to a column on a wide window.
  final double? maxWidth;

  static const double height = 56;
  static const double plainHeight = 52;

  /// The filters' capsule, and one filter inside it.
  static const double tabsHeight = 44;
  static const double tabHeight = 36;

  @override
  State<AppTopBar> createState() => _AppTopBarState();
}

class _AppTopBarState extends State<AppTopBar> {
  late bool _searchOpen = widget.search?.controller.text.isNotEmpty ?? false;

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
    final onBack = widget.onBack;
    if (context.onDesk) return _desk(context, heading: heading, showTabs: showTabs, useMenu: useMenu);
    final ink = DisplayScope.of(context).components.hasInk;
    Widget bar = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ?widget.notice,
        SizedBox(
          height: ink ? AppTopBar.height : AppTopBar.plainHeight,
          child: Row(
            children: [
              if (onBack != null)
                Padding(
                  padding: EdgeInsetsDirectional.only(start: ink ? Space.md : Space.xs),
                  child: AppBackButton(onPressed: onBack),
                ),
              Expanded(
                child: Padding(
                  padding: EdgeInsetsDirectional.only(start: ink && onBack != null ? Space.md : Space.lg),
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
                            // A page of the navigation says its name loudest; a page one level down, a size quieter.
                            style: switch ((ink, onBack != null)) {
                              (false, _) => AppText.titleMedium,
                              (true, true) => AppText.titleLarge,
                              (true, false) => AppText.titleLarge.copyWith(fontSize: 28, height: 36 / 28),
                            }.copyWith(color: c.textPrimary),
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
              const SizedBox(width: Space.sm),
            ],
          ),
        ),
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
        if (showTabs && !ink)
          _TabRow(
            count: widget.tabs.length,
            child: AppFilterTabs(tabs: widget.tabs, index: widget.index, onChanged: widget.onChanged),
          ),
        if (showTabs && ink)
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.sm),
            child: _TabRow(
              count: widget.tabs.length,
              child: AppFilterTabs(tabs: widget.tabs, index: widget.index, onChanged: widget.onChanged),
            ),
          ),
        ?widget.below,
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
    // With ink there is no surface: the name and the capsule stand on the page itself.
    Widget surface = SafeArea(bottom: false, child: bar);
    if (!ink) {
      surface = DecoratedBox(
        decoration: BoxDecoration(
          color: c.bgSurface,
          border: Border(bottom: BorderSide(color: c.borderDefault)),
        ),
        child: surface,
      );
    }
    return ArrivingPart(child: _withBack(context, surface));
  }

  /// The system back (Android back, the browser's) goes where the button goes when the page has nothing under it to pop to;
  /// otherwise the navigator pops as usual, with its own transition.
  Widget _withBack(BuildContext context, Widget child) {
    final onBack = widget.onBack;
    if (onBack == null) return child;
    return PopScope(
      canPop: Navigator.canPop(context),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onBack();
      },
      child: child,
    );
  }

  Widget _desk(BuildContext context, {required String heading, required bool showTabs, required bool useMenu}) {
    final card = context.onCard;
    final search = widget.search;
    final searchOpen = search != null && (_searchOpen || search.pinned);
    final tabs = AppFilterTabs(tabs: widget.tabs, index: widget.index, onChanged: widget.onChanged);
    final under = <Widget>[
      if (searchOpen) AppSearchField(autofocus: !search.pinned, hint: search.hint, controller: search.controller, onChanged: search.onChanged),
      if (showTabs && card) tabs,
    ];
    final bar = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?widget.notice,
        Padding(
          padding: card ? const EdgeInsetsDirectional.fromSTEB(DeskSizes.edge, 18, DeskSizes.edge, Space.md) : const EdgeInsets.only(bottom: 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.md,
            children: [
              DeskTitle(
                title: heading,
                subtitle: widget.subtitle,
                subtitleLines: 3,
                leading: widget.onBack == null ? null : AppBackButton(onPressed: widget.onBack),
                beside: [
                  if (useMenu) _FilterMenu(tabs: widget.tabs, index: widget.index, onChanged: widget.onChanged),
                  if (showTabs && !card) SizedBox(width: AppFilterTabs.deskWidth(context, widget.tabs), child: tabs),
                ],
                actions: [
                  if (search != null && !search.pinned)
                    AppIconButton(
                      icon: _searchOpen ? AppIcons.close : AppIcons.search,
                      onPressed: _toggleSearch,
                      semanticLabel: _searchOpen ? 'סגירת החיפוש' : 'חיפוש',
                      badge: !_searchOpen && search.controller.text.isNotEmpty,
                    ),
                  ...widget.actions,
                ],
              ),
              ...under,
              ?widget.below,
            ],
          ),
        ),
      ],
    );
    final width = widget.maxWidth;
    return ArrivingPart(
      child: _withBack(
        context,
        // In a wide pane the name and the actions keep to the column of what is under them.
        width == null || !card
            ? bar
            : Align(
                alignment: AlignmentDirectional.topStart,
                child: ConstrainedBox(constraints: BoxConstraints(maxWidth: width), child: bar),
              ),
      ),
    );
  }
}

/// The filters of an [AppTopBar], [AppTopBar.tabsHeight] high: a capsule of its own, or in the look without ink a row on
/// whatever surface it stands on.
class AppFilterTabs extends StatelessWidget {
  const AppFilterTabs({super.key, required this.tabs, required this.index, required this.onChanged});

  final List<AppTabData> tabs;
  final int index;
  final ValueChanged<int> onChanged;

  static const double deskHeight = 40;

  /// How wide the filters stand beside a page's name: as wide each as the longest asks for, its count included.
  static double deskWidth(BuildContext context, List<AppTabData> tabs) =>
      (AppSegmentedControl.optionWidth(context, tabs.map((t) => t.label)) + (tabs.any((t) => t.count != null || t.tone != null) ? 28 : 0)) * tabs.length + 8;

  @override
  Widget build(BuildContext context) => DisplayScope.of(context).components.hasInk || context.onDesk
      ? _TabCapsule(tabs: tabs, index: index, onChanged: onChanged)
      : _TabLine(tabs: tabs, index: index, onChanged: onChanged);
}

/// The filters in a capsule floating on the page. The chosen one stands on a blot of ink, the capsule's indicator,
/// which can be scrubbed across the filters.
class _TabCapsule extends StatelessWidget {
  const _TabCapsule({required this.tabs, required this.index, required this.onChanged});
  final List<AppTabData> tabs;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // In the card look the capsule is a track set into the page or the card, not something that floats over it.
    final desk = context.onDesk;
    final height = desk ? AppFilterTabs.deskHeight : AppTopBar.tabsHeight;
    final tabHeight = desk ? height - 8 : AppTopBar.tabHeight;
    final blot = tabHeight - (desk ? 0 : 2);
    final ink = DisplayScope.of(context).components.hasInk;
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: desk ? c.bgSubtle : c.bgSurface,
        borderRadius: Radii.circular(height / 2),
        border: desk ? null : Border.all(color: c.borderDefault),
        // Kept short: the page under the bar is painted after it, and would cut a longer shadow.
        boxShadow: desk ? null : const [BoxShadow(color: Color(0x140A1F4D), offset: Offset(0, 2), blurRadius: 8)],
      ),
      child: ScrubbableNavWrapper(
        itemCount: tabs.length,
        selectedIndex: index,
        onSelected: onChanged,
        padding: EdgeInsets.symmetric(horizontal: 4, vertical: desk ? 4 : 3),
        indicatorHeight: blot,
        mark: ink ? InkMark(color: c.textBrand, radius: blot / 2, rough: 0.8, dripWidth: 8) : null,
        indicator: ink
            ? CustomPaint(size: Size.infinite, painter: InkBlotPainter(color: c.textBrand, radius: blot / 2, rough: 0.8, fleck: false))
            : DecoratedBox(
                decoration: BoxDecoration(color: c.textBrand, borderRadius: Radii.circular(blot / 2)),
                child: const SizedBox.expand(),
              ),
        builder: (context, current) => Row(
          children: [
            for (var i = 0; i < tabs.length; i++)
              Expanded(
                child: _Tab(tabs[i], height: tabHeight, color: i == current ? c.textOnPrimary : c.textSecondary, onTap: () => onChanged(i)),
              ),
          ],
        ),
      ),
    );
  }
}

/// The filters in the look without ink: a row on the bar's own surface, with a line under the chosen one that can be
/// scrubbed across them.
class _TabLine extends StatelessWidget {
  const _TabLine({required this.tabs, required this.index, required this.onChanged});
  final List<AppTabData> tabs;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ScrubbableNavWrapper(
      itemCount: tabs.length,
      selectedIndex: index,
      onSelected: onChanged,
      indicatorHeight: 3,
      indicatorTop: AppTopBar.tabsHeight - 3,
      lift: false,
      indicator: ColoredBox(color: c.actionPrimary),
      builder: (context, current) => Row(
        children: [
          for (var i = 0; i < tabs.length; i++)
            Expanded(
              child: _Tab(
                tabs[i],
                color: i == current ? c.textBrand : c.textSecondary,
                height: AppTopBar.tabsHeight,
                onTap: () => onChanged(i),
              ),
            ),
        ],
      ),
    );
  }
}

/// The width of the filters' capsule. On a phone, and in a narrow pane, it takes the width and the filters share it. A
/// capsule running across a computer's page would stretch three filters to a third of the screen each, far from their
/// names: there they keep a tab's width at the start edge, under the page's name.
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
          child: SizedBox(width: natural, child: child),
        );
      },
    );
  }
}

/// One filter: the label centred in its share of the width. What marks the chosen one is the row's indicator.
class _Tab extends StatelessWidget {
  const _Tab(this.data, {required this.color, required this.onTap, this.height = AppTopBar.tabHeight});
  final AppTabData data;
  final Color color;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      borderRadius: Radii.none,
      semanticLabel: data.label,
      motion: PressMotion.none,
      builder: (_, _) => Container(
        height: height,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: Space.xs),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                data.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.labelMedium.copyWith(color: color),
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
      // The button is narrow: it names the chosen filter, and the counts are in the list it opens.
      label: current.label,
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
  Widget build(BuildContext context) => ArrivingPart(
    child: MediaQuery.removePadding(context: context, removeTop: true, child: child),
  );
}

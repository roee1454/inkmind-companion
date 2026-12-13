import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_badge.dart';
import 'app_button.dart' show AppIconButton;
import 'app_icons.dart';
import 'app_menu.dart';
import 'app_tabs.dart' show AppTabData;
import 'app_text_field.dart' show AppSearchField;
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
/// row, and [below] opens any other region there.
/// The notice bar for a state of the whole screen (offline) sits above the row.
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
    Widget bar = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ?widget.notice,
        SizedBox(
          height: AppTopBar.height,
          child: Row(
            children: [
              if (widget.onBack != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: Space.xs),
                  // chevron_left mirrors itself in right-to-left, so it points to the start of the line: back.
                  child: AppIconButton(icon: AppIcons.chevronLeft, onPressed: widget.onBack, semanticLabel: 'חזרה'),
                ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: Space.lg),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(child: Text(heading, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.titleMedium.copyWith(color: c.textPrimary))),
                        if (useMenu) ...[const SizedBox(width: Space.md), Flexible(child: _FilterMenu(tabs: widget.tabs, index: widget.index, onChanged: widget.onChanged))],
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
        ),
        if (showTabs)
          Row(
            children: [
              for (var i = 0; i < widget.tabs.length; i++) Expanded(child: _Tab(widget.tabs[i], selected: i == widget.index, onTap: () => widget.onChanged(i))),
            ],
          ),
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (search != null && _searchOpen)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Space.lg, Space.xs, Space.lg, Space.md),
                    child: AppSearchField(autofocus: true, hint: search.hint, controller: search.controller, onChanged: search.onChanged),
                  ),
                ?widget.below,
              ],
            ),
          ),
        ),
      ],
    );
    if (widget.maxWidth != null) {
      bar = Center(
        child: ConstrainedBox(constraints: BoxConstraints(maxWidth: widget.maxWidth!), child: bar),
      );
    }
    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgSurface,
        border: Border(bottom: BorderSide(color: c.borderDefault)),
      ),
      child: SafeArea(bottom: false, child: bar),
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

/// One filter of the row under the title: the label centred in its share of the width, an underline under the chosen one.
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
      builder: (_, _) => Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: selected ? c.actionPrimary : Colors.transparent, width: 3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: Text(data.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelMedium.copyWith(color: selected ? c.textBrand : c.textSecondary))),
            if (data.count != null) ...[const SizedBox(width: 4), CountBadge(data.count!)],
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
    final c = context.colors;
    final current = tabs[index];
    return AppMenuButton(
      entries: [
        for (var i = 0; i < tabs.length; i++) AppMenuEntry(label: _text(tabs[i]), onSelected: () => onChanged(i), icon: i == index ? AppIcons.check : null),
      ],
      builder: (context, toggle) => Pressable(
        onTap: toggle,
        borderRadius: Radii.full,
        semanticLabel: 'סינון: ${current.label}',
        builder: (_, _) => Container(
          height: 34,
          padding: const EdgeInsetsDirectional.only(start: Space.md, end: Space.sm),
          decoration: BoxDecoration(color: c.bgAccentSubtle, borderRadius: Radii.circular(Radii.full)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: Text(_text(current), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelMedium.copyWith(color: c.textBrand))),
              const SizedBox(width: 2),
              Icon(AppIcons.chevronDown, size: 18, color: c.textBrand),
            ],
          ),
        ),
      ),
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

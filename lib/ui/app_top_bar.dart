import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_badge.dart';
import 'app_button.dart' show AppIconButton;
import 'app_icons.dart';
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

/// The top of a list screen: no title (the bottom bar already says where you are), one row with the tabs at the start
/// and the screen's icon actions at the end, on one surface that runs up under the status bar.
///
/// It is built to grow: the tabs hug their text and scroll sideways when there are more than fit, any number of [actions]
/// can follow them, [search] adds the search icon and its field under the row, and [below] opens any other region there.
/// The notice bar for a state of the whole screen (offline) sits above the row.
class AppTopBar extends StatefulWidget {
  const AppTopBar({
    super.key,
    required this.tabs,
    required this.index,
    required this.onChanged,
    this.actions = const [],
    this.search,
    this.leading,
    this.notice,
    this.below,
    this.maxWidth,
  });

  final List<AppTabData> tabs;
  final int index;
  final ValueChanged<int> onChanged;

  /// Icon buttons at the end of the row, after the search icon.
  final List<Widget> actions;

  final TopBarSearch? search;

  /// Before the tabs, for a page that is one level down: its back button. Such a page has a single tab, its name.
  final Widget? leading;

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
    Widget bar = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ?widget.notice,
        SizedBox(
          height: AppTopBar.height,
          child: Row(
            children: [
              if (widget.leading != null) Padding(padding: const EdgeInsetsDirectional.only(start: Space.xs), child: widget.leading),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsetsDirectional.only(start: Space.sm),
                  child: Row(children: [for (var i = 0; i < widget.tabs.length; i++) _Tab(widget.tabs[i], selected: i == widget.index, onTap: () => widget.onChanged(i))]),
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
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgSurface,
        border: Border(bottom: BorderSide(color: c.borderDefault)),
      ),
      child: SafeArea(bottom: false, child: bar),
    );
  }
}

class _Tab extends StatefulWidget {
  const _Tab(this.data, {required this.selected, required this.onTap});
  final AppTabData data;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_Tab> createState() => _TabState();
}

class _TabState extends State<_Tab> {
  AppTabData get data => widget.data;
  bool get selected => widget.selected;

  @override
  void initState() {
    super.initState();
    if (selected) _reveal();
  }

  @override
  void didUpdateWidget(_Tab old) {
    super.didUpdateWidget(old);
    if (selected && !old.selected) _reveal();
  }

  /// The tab that opens is brought into view, so a row of tabs wider than the bar never hides the one you are on.
  void _reveal() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    Scrollable.ensureVisible(context, duration: const Duration(milliseconds: 180), curve: Curves.easeOutCubic, alignment: 0.5);
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: widget.onTap,
      borderRadius: Radii.none,
      semanticLabel: data.label,
      builder: (_, _) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.xs),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: Space.sm),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: selected ? c.actionPrimary : Colors.transparent, width: 3)),
          ),
          child: Row(
            children: [
              Text(data.label, style: AppText.labelLarge.copyWith(color: selected ? c.textBrand : c.textSecondary)),
              if (data.count != null) ...[const SizedBox(width: 6), CountBadge(data.count!)],
            ],
          ),
        ),
      ),
    );
  }
}

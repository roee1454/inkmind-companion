import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_badge.dart';
import 'app_tabs.dart' show AppTabData;
import 'pressable.dart';

/// The top of a list screen: no title (the bottom bar already says where you are), one row with the tabs at the start
/// and the screen's icon actions at the end, on one surface that runs up under the status bar.
///
/// It is built to grow: the tabs hug their text and scroll sideways when there are more than fit, any number of [actions]
/// can follow them, and [below] opens a region under the row (a search field, a filter) that the actions control. The notice
/// bar for a state of the whole screen (offline) sits above the row.
class AppTopBar extends StatelessWidget {
  const AppTopBar({
    super.key,
    required this.tabs,
    required this.index,
    required this.onChanged,
    this.actions = const [],
    this.notice,
    this.below,
    this.maxWidth,
  });

  final List<AppTabData> tabs;
  final int index;
  final ValueChanged<int> onChanged;

  /// Icon buttons at the end of the row.
  final List<Widget> actions;

  /// A bar above the row.
  final Widget? notice;

  /// A region under the row that opens and closes with its content (it animates its height).
  final Widget? below;

  /// Keeps the content of the bar to a column on a wide window; the surface itself stays edge to edge.
  final double? maxWidth;

  static const double height = 52;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget bar = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ?notice,
        SizedBox(
          height: height,
          child: Row(
            children: [
              Expanded(
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsetsDirectional.only(start: Space.sm),
                  children: [for (var i = 0; i < tabs.length; i++) _Tab(tabs[i], selected: i == index, onTap: () => onChanged(i))],
                ),
              ),
              ...actions,
              const SizedBox(width: Space.xs),
            ],
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: SizedBox(width: double.infinity, child: below),
        ),
      ],
    );
    if (maxWidth != null) {
      bar = Center(
        child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth!), child: bar),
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

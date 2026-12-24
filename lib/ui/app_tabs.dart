import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_badge.dart';
import 'app_list.dart' show HoverLit;
import 'app_phone.dart';
import 'app_segmented_control.dart';
import 'motion/scrubbable_nav_wrapper.dart';
import 'pressable.dart';

class AppTabData {
  const AppTabData(this.label, {this.count, this.tone});

  final String label;
  final int? count;

  /// A dot after the label when the tab's content needs attention (warning, danger); null for none.
  final StatusTone? tone;
}

/// The 7px dot of a tab whose content needs attention.
class TabToneDot extends StatelessWidget {
  const TabToneDot(this.tone, {super.key});

  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final (_, fg) = statusToneColors(context.colors, tone);
    final color = tone == StatusTone.warning && Theme.of(context).brightness == Brightness.light ? Palette.amber500 : fg;
    return Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
  }
}

/// Underlined top tabs; the tabs share the width equally. The underline is one shared indicator that can be scrubbed
/// across the tabs (see [ScrubbableNavWrapper]).
class AppTabs extends StatelessWidget {
  const AppTabs({super.key, required this.tabs, required this.index, required this.onChanged}) : fit = false;

  /// The parts of a page on a computer, beside or under a heading: each as wide as its own words, and the line under the
  /// row belongs to whatever holds it. The words at both ends stand [fitSide] in from the row's edges. Labels only.
  const AppTabs.fit({super.key, required this.tabs, required this.index, required this.onChanged}) : fit = true;

  static const double fitSide = 13;

  final List<AppTabData> tabs;
  final int index;
  final ValueChanged<int> onChanged;
  final bool fit;

  Widget _fitted(BuildContext context) {
    final c = context.colors;
    final widths = [for (final tab in tabs) (AppSegmentedControl.optionWidth(context, [tab.label]) - Space.lg * 2 + fitSide * 2).ceilToDouble()];
    return SizedBox(
      width: widths.fold<double>(0, (sum, w) => sum + w),
      child: ScrubbableNavWrapper(
        itemCount: tabs.length,
        selectedIndex: index,
        onSelected: onChanged,
        flex: widths,
        indicatorHeight: 3,
        indicatorTop: 41,
        lift: false,
        indicator: Padding(
          padding: const EdgeInsets.symmetric(horizontal: fitSide),
          child: ColoredBox(color: c.actionPrimary),
        ),
        builder: (context, current) => Row(
          children: [
            for (final (i, tab) in tabs.indexed)
              Expanded(
                flex: widths[i].toInt(),
                child: Semantics(
                  selected: i == index,
                  child: Pressable(
                    onTap: () => onChanged(i),
                    borderRadius: Radii.sm,
                    semanticLabel: tab.label,
                    motion: PressMotion.none,
                    hoverTint: false,
                    builder: (_, _) => HoverLit(
                      builder: (_, lit) => SizedBox(
                        height: 44,
                        child: Center(
                          child: Text(
                            tab.label,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.labelMedium.copyWith(color: i == current ? c.textBrand : lit ? c.textPrimary : c.textSecondary),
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

  @override
  Widget build(BuildContext context) {
    if (fit) return _fitted(context);
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgSurface,
        border: Border(bottom: BorderSide(color: c.borderDefault)),
      ),
      child: ScrubbableNavWrapper(
        itemCount: tabs.length,
        selectedIndex: index,
        onSelected: onChanged,
        indicatorHeight: 3,
        indicatorTop: 45,
        lift: false,
        indicator: DecoratedBox(
          decoration: BoxDecoration(color: c.actionPrimary, borderRadius: Radii.circular(2)),
        ),
        builder: (context, current) => Row(
          children: [
            for (var i = 0; i < tabs.length; i++)
              Expanded(
                child: Pressable(
                  onTap: () => onChanged(i),
                  borderRadius: Radii.none,
                  semanticLabel: tabs[i].label,
                  motion: PressMotion.none,
                  builder: (_, _) => SizedBox(
                    height: 48,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            tabs[i].label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.labelLarge.copyWith(
                              color: i == current ? c.textBrand : c.textSecondary,
                            ),
                          ),
                        ),
                        if (tabs[i].count != null && !(context.onPhone && tabs[i].count == 0)) ...[
                          const SizedBox(width: 6),
                          CountBadge(tabs[i].count!),
                        ],
                        if (tabs[i].tone != null) ...[
                          const SizedBox(width: 6),
                          TabToneDot(tabs[i].tone!),
                        ],
                      ],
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

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_badge.dart';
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

/// Underlined top tabs; the tabs share the width equally.
class AppTabs extends StatelessWidget {
  const AppTabs({super.key, required this.tabs, required this.index, required this.onChanged});

  final List<AppTabData> tabs;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgSurface,
        border: Border(bottom: BorderSide(color: c.borderDefault)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < tabs.length; i++)
            Expanded(
              child: Pressable(
                onTap: () => onChanged(i),
                borderRadius: Radii.none,
                semanticLabel: tabs[i].label,
                builder: (_, _) => SizedBox(
                  height: 48,
                  child: Column(
                    children: [
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                tabs[i].label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.labelLarge.copyWith(
                                  color: i == index ? c.textBrand : c.textSecondary,
                                ),
                              ),
                            ),
                            if (tabs[i].count != null) ...[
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
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        height: 3,
                        decoration: BoxDecoration(
                          color: i == index ? c.actionPrimary : Colors.transparent,
                          borderRadius: Radii.circular(2),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

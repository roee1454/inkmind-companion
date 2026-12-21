import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_icons.dart';
import 'pressable.dart';
import 'app_glyph.dart';

/// One row of an [AppAccordion].
class AppAccordionSection {
  const AppAccordionSection({required this.title, required this.child, this.summary, this.count = 0});

  final String title;

  /// What is chosen inside, in a few words ("אורי, דנה"). Null or empty reads as [AppAccordion.emptySummary].
  final String? summary;

  /// How many choices are active inside; above zero the summary turns brand-coloured and a count shows.
  final int count;

  final Widget child;
}

/// Full-width stacked rows that open and close in place: a title, a one-line summary of what is chosen and a chevron.
/// Rows are separated by hairlines and have no card around them, so the accordion fits a sheet or a sheet edge to
/// edge. By default one row is open at a time; [allowMultiple] lets several stay open.
class AppAccordion extends StatefulWidget {
  const AppAccordion({
    super.key,
    required this.sections,
    this.allowMultiple = false,
    this.initiallyOpen = const {},
    this.emptySummary = 'הכל',
  });

  final List<AppAccordionSection> sections;
  final bool allowMultiple;

  /// Indexes of the rows open at the start.
  final Set<int> initiallyOpen;
  final String emptySummary;

  @override
  State<AppAccordion> createState() => _AppAccordionState();
}

class _AppAccordionState extends State<AppAccordion> {
  late final Set<int> _open = {...widget.initiallyOpen};

  void _toggle(int i) => setState(() {
    if (_open.remove(i)) return;
    if (!widget.allowMultiple) _open.clear();
    _open.add(i);
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < widget.sections.length; i++) ...[
          if (i > 0) Container(height: 1, color: c.borderDefault),
          _Row(
            section: widget.sections[i],
            emptySummary: widget.emptySummary,
            open: _open.contains(i),
            onToggle: () => _toggle(i),
          ),
        ],
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.section, required this.emptySummary, required this.open, required this.onToggle});
  final AppAccordionSection section;
  final String emptySummary;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final active = section.count > 0;
    final summary = (section.summary == null || section.summary!.isEmpty) ? emptySummary : section.summary!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Pressable(
          onTap: onToggle,
          borderRadius: Radii.md,
          semanticLabel: '${section.title}, $summary',
          builder: (_, pressed) => Container(
            constraints: const BoxConstraints(minHeight: 60),
            padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md),
            color: pressed ? c.bgSubtle : Colors.transparent,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(section.title, style: AppText.labelLarge.copyWith(color: c.textPrimary)),
                      const SizedBox(height: 2),
                      Text(
                        summary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.bodySmall.copyWith(color: active ? c.textBrand : c.textTertiary),
                      ),
                    ],
                  ),
                ),
                if (active) ...[
                  Container(
                    constraints: const BoxConstraints(minWidth: 22),
                    height: 22,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: c.bgAccentSubtle, borderRadius: Radii.circular(Radii.full)),
                    child: Text('${section.count}', style: AppText.labelSmall.copyWith(color: c.textBrand, height: 1)),
                  ),
                  const SizedBox(width: Space.sm),
                ],
                AnimatedRotation(
                  turns: open ? 0.5 : 0,
                  duration: const Duration(milliseconds: 180),
                  child: AppGlyphIcon(AppIcons.chevronDown, size: 24, color: c.textSecondary),
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: open
              ? Padding(padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.lg), child: section.child)
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

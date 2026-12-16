import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../color_catalog.dart';
import '../play_widgets.dart';

class FoundationsSection extends StatelessWidget {
  const FoundationsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final catalog = colorCatalog(c);
    return PlaySection(
      title: 'יסודות',
      note: 'כל הערכים מגיעים מה-tokens ב-Penpot. החליפו מצב בהיר/כהה בסרגל העליון.',
      children: [
        for (final group in catalog.entries)
          PlayDemo(
            label: 'צבעים · ${group.key}',
            child: Wrap(
              spacing: Space.md,
              runSpacing: Space.md,
              children: [for (final e in group.value) _Swatch(token: e.$1, color: e.$2)],
            ),
          ),
        PlayDemo(label: 'טיפוגרפיה · Secular One + Heebo', child: _TypeScale()),
        const PlayDemo(label: 'ריווח', child: _SpacingScale()),
        const PlayDemo(label: 'רדיוס פינות', child: _RadiusScale()),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.token, required this.color});

  final String token;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      width: 96,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 40,
            decoration: BoxDecoration(
              color: color,
              borderRadius: Radii.circular(Radii.sm),
              border: Border.all(color: c.borderDefault),
            ),
          ),
          const SizedBox(height: Space.xs),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              token,
              maxLines: 2,
              style: AppText.caption.copyWith(color: c.textSecondary, fontSize: 10, height: 1.2),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeScale extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final rows = <(String, TextStyle)>[
      ('Display Large 32/700', AppText.displayLarge),
      ('Title Large 24/700', AppText.titleLarge),
      ('Title Medium 20/600', AppText.titleMedium),
      ('Title Small 18/600', AppText.titleSmall),
      ('Body Large 18/400', AppText.bodyLarge),
      ('Body Medium 16/400', AppText.bodyMedium),
      ('Body Small 14/400', AppText.bodySmall),
      ('Label Large 16/600', AppText.labelLarge),
      ('Label Medium 14/600', AppText.labelMedium),
      ('Label Small 12/600', AppText.labelSmall),
      ('Caption 12/400', AppText.caption),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (name, style) in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('תור חדש נקבע ללקוח, 1,250 ₪', style: style.copyWith(color: c.textPrimary)),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(name, style: AppText.caption.copyWith(color: c.textTertiary)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SpacingScale extends StatelessWidget {
  const _SpacingScale();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    const steps = <(String, double)>[
      ('xxs', Space.xxs),
      ('xs', Space.xs),
      ('sm', Space.sm),
      ('md', Space.md),
      ('lg', Space.lg),
      ('xl', Space.xl),
      ('2xl', Space.xxl),
      ('3xl', Space.xxxl),
    ];
    return Column(
      children: [
        for (final (name, value) in steps)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.sm),
            child: Row(
              children: [
                SizedBox(
                  width: 72,
                  child: Text('$name · ${value.toInt()}', style: AppText.caption.copyWith(color: c.textSecondary)),
                ),
                Container(width: value, height: 12, color: c.actionSecondary),
              ],
            ),
          ),
      ],
    );
  }
}

class _RadiusScale extends StatelessWidget {
  const _RadiusScale();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    const steps = <(String, double)>[
      ('xs 6', Radii.xs),
      ('sm 8', Radii.sm),
      ('md 12', Radii.md),
      ('lg 16', Radii.lg),
      ('xl 24', Radii.xl),
      ('full', Radii.full),
    ];
    return Wrap(
      spacing: Space.md,
      runSpacing: Space.md,
      children: [
        for (final (name, r) in steps)
          Column(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: c.bgAccentSubtle,
                  borderRadius: Radii.circular(r),
                  border: Border.all(color: c.borderFocus, width: Strokes.thick),
                ),
              ),
              const SizedBox(height: Space.xs),
              Text(name, style: AppText.caption.copyWith(color: c.textSecondary)),
            ],
          ),
      ],
    );
  }
}

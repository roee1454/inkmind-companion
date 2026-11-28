import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// A titled group of demos inside the playground.
class PlaySection extends StatelessWidget {
  const PlaySection({super.key, required this.title, this.note, required this.children});

  final String title;
  final String? note;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppText.titleLarge.copyWith(color: c.textPrimary)),
          if (note != null) ...[
            const SizedBox(height: Space.xs),
            Text(note!, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
          ],
          const SizedBox(height: Space.lg),
          for (final w in children) ...[w, const SizedBox(height: Space.xl)],
        ],
      ),
    );
  }
}

/// One component demo: a caption and the live widget on a surface card.
class PlayDemo extends StatelessWidget {
  const PlayDemo({super.key, required this.label, required this.child, this.padded = true});

  final String label;
  final Widget child;

  /// False for full-bleed components (tabs, list rows, bottom nav).
  final bool padded;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: Space.sm),
          child: Text(label, style: AppText.labelSmall.copyWith(color: c.textTertiary)),
        ),
        Container(
          clipBehavior: Clip.antiAlias,
          padding: padded ? const EdgeInsets.all(Space.lg) : EdgeInsets.zero,
          decoration: BoxDecoration(
            color: c.bgSurface,
            borderRadius: Radii.circular(Radii.lg),
            border: Border.all(color: c.borderDefault),
          ),
          child: child,
        ),
      ],
    );
  }
}

/// Wrapping row of demo widgets with the standard gap.
class PlayWrap extends StatelessWidget {
  const PlayWrap({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: Space.md, runSpacing: Space.md, crossAxisAlignment: WrapCrossAlignment.center, children: children);
}

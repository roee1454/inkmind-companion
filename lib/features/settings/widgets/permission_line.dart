import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import 'settings_line.dart';

/// Where a permission stands, at the end of its line on a computer: a badge for what is left to do, quiet words for the rest.
Widget permissionState(({String label, StatusTone tone}) state) => state.tone == StatusTone.warning || state.tone == StatusTone.danger
    ? StatusBadge(label: state.label, tone: state.tone, dot: false)
    : SettingsLineValue(state.label);

/// What to do where the app itself cannot ask: numbered steps under the line, and a word for whoever is on another device.
class PermissionSteps extends StatelessWidget {
  const PermissionSteps(this.steps, {super.key, this.more});

  final List<String> steps;
  final String? more;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: Space.xxs, bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Space.sm,
        children: [
          for (final (i, step) in steps.indexed)
            Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: c.bgAccentSubtle, shape: BoxShape.circle),
                  child: Text('${i + 1}', style: AppText.labelSmall.copyWith(color: c.textBrand)),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(step, style: AppText.bodyMedium.copyWith(color: c.textPrimary))),
              ],
            ),
          if (more != null) Text(more!, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
        ],
      ),
    );
  }
}

/// A question under a line that opens its answer in place.
class PermissionTip extends StatefulWidget {
  const PermissionTip({super.key, required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  State<PermissionTip> createState() => _PermissionTipState();
}

class _PermissionTipState extends State<PermissionTip> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            expanded: _open,
            child: Pressable(
              onTap: () => setState(() => _open = !_open),
              borderRadius: Radii.sm,
              hoverTint: false,
              semanticLabel: widget.question,
              builder: (_, _) => HoverLit(
                enabled: true,
                builder: (_, lit) => SizedBox(
                  height: 28,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: Space.xs,
                    children: [
                      Text(
                        widget.question,
                        style: AppText.labelMedium.copyWith(
                          color: c.textLink,
                          decoration: lit ? TextDecoration.underline : TextDecoration.none,
                          decorationColor: c.textLink,
                        ),
                      ),
                      AppGlyphIcon(_open ? AppIcons.chevronUp : AppIcons.chevronDown, size: 16, color: c.textLink),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_open)
            Padding(
              padding: const EdgeInsets.only(top: Space.xs, bottom: Space.xs),
              child: Text(widget.answer, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
            ),
        ],
      ),
    );
  }
}

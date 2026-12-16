import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import 'settings_frame.dart';

/// One item of the permissions page: what it is, whether it is on, and what to do about it. Every permission (notifications,
/// biometrics, and whatever comes next) is one of these, so the page reads the same top to bottom.
class PermissionCard extends StatelessWidget {
  const PermissionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
    this.badge,
    this.children = const [],
  });

  final IconData icon;
  final String title;
  final String text;

  /// The state, only when there is one worth a pill.
  final ({String label, StatusTone tone})? badge;

  /// What can be done: buttons, and for biometrics the devices that have it.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final badge = this.badge;
    return SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.md,
        children: [
          Row(
            children: [
              Container(
                width: Sizes.controlSm,
                height: Sizes.controlSm,
                decoration: BoxDecoration(color: c.bgSubtle, shape: BoxShape.circle),
                child: Icon(icon, size: 20, color: c.iconSecondary),
              ),
              const SizedBox(width: Space.md),
              Expanded(child: Text(title, style: AppText.labelLarge.copyWith(color: c.textPrimary))),
              if (badge != null) ...[
                const SizedBox(width: Space.sm),
                StatusBadge(label: badge.label, tone: badge.tone, dot: false),
              ],
            ],
          ),
          Text(text, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
          ...children,
        ],
      ),
    );
  }
}

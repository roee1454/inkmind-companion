import 'package:material_ui/material_ui.dart';

import '../../../core/auth/session.dart';
import '../../../theme/app_theme.dart';

/// Who the invitation is for, shown above the invite form.
class InviteCard extends StatelessWidget {
  const InviteCard({super.key, required this.name, required this.email, required this.role});

  final String name;
  final String email;
  final StaffRole role;

  static String roleLabel(StaffRole role) => switch (role) {
    StaffRole.owner => 'בעלים',
    StaffRole.admin => 'מנהל',
    StaffRole.staff => 'צוות',
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Space.lg),
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: Radii.circular(Radii.lg),
        border: Border.all(color: c.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Space.xs,
        children: [
          Text('ההזמנה עבור', style: AppText.labelSmall.copyWith(color: c.textTertiary)),
          Text(name, style: AppText.titleSmall.copyWith(color: c.textPrimary)),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text(email, style: AppText.bodyMedium.copyWith(color: c.textSecondary)),
            ),
          ),
          Text('תפקיד: ${roleLabel(role)}', style: AppText.bodySmall.copyWith(color: c.textSecondary)),
        ],
      ),
    );
  }
}

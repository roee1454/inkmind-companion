import 'package:material_ui/material_ui.dart';

import '../../../core/auth/session.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';

/// What the invitation says, under the greeting: the address it was sent to and the role it gives.
class InviteCard extends StatelessWidget {
  const InviteCard({super.key, required this.email, required this.role});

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
      padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.xs),
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: Radii.circular(Radii.lg),
        border: Border.all(color: c.borderDefault),
      ),
      child: Column(
        children: [
          KeyValueRow(
            label: 'אימייל',
            valueWidget: Text(
              email,
              textDirection: TextDirection.ltr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.bodyMedium.copyWith(color: c.textPrimary),
            ),
          ),
          Divider(height: Strokes.thin, thickness: Strokes.thin, color: c.borderDefault),
          KeyValueRow(label: 'תפקיד', value: roleLabel(role)),
        ],
      ),
    );
  }
}

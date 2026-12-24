import 'package:material_ui/material_ui.dart';

import '../../../ui/ui.dart';
import '../data/team_models.dart';
import '../logic/team_format.dart';

/// The role of a member on a computer: a field with the roles in a menu under it, each with what it may do. A phone picks
/// from a sheet.
class RoleField extends StatelessWidget {
  const RoleField({super.key, required this.value, required this.roles, required this.onChanged, this.label, this.busy = false});

  /// Null where the field's name already stands beside it.
  final String? label;
  final StaffRole value;
  final List<StaffRole> roles;

  /// Null while the role may not be changed.
  final ValueChanged<StaffRole>? onChanged;

  /// The choice is being saved.
  final bool busy;

  /// A short field still opens a menu with room for the words.
  static const double _menuMinWidth = 300;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => AppMenuButton(
      width: box.maxWidth < _menuMinWidth ? _menuMinWidth : box.maxWidth,
      entries: [
        for (final r in roles)
          AppMenuEntry(
            label: roleLabel(r),
            detail: roleHint(r),
            checked: r == value,
            onSelected: () {
              if (r != value) onChanged?.call(r);
            },
          ),
      ],
      builder: (context, toggle) => AppSelectField(
        label: label,
        semanticLabel: 'תפקיד, ${roleLabel(value)}',
        value: roleLabel(value),
        enabled: onChanged != null && !busy,
        busy: busy,
        onTap: toggle,
      ),
    ),
  );
}

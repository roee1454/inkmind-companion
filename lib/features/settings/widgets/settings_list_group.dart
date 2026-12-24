import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import 'settings_frame.dart' show SettingsNavRow;

/// Rows of the settings list on a computer under a small heading, with a hairline between them; the open row's tint takes
/// the place of the lines around it.
class SettingsListGroup extends StatelessWidget {
  const SettingsListGroup({super.key, this.title, required this.rows, this.footer});

  final String? title;
  final List<SettingsNavRow> rows;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    const side = EdgeInsets.symmetric(horizontal: DeskSizes.edge);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(DeskSizes.edge, Space.md, DeskSizes.edge, Space.xs),
            child: Semantics(
              header: true,
              child: Text(title!, style: AppText.titleSmall.copyWith(fontSize: 14, height: 20 / 14, color: c.textSecondary)),
            ),
          ),
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) Container(height: 1, margin: side, color: row.selected || rows[i - 1].selected ? Colors.transparent : c.borderHair),
          row,
        ],
        if (footer != null) Padding(padding: side.copyWith(top: Space.sm), child: Text(footer!, style: AppText.bodySmall.copyWith(color: c.textTertiary))),
      ],
    );
  }
}

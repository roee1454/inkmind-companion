import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../chats/logic/chat_format.dart' show initialsOf;
import '../../settings/widgets/settings_frame.dart' show settingsPanel;
import '../data/waitlist_models.dart';
import '../logic/waitlist_format.dart';

/// The people who wait for one day: the day as a heading, then a row each, first in line first. A row is a name and
/// one line (the hours and the artist); the rest is in the entry it opens.
class WaitlistDaySection extends StatelessWidget {
  const WaitlistDaySection({
    super.key,
    required this.group,
    required this.now,
    required this.onOpen,
    required this.menuOf,
    this.selectedId,
  });

  final WaitlistDayGroup group;
  final DateTime now;
  final ValueChanged<WaitlistEntry> onOpen;

  /// The right-click menu of a row, on a computer.
  final List<AppMenuEntry> Function(WaitlistEntry entry) menuOf;

  /// The entry open beside the list, on a computer.
  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final entries = group.entries;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.xs, Space.md, Space.xs, Space.sm),
          child: Row(
            children: [
              Expanded(
                child: Text(waitlistDayTitle(group.day, now), style: AppText.labelMedium.copyWith(color: c.textSecondary)),
              ),
              // How long the line is, where there is a line.
              if (entries.length > 1) Text('${entries.length}', style: AppText.labelMedium.copyWith(color: c.textTertiary)),
            ],
          ),
        ),
        Container(
          decoration: settingsPanel(context),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (i, e) in entries.indexed)
                AppContextMenu(
                  entries: menuOf(e),
                  child: AppListRow(
                    key: ValueKey(e.id),
                    title: e.customerName ?? 'לקוח ללא שם',
                    subtitle: waitlistLine(e),
                    leading: AppAvatar(initials: e.customerName == null ? null : initialsOf(e.customerName!), colorKey: e.customerId),
                    trailing: e.offered ? const StatusBadge(label: 'הוצע מקום', tone: StatusTone.warning) : null,
                    // Beside the open entry a row selects; the arrow is for the phone, where it opens a sheet.
                    showChevron: !AppMotion.isWide(context),
                    showDivider: i < entries.length - 1,
                    selected: e.id == selectedId,
                    onTap: () => onOpen(e),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

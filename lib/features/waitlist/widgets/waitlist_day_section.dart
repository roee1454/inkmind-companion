import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../chats/logic/chat_format.dart' show initialsOf;
import '../../customers/widgets/blacklist_widgets.dart' show CustomerAvatar;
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
    this.from = 0,
    this.to,
  });

  final WaitlistDayGroup group;

  /// The part of the day's line shown, from [from] up to [to]: on a computer a day may go on in the next page, and the
  /// heading is said again there. All of it by default.
  final int from;
  final int? to;
  final DateTime now;
  final ValueChanged<WaitlistEntry> onOpen;

  /// The right-click menu of a row, on a computer.
  final List<AppMenuEntry> Function(WaitlistEntry entry) menuOf;

  /// The entry open beside the list, on a computer.
  final String? selectedId;

  /// The heights a page on a computer is cut by ([PagedList.table]): the heading with the frame of the panel under it,
  /// and a row. The hairline between two rows is one more.
  static const double headingExtent = Space.md + _headingLine + Space.sm + 2;
  static const double rowExtent = 60;
  static const double _headingLine = 20;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final entries = group.entries.sublist(from, to);
    final inLine = group.entries.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.xs, Space.md, Space.xs, Space.sm),
          child: SizedBox(
            height: _headingLine,
            child: Row(
              children: [
                Expanded(
                  child: Text(waitlistDayTitle(group.day, now), maxLines: 1, style: AppText.labelMedium.copyWith(color: c.textSecondary)),
                ),
                // How long the line is, where there is a line.
                if (inLine > 1) Text('$inLine', style: AppText.labelMedium.copyWith(color: c.textTertiary)),
              ],
            ),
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
                    leading: CustomerAvatar(customerId: e.customerId, initials: e.customerName == null ? null : initialsOf(e.customerName!)),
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

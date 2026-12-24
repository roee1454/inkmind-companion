import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../chats/logic/chat_format.dart' show initialsOf;
import '../../customers/state/customers_state.dart' show blacklistOfProvider;
import '../../customers/widgets/blacklist_widgets.dart' show BlacklistBadge, CustomerAvatar;
import '../../settings/widgets/settings_frame.dart' show settingsPanel;
import '../data/waitlist_models.dart';
import '../logic/waitlist_format.dart';

/// The people who wait for one day: the day as a heading, then a row each, first in line first. A row is a name and
/// one line (the hours and the artist); the rest is in the entry it opens. On a phone each day has a panel of its own; on a
/// computer all the days stand on the list's one card.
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

  /// The heights a page on a computer is cut by ([PagedList.table]): the heading, a row, and the hairline between two rows.
  static const double headingExtent = 36;
  static const double rowExtent = 54;
  static const double lineExtent = 1;

  @override
  Widget build(BuildContext context) => context.onCard ? _desk(context) : _phone(context);

  Widget _heading(BuildContext context) {
    final c = context.colors;
    final inLine = group.entries.length;
    return Row(
      children: [
        Expanded(
          child: Text(waitlistDayTitle(group.day, now), maxLines: 1, style: context.onPhone ? AppText.titleSmall.copyWith(color: c.textBrand) : AppText.labelMedium.copyWith(color: c.textSecondary)),
        ),
        // How long the line is, where there is a line.
        if (inLine > 1) Text('$inLine', style: AppText.labelMedium.copyWith(color: c.textTertiary)),
      ],
    );
  }

  Widget _desk(BuildContext context) {
    final entries = group.entries.sublist(from, to);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: headingExtent,
          padding: const EdgeInsets.fromLTRB(DeskSizes.edge, 0, DeskSizes.edge, 6),
          alignment: AlignmentDirectional.bottomStart,
          child: Semantics(header: true, child: _heading(context)),
        ),
        for (final (i, e) in entries.indexed)
          AppContextMenu(
            key: ValueKey(e.id),
            entries: menuOf(e),
            child: _DeskRow(entry: e, selected: e.id == selectedId, showDivider: i < entries.length - 1, onTap: () => onOpen(e)),
          ),
      ],
    );
  }

  Widget _phone(BuildContext context) {
    final entries = group.entries.sublist(from, to);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: context.onPhone ? const EdgeInsets.only(top: Space.lg, bottom: Space.xs) : const EdgeInsets.fromLTRB(Space.xs, Space.md, Space.xs, Space.sm),
          child: SizedBox(height: context.onPhone ? 28 : 20, child: _heading(context)),
        ),
        Container(
          decoration: settingsPanel(context),
          clipBehavior: Clip.antiAlias,
          child: FlushRows(child: Column(
            children: [
              for (final (i, e) in entries.indexed)
                AppListRow(
                  key: ValueKey(e.id),
                  title: e.customerName ?? 'לקוח ללא שם',
                  subtitle: waitlistLine(e),
                  leading: CustomerAvatar(customerId: e.customerId, initials: e.customerName == null ? null : initialsOf(e.customerName!)),
                  trailing: e.offered ? const StatusBadge(label: 'הוצע מקום', tone: StatusTone.warning) : null,
                  showChevron: true,
                  showDivider: i < entries.length - 1,
                  onTap: () => onOpen(e),
                ),
            ],
          )),
        ),
      ],
    );
  }
}

/// A person in the list's card. The black avatar of a blacklisted customer is said in a word too.
class _DeskRow extends ConsumerWidget {
  const _DeskRow({required this.entry, required this.selected, required this.showDivider, required this.onTap});

  final WaitlistEntry entry;
  final bool selected;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = entry;
    return AppListRow(
      title: e.customerName ?? 'לקוח ללא שם',
      titleTrailing: ref.watch(blacklistOfProvider(e.customerId)) == null ? null : const BlacklistBadge(),
      subtitle: waitlistLine(e),
      leading: CustomerAvatar(customerId: e.customerId, initials: e.customerName == null ? null : initialsOf(e.customerName!)),
      trailing: e.offered ? const StatusBadge(label: 'הוצע מקום', tone: StatusTone.warning, dot: false) : null,
      deskHeight: WaitlistDaySection.rowExtent,
      showDivider: showDivider,
      selected: selected,
      onTap: onTap,
    );
  }
}

/// The list on a computer while it loads: days, and people under them.
class WaitlistListSkeleton extends StatelessWidget {
  const WaitlistListSkeleton({super.key});

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    physics: const NeverScrollableScrollPhysics(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final people in const [3, 2, 2]) ...[
          Container(
            height: WaitlistDaySection.headingExtent,
            padding: const EdgeInsets.fromLTRB(DeskSizes.edge, 0, DeskSizes.edge, 9),
            alignment: AlignmentDirectional.bottomStart,
            child: const AppSkeleton.line(width: 110),
          ),
          for (var i = 0; i < people; i++)
            const SizedBox(height: WaitlistDaySection.rowExtent + WaitlistDaySection.lineExtent, child: ListRowSkeleton()),
        ],
      ],
    ),
  );
}

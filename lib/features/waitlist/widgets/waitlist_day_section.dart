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
import 'waitlist_touch.dart';

/// The people who wait for one day: the day as a heading, then a row each, first in line first. A row is a name and
/// one line (the hours and the artist); the rest is in the entry it opens. On a phone each day has a panel of its own; on a
/// computer all the days stand on the list's one card.
class WaitlistDaySection extends StatelessWidget {
  const WaitlistDaySection({
    super.key,
    required this.group,
    required this.now,
    required this.onOpen,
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
            entries: WaitlistActions(context, e, open: () => onOpen(e)).menu,
            child: _DeskRow(entry: e, selected: e.id == selectedId, showDivider: i < entries.length - 1, onTap: () => onOpen(e)),
          ),
      ],
    );
  }

  /// On a phone the rows stand on the page itself, so a pulled one reaches both edges of the screen. In a wider window
  /// they are inside the day's panel.
  Widget _touch(BuildContext context, WaitlistEntry e, Widget row) {
    final actions = WaitlistActions(context, e, open: () => onOpen(e));
    return AppTouchRow(
      key: ValueKey(e.id),
      left: actions.left,
      right: actions.right,
      menu: () => actions.menu,
      gutter: context.onPhone ? Space.lg : 0,
      radius: 18,
      child: row,
    );
  }

  Widget _phone(BuildContext context) {
    final entries = group.entries.sublist(from, to);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: Space.lg, bottom: Space.xs),
          child: SizedBox(height: 28, child: _heading(context)),
        ),
        Container(
          decoration: settingsPanel(context),
          clipBehavior: context.onPhone ? Clip.none : Clip.antiAlias,
          child: FlushRows(child: Column(
            children: [
              for (final (i, e) in entries.indexed)
                _touch(
                  context,
                  e,
                  AppListRow(
                    title: waitlistName(e),
                    subtitle: waitlistLine(e),
                    leading: CustomerAvatar(customerId: e.customerId, initials: e.customerName == null ? null : initialsOf(e.customerName!)),
                    trailing: e.offered ? const StatusBadge(label: 'הוצע מקום', tone: StatusTone.warning) : null,
                    showChevron: true,
                    showDivider: i < entries.length - 1,
                    onTap: () => onOpen(e),
                  ),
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
      title: waitlistName(e),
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

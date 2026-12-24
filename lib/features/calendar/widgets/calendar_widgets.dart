import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../customers/state/customers_state.dart' show blacklistOfProvider;
import '../../customers/widgets/blacklist_widgets.dart' show BlacklistBadge;
import '../data/calendar_models.dart';
import '../../projects/state/projects_state.dart' show projectTitlesProvider;
import '../logic/calendar_filter.dart';
import '../logic/calendar_format.dart';

Color _dot(AppColors c, ApptStatus s) => switch (s) {
  ApptStatus.confirmed => c.actionSecondary,
  ApptStatus.pending => c.textWarning,
  _ => c.borderStrong,
};

/// Previous / next. In right-to-left the "previous" chevron points right.
class CalNavButton extends StatelessWidget {
  const CalNavButton({super.key, required this.icon, required this.label, required this.onTap});
  final AppGlyph icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppIconButton(icon: icon, onPressed: onTap, semanticLabel: label);
}

/// Seven days of a week, Sunday first (rightmost in RTL), with a dot per open appointment and "סגור" on closures and Saturdays.
class CalDayStrip extends StatelessWidget {
  const CalDayStrip({super.key, required this.data, required this.weekOf, required this.selected, required this.today, this.staffId, this.onSelect});
  final CalendarData data;
  final DateTime weekOf;
  final DateTime selected;
  final DateTime today;
  final String? staffId;
  final ValueChanged<DateTime>? onSelect;

  @override
  Widget build(BuildContext context) {
    final start = weekStart(weekOf);
    return Row(children: [for (var i = 0; i < 7; i++) Expanded(child: _cell(context, addDays(start, i)))]);
  }

  Widget _cell(BuildContext context, DateTime d) {
    final c = context.colors;
    final isSel = sameDay(d, selected);
    final isToday = sameDay(d, today);
    final closed = data.isClosed(d);
    final list = data.appointmentsOn(d, staffId: staffId).where((a) => a.isOpen).toList();
    return Semantics(
      button: true,
      selected: isSel,
      label: '${longDate(d)}${closed ? ', סגור' : ''}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onSelect == null ? null : () => onSelect!(d),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(weekdayLetter(d), style: context.meta.copyWith(color: c.textTertiary)),
          const SizedBox(height: Space.xs),
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSel ? c.actionPrimary : null,
              shape: BoxShape.circle,
              border: !isSel && isToday ? Border.all(color: c.borderFocus, width: 2) : null,
            ),
            child: Text('${d.day}', style: AppText.labelLarge.copyWith(color: isSel ? c.textOnPrimary : closed ? c.textTertiary : c.textPrimary)),
          ),
          const SizedBox(height: Space.xs),
          SizedBox(
            height: 12,
            child: closed
                ? Text('סגור', style: context.meta.copyWith(color: c.textTertiary, fontSize: 10, height: 1.2))
                : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    for (final a in list.take(3))
                      Container(width: 5, height: 5, margin: const EdgeInsets.symmetric(horizontal: 1.5), decoration: BoxDecoration(color: _dot(c, a.status), shape: BoxShape.circle)),
                  ]),
          ),
        ]),
      ),
    );
  }
}

/// What [filters] ask for, in a few words: "ממתין · עד ₪500 · פרויקט אחד".
String filterSummary(CalendarFilters filters, {String? artist}) => [
  ?artist,
  for (final s in ApptStatus.values) if (filters.statuses.contains(s)) s.label,
  for (final b in PriceBand.values) if (filters.prices.contains(b)) b.label,
  if (filters.projectIds.isNotEmpty) filters.projectIds.length == 1 ? 'פרויקט אחד' : '${filters.projectIds.length} פרויקטים',
].join(' · ');

/// One line under the header while filters are on: what is filtered, tap to change, and a clear button.
class CalFilterSummary extends StatelessWidget {
  const CalFilterSummary({super.key, required this.filters, required this.artist, required this.onClear, required this.onOpen});
  final CalendarFilters filters;

  /// First name of the chosen artist; null = all.
  final String? artist;
  final VoidCallback onClear;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsetsDirectional.only(start: Space.md, end: Space.xs),
      decoration: BoxDecoration(color: c.bgAccentSubtle, borderRadius: Radii.circular(Radii.md)),
      child: Row(children: [
        AppGlyphIcon(AppIcons.filter, size: 18, color: c.textBrand),
        const SizedBox(width: Space.sm),
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onOpen,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.md),
              child: Text(filterSummary(filters, artist: artist), maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.labelMedium.copyWith(color: c.textBrand)),
            ),
          ),
        ),
        AppIconButton(icon: AppIcons.close, onPressed: onClear, semanticLabel: 'ניקוי הסינון'),
      ]),
    );
  }
}

/// Appointment row: the appointment card plus small flags underneath.
class CalApptTile extends ConsumerWidget {
  const CalApptTile(this.appt, {super.key, this.onTap});
  final Appointment appt;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = appt;
    final line = a.projectLine(ref.watch(projectTitlesProvider)[a.projectId]);
    final blacklisted = ref.watch(blacklistOfProvider(a.customerId)) != null;
    final flags = [
      if (blacklisted) const BlacklistBadge(),
      if (a.isException) const StatusBadge(label: 'חריגה: מחוץ לשעות', tone: StatusTone.warning, dot: false),
      if (a.sync == GoogleSync.pushFailed) const StatusBadge(label: 'סנכרון גוגל נכשל', tone: StatusTone.danger, dot: false),
      if (a.sync == GoogleSync.pending) const StatusBadge(label: 'ממתין לסנכרון', dot: false),
      if (a.status == ApptStatus.pending && a.deposit != null && !a.hasDeposit) const StatusBadge(label: 'מקדמה ממתינה', tone: StatusTone.warning, dot: false),
      if (a.status == ApptStatus.pending && a.fromBot) const StatusBadge(label: 'הוחזק על ידי הבוט', tone: StatusTone.info, dot: false),
    ];
    final amount = a.status == ApptStatus.completed && (a.finalPrice ?? 0) > 0 ? a.finalPrice : a.deposit;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      AppointmentCard(
        time: a.plainRange,
        clientName: a.clientName,
        service: line ?? a.service,
        status: a.status.cardStatus,
        statusLabel: a.status.label,
        deposit: amount,
        initials: a.initials,
        colorKey: a.customerId,
        blackened: blacklisted,
        flags: context.onPhone ? flags : const [],
        onTap: onTap,
      ),
      if (flags.isNotEmpty && !context.onPhone) Padding(padding: const EdgeInsets.only(top: Space.sm, left: Space.xs, right: Space.xs), child: Wrap(spacing: Space.sm, runSpacing: Space.xs, children: flags)),
    ]);
  }
}

/// A time block, drawn as the closure event, with a warning when appointments sit inside it.
class CalBlockTile extends StatelessWidget {
  const CalBlockTile(this.block, {super.key, this.onTap});
  final TimeBlock block;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      EventBlock(title: block.reason, time: block.plainRange, status: EventStatus.closure, subtitle: context.onPhone ? block.staffName : 'חסימת זמן · ${block.staffName ?? ''}', onTap: onTap),
      if (block.conflicts > 0)
        Padding(
          padding: const EdgeInsets.only(top: Space.sm, left: Space.xs, right: Space.xs),
          child: Row(children: [
            AppGlyphIcon(AppIcons.alertCircle, size: 16, color: c.textWarning),
            const SizedBox(width: Space.xs),
            Expanded(child: Text(block.conflicts == 1 ? 'תור אחד נמצא בתוך החסימה' : '${block.conflicts} תורים נמצאים בתוך החסימה', style: (context.onPhone ? AppText.meta : AppText.caption).copyWith(color: c.textWarning))),
          ]),
        ),
    ]);
  }
}

/// One line of a compact list (week view, month's selected day).
class CalCompactTile extends ConsumerWidget {
  const CalCompactTile(this.appt, {super.key, this.onTap});
  final Appointment appt;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) => EventBlock(
    title: appt.forWhom,
    subtitle: appt.projectLine(ref.watch(projectTitlesProvider)[appt.projectId]),
    time: appt.plainRange,
    status: appt.status.eventStatus,
    statusLabel: appt.status.label,
    warning: ref.watch(blacklistOfProvider(appt.customerId)) != null,
    onTap: onTap,
  );
}

/// A free-time hint between two entries of the agenda.
class CalGapLabel extends StatelessWidget {
  const CalGapLabel(this.from, this.to, {super.key});
  final int from, to;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.xs),
      child: Row(children: [
        Expanded(child: Container(height: 1, color: c.borderDefault)),
        Flexible(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.md),
            child: Text(context.onPhone ? 'פנוי ${duration(to - from)}' : 'פנוי ${duration(to - from)} · ${ltrRange('${minutesToHhmm(from)}–${minutesToHhmm(to)}')}', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.meta.copyWith(color: c.textTertiary)),
          ),
        ),
        Expanded(child: Container(height: 1, color: c.borderDefault)),
      ]),
    );
  }
}

/// Month grid: Sunday first, one dot per open appointment (max three).
class CalMonthGrid extends StatelessWidget {
  const CalMonthGrid({super.key, required this.data, required this.month, required this.selected, required this.today, this.staffId, this.onSelect});
  final CalendarData data;
  final DateTime month;
  final DateTime selected;
  final DateTime today;
  final String? staffId;
  final ValueChanged<DateTime>? onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final lead = DateTime(month.year, month.month).weekday % 7;
    final days = DateTime(month.year, month.month + 1, 0).day;
    final rows = ((lead + days) / 7).ceil();
    return Container(
      padding: context.onPhone ? EdgeInsets.zero : const EdgeInsets.all(Space.md),
      decoration: context.onPhone ? null : BoxDecoration(color: c.bgSurface, border: Border.all(color: c.borderDefault), borderRadius: Radii.circular(Radii.lg)),
      child: Column(children: [
        Row(children: [for (var i = 0; i < 7; i++) Expanded(child: Center(child: Text(calWeekdayLetters[i], style: context.meta.copyWith(color: c.textTertiary))))]),
        const SizedBox(height: Space.xs),
        for (var r = 0; r < rows; r++) Row(children: [for (var i = 0; i < 7; i++) Expanded(child: _cell(context, r * 7 + i - lead + 1, days))]),
      ]),
    );
  }

  Widget _cell(BuildContext context, int n, int days) {
    if (n < 1 || n > days) return const SizedBox(height: 52);
    final c = context.colors;
    final d = DateTime(month.year, month.month, n);
    final isSel = sameDay(d, selected);
    final closed = data.isClosed(d);
    final list = data.appointmentsOn(d, staffId: staffId).where((a) => a.status != ApptStatus.cancelled).toList();
    return Semantics(
      button: true,
      selected: isSel,
      label: '${longDate(d)}${closed ? ', סגור' : ''}${list.isEmpty ? '' : ', ${list.length} תורים'}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onSelect == null ? null : () => onSelect!(d),
        child: Container(
          height: 52,
          margin: const EdgeInsets.all(1.5),
          decoration: BoxDecoration(
            color: isSel ? c.actionPrimary : closed && !context.onPhone ? c.bgSubtle : null,
            borderRadius: Radii.circular(Radii.sm),
            border: !isSel && sameDay(d, today) ? Border.all(color: c.borderFocus, width: 2) : null,
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('$n', style: AppText.labelMedium.copyWith(color: isSel ? c.textOnPrimary : closed ? c.textTertiary : c.textPrimary)),
            const SizedBox(height: 3),
            SizedBox(
              height: 6,
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (final a in list.take(3))
                  Container(width: 5, height: 5, margin: const EdgeInsets.symmetric(horizontal: 1), decoration: BoxDecoration(color: isSel ? c.textOnPrimary : _dot(c, a.status), shape: BoxShape.circle)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Dot legend under the month grid.
class CalLegend extends StatelessWidget {
  const CalLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget item(Widget mark, String label) => Row(mainAxisSize: MainAxisSize.min, children: [mark, const SizedBox(width: 6), Text(label, style: context.meta.copyWith(color: c.textSecondary))]);
    Widget dot(Color color) => Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
    return Wrap(spacing: Space.lg, runSpacing: Space.xs, children: [
      item(dot(c.actionSecondary), 'אושר'),
      item(dot(c.textWarning), 'ממתין לאישור'),
      item(dot(c.borderStrong), 'הושלם'),
      item(Container(width: 8, height: 8, decoration: BoxDecoration(color: c.bgSubtle, border: Border.all(color: c.borderStrong), borderRadius: Radii.circular(2))), 'סגור'),
    ]);
  }
}

/// Bordered card holding key/value rows with hairlines between them.
class CalKeyValueCard extends StatelessWidget {
  const CalKeyValueCard({super.key, required this.rows, this.tile = false});
  final List<Widget> rows;

  /// On a computer the rows stand straight on the dialog, or on a pale tile of their own.
  final bool tile;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (context.onDesk) {
      return Container(
        padding: tile ? const EdgeInsets.symmetric(horizontal: 14, vertical: Space.xs) : EdgeInsets.zero,
        decoration: tile ? BoxDecoration(color: context.inset, borderRadius: Radii.circular(Radii.inner)) : null,
        child: Column(children: [
          for (final (i, row) in rows.indexed) ...[SizedBox(height: 37, child: row), if (i != rows.length - 1) Container(height: 1, color: c.borderHair)],
        ]),
      );
    }
    return Container(
      padding: EdgeInsets.symmetric(horizontal: context.groupInset),
      decoration: groupFrame(context),
      child: Column(children: [
        for (var i = 0; i < rows.length; i++) ...[rows[i], if (i != rows.length - 1) Container(height: 1, color: c.borderDefault)],
      ]),
    );
  }
}

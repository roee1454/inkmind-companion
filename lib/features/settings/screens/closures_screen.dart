import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/routing/back_navigation.dart' show moreBack;
import '../../../core/routing/route_guard.dart' show Paths;
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/settings_models.dart';
import '../logic/closures_logic.dart';
import '../../team/logic/team_format.dart' show dayName, fullDate;
import '../logic/settings_format.dart';
import '../sheets/closure_sheets.dart';
import '../state/settings_state.dart';
import '../widgets/settings_frame.dart';

/// The days the studio is closed: one-off days, days that come back every year, and the Jewish holidays. Clients cannot book
/// an appointment on these days.
class ClosuresScreen extends ConsumerWidget {
  const ClosuresScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(settingsViewerProvider).isAdmin;
    return SettingsPageFrame(
      title: 'ימי סגירה',
      // On a computer the days are a table across the page.
      maxWidth: AppMotion.isWide(context) ? double.infinity : 720,
      // A page of the navigation, like the others: no back button; the system back goes to the landing page.
      showBack: moreBack(context) != null,
      backTo: Paths.landing,
      actions: [
        if (admin) ...[
          AppIconButton(
            icon: AppIcons.calendar,
            semanticLabel: 'הוספת חגים',
            onPressed: () => showHolidaysSheet(context),
          ),
          AppIconButton(
            icon: AppIcons.plus,
            semanticLabel: 'הוספת יום סגירה',
            onPressed: () => showClosureSheet(context),
          ),
        ],
      ],
      body: SectionView<List<Closure>>(
        value: ref.watch(closuresProvider),
        onRetry: ref.read(closuresProvider.notifier).retry,
        errorTitle: 'לא הצלחנו לטעון את ימי הסגירה',
        skeleton: ListView(
          physics: const NeverScrollableScrollPhysics(),
          children: [for (var i = 0; i < 6; i++) const ListRowSkeleton()],
        ),
        builder: (context, closures) => ClosuresList(
          closures: closures,
          canEdit: admin,
          onRefresh: ref.read(closuresProvider.notifier).refresh,
          onOpen: (c) => showClosureSheet(context, closure: c),
          onOpenHoliday: (h) => showHolidayClosureSheet(context, h),
          onAdd: () => showClosureSheet(context),
          onAddHolidays: () => showHolidaysSheet(context),
        ),
      ),
    );
  }
}

/// The list without any loading of its own (the same widget fills the tests and the catalog).
class ClosuresList extends StatelessWidget {
  const ClosuresList({
    super.key,
    required this.closures,
    required this.canEdit,
    this.onOpen,
    this.onOpenHoliday,
    this.onAdd,
    this.onAddHolidays,
    this.onRefresh,
    this.today,
  });

  final List<Closure> closures;
  final bool canEdit;
  final ValueChanged<Closure>? onOpen;
  final ValueChanged<HolidayClosure>? onOpenHoliday;
  final VoidCallback? onAdd;
  final VoidCallback? onAddHolidays;
  final Future<void> Function()? onRefresh;

  /// For tests; the clock otherwise.
  final DateTime? today;

  @override
  Widget build(BuildContext context) {
    if (closures.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppEmptyState(
                icon: AppIcons.closures,
                title: 'לא הוגדרו ימי סגירה',
                description: canEdit
                    ? 'הוסיפו חגים וימים שהסטודיו סגור, כדי שלא ייקבעו בהם תורים.'
                    : 'כשהבעלים או המנהלים יוסיפו ימי סגירה, הם יופיעו כאן.',
                actionLabel: canEdit ? 'הוספת יום סגירה' : null,
                onAction: onAdd,
              ),
              if (canEdit)
                AppButton(
                  label: 'הוספת חגים',
                  style: AppButtonStyle.tertiary,
                  size: AppButtonSize.small,
                  onPressed: onAddHolidays,
                ),
            ],
          ),
        ),
      );
    }
    final now = today ?? DateTime.now();
    final parts = splitClosures(closures, now);
    final holidays = holidayClosures(closures, now);
    // Days and holidays in one list, by the day they come next.
    final upcoming = <(DateTime, Widget Function(bool))>[
      for (final (c, next) in parts.upcoming)
        (
          next,
          (divider) => ClosureRow(
            closure: c,
            next: next,
            showDivider: divider,
            onTap: canEdit && onOpen != null ? () => onOpen!(c) : null,
          ),
        ),
      for (final h in holidays)
        (
          h.next,
          (divider) => HolidayClosureRow(
            holiday: h,
            showDivider: divider,
            onTap: canEdit && onOpenHoliday != null
                ? () => onOpenHoliday!(h)
                : null,
          ),
        ),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    if (AppMotion.isWide(context)) {
      final table = _ClosureTable(
        upcoming: [
          for (final (c, next) in parts.upcoming) _ClosureLine(name: _name(c.reason), day: next, days: 1, kind: c.isRecurring ? 'כל שנה' : 'פעם אחת', onTap: canEdit && onOpen != null ? () => onOpen!(c) : null),
          for (final h in holidays) _ClosureLine(name: h.name, day: h.next, days: h.days, kind: 'חג, כל שנה', onTap: canEdit && onOpenHoliday != null ? () => onOpenHoliday!(h) : null),
        ]..sort((a, b) => a.day.compareTo(b.day)),
        past: [
          for (final c in parts.past) _ClosureLine(name: _name(c.reason), day: c.day, days: 1, kind: c.isRecurring ? 'כל שנה' : 'פעם אחת', onTap: canEdit && onOpen != null ? () => onOpen!(c) : null),
        ],
        today: DateTime(now.year, now.month, now.day),
      );
      return onRefresh == null ? table : AppRefresh(onRefresh: onRefresh!, child: table);
    }
    final list = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: Space.xxl),
      children: [
        if (upcoming.isNotEmpty) ...[
          _Heading('קרובים · ${upcoming.length}'),
          for (var i = 0; i < upcoming.length; i++)
            upcoming[i].$2(i < upcoming.length - 1),
        ],
        if (parts.past.isNotEmpty) ...[
          _Heading('בעבר · ${parts.past.length}'),
          for (var i = 0; i < parts.past.length; i++)
            ClosureRow(
              closure: parts.past[i],
              next: parts.past[i].day,
              showDivider: i < parts.past.length - 1,
              onTap: canEdit && onOpen != null
                  ? () => onOpen!(parts.past[i])
                  : null,
            ),
        ],
      ],
    );
    return onRefresh == null
        ? list
        : AppRefresh(onRefresh: onRefresh!, child: list);
  }
}

String _name(String? reason) {
  final r = (reason ?? '').trim();
  return r.isEmpty ? 'סגור' : r;
}

/// One line of the computer's table: a closed day or a holiday.
class _ClosureLine {
  const _ClosureLine({required this.name, required this.day, required this.days, required this.kind, this.onTap});
  final String name;
  final DateTime day;
  final int days;
  final String kind;
  final VoidCallback? onTap;
}

/// The closed days on a computer: a table of what is coming (soonest first) and one of what has passed, each line with
/// the day's name, its weekday and date, how far off it is, how long it lasts and whether it comes back every year. A
/// click (or a right click, "עריכה") opens it for editing, as the row does on a phone.
class _ClosureTable extends StatelessWidget {
  const _ClosureTable({required this.upcoming, required this.past, required this.today});
  final List<_ClosureLine> upcoming;
  final List<_ClosureLine> past;
  final DateTime today;

  static const _columns = [
    AppTableColumn('סגירה', flex: 4),
    AppTableColumn('יום', flex: 2),
    AppTableColumn('תאריך', flex: 3),
    AppTableColumn('מתי', flex: 2),
    AppTableColumn('משך', flex: 2),
    AppTableColumn('חזרה', flex: 2),
  ];

  String _when(DateTime d) {
    final n = DateTime(d.year, d.month, d.day).difference(today).inDays;
    if (n == 0) return 'היום';
    if (n == 1) return 'מחר';
    if (n == -1) return 'אתמול';
    return n > 0 ? 'בעוד $n ימים' : 'לפני ${-n} ימים';
  }

  AppTableRow _row(BuildContext context, _ClosureLine l, {required bool past}) {
    final c = context.colors;
    final ink = past ? c.textTertiary : c.textPrimary;
    final quiet = past ? c.textTertiary : c.textSecondary;
    // One line each, so every line of the table is as high as the pages count it ([AppTable.lineExtent]).
    Widget cell(String text, Color color) => Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodySmall.copyWith(color: color));
    return AppTableRow(
      onTap: l.onTap,
      semanticLabel: '${l.name}, ${closureDateLabel(l.day)}',
      menu: [if (l.onTap != null) AppMenuEntry(label: 'עריכה', icon: AppIcons.edit, onSelected: l.onTap!)],
      cells: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(color: c.bgSubtle, shape: BoxShape.circle),
              child: AppGlyphIcon(AppIcons.closures, size: 16, color: c.iconSecondary),
            ),
            const SizedBox(width: Space.md),
            Expanded(child: Text(l.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelMedium.copyWith(color: ink))),
          ],
        ),
        cell(dayName(l.day.weekday % 7), quiet),
        cell(fullDate(l.day), ink),
        cell(_when(l.day), quiet),
        cell(l.days == 1 ? 'יום אחד' : '${l.days} ימים', quiet),
        cell(l.kind, quiet),
      ],
    );
  }

  /// The name over a table with the space under it, the table's heading row and its frame.
  static double _opening(BuildContext context) => 20 + Space.sm + AppTable.headerExtent(context) + AppTable.frameExtent(context);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(bottom: Space.sm),
      child: Text(text, style: AppText.labelMedium.copyWith(color: c.textSecondary)),
    );
    // What is coming, then what has passed, as one run of lines cut into pages that fit the window. A page that opens in
    // the middle of a table carries that table's name and column names again.
    final coming = upcoming.length;
    return PagedList.table(
      count: coming + past.length,
      padding: const EdgeInsets.fromLTRB(Space.xl, Space.lg, Space.xl, Space.lg),
      extentOf: (i, first) => AppTable.lineExtent + (first ? _opening(context) : (i == coming ? Space.xl + _opening(context) : 0)),
      pageBuilder: (context, start, end) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (start < coming) ...[
            heading('קרובים · $coming'),
            AppTable(columns: _columns, rows: [for (final l in upcoming.sublist(start, end < coming ? end : coming)) _row(context, l, past: false)]),
          ],
          if (end > coming) ...[
            if (start < coming) const SizedBox(height: Space.xl),
            heading('בעבר · ${past.length}'),
            AppTable(columns: _columns, rows: [for (final l in past.sublist(start > coming ? start - coming : 0, end - coming)) _row(context, l, past: true)]),
          ],
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, Space.xs),
    child: SectionHeader(title: title),
  );
}

/// One closed day: what it is for, when it falls and whether it repeats or came from the holiday list.
class ClosureRow extends StatelessWidget {
  const ClosureRow({
    super.key,
    required this.closure,
    required this.next,
    this.onTap,
    this.showDivider = true,
  });

  final Closure closure;

  /// The day it applies next (for a recurring closure, this year's or next year's).
  final DateTime next;
  final VoidCallback? onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final reason = (closure.reason ?? '').trim();
    return AppListRow(
      title: reason.isEmpty ? 'סגור' : reason,
      // What kind of closure it is goes in words under the name, once, instead of a pill on every row.
      subtitle: closure.isRecurring
          ? '${closureDateLabel(next)} · חוזר מדי שנה'
          : closureDateLabel(next),
      showDivider: showDivider,
      onTap: onTap,
      leading: Container(
        width: Sizes.controlSm,
        height: Sizes.controlSm,
        decoration: BoxDecoration(color: c.bgSubtle, shape: BoxShape.circle),
        child: AppGlyphIcon(AppIcons.closures, size: 20, color: c.iconSecondary),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (onTap != null)
            AppGlyphIcon(AppIcons.forward, color: c.iconSecondary),
        ],
      ),
    );
  }
}

/// A holiday the studio is closed for every year, as one row.
class HolidayClosureRow extends StatelessWidget {
  const HolidayClosureRow({
    super.key,
    required this.holiday,
    this.onTap,
    this.showDivider = true,
  });

  final HolidayClosure holiday;
  final VoidCallback? onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppListRow(
      title: holiday.name,
      subtitle:
          '${closureDateLabel(holiday.next)}${holiday.days > 1 ? ' · ${holiday.days} ימים' : ''}',
      showDivider: showDivider,
      onTap: onTap,
      leading: Container(
        width: Sizes.controlSm,
        height: Sizes.controlSm,
        decoration: BoxDecoration(color: c.bgSubtle, shape: BoxShape.circle),
        child: AppGlyphIcon(AppIcons.closures, size: 20, color: c.iconSecondary),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (onTap != null)
            AppGlyphIcon(AppIcons.forward, color: c.iconSecondary),
        ],
      ),
    );
  }
}

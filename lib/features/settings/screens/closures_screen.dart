import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/routing/back_navigation.dart' show moreBack;
import '../../../core/routing/route_guard.dart' show Paths;
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/settings_models.dart';
import '../logic/closures_logic.dart';
import '../../team/logic/team_format.dart' show dayName;
import '../logic/settings_format.dart';
import '../sheets/closure_sheets.dart';
import '../state/settings_state.dart';
import '../widgets/closures_desk.dart';
import '../widgets/settings_frame.dart';

/// The days the studio is closed: one-off days, days that come back every year, and the Jewish holidays. Clients cannot book
/// an appointment on these days.
class ClosuresScreen extends ConsumerWidget {
  const ClosuresScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(settingsViewerProvider).isAdmin;
    final desk = context.onDesk;
    final closures = ref.watch(closuresProvider);
    // An empty page offers the two ways to begin itself, in its middle.
    final nothing = closures.hasValue && noClosures(closures.requireValue, DateTime.now());
    return SettingsPageFrame(
      title: 'ימי סגירה',
      // On a computer the days stand on cards across the page.
      maxWidth: desk ? double.infinity : 720,
      // A page of the navigation, like the others: no back button; the system back goes to the landing page.
      showBack: moreBack(context) != null,
      backTo: Paths.landing,
      actions: [
        if (admin && desk && !nothing) ...[
          AppButton(label: 'הוספת חגים', icon: AppIcons.calendar, style: AppButtonStyle.secondary, onPressed: () => showHolidaysSheet(context)),
          AppButton(label: 'הוספת יום סגירה', icon: AppIcons.plus, onPressed: () => showClosureSheet(context)),
        ],
        if (admin && !desk) ...[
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
      body: ClosuresFrame(
        whole: nothing || (closures.hasError && !closures.hasValue),
        child: SectionView<List<Closure>>(
          value: closures,
          onRetry: ref.read(closuresProvider.notifier).retry,
          errorTitle: 'לא הצלחנו לטעון את ימי הסגירה',
          skeleton: desk
              ? const ClosuresDeskSkeleton()
              : ListView(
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
    final now = today ?? DateTime.now();
    if (context.onDesk) return _desk(now);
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

  Widget _desk(DateTime now) {
    if (noClosures(closures, now)) {
      return Center(
        child: SingleChildScrollView(
          child: AppEmptyState(
            icon: AppIcons.closures,
            title: 'לא הוגדרו ימי סגירה',
            description: canEdit
                ? 'הוסיפו חגים וימים שהסטודיו סגור, כדי שלא ייקבעו בהם תורים.'
                : 'כשהבעלים או המנהלים יוסיפו ימי סגירה, הם יופיעו כאן.',
            primary: true,
            actionLabel: canEdit ? 'הוספת יום סגירה' : null,
            onAction: onAdd,
            secondLabel: 'הוספת חגים',
            onSecond: onAddHolidays,
          ),
        ),
      );
    }
    final lines = closureLines(closures, now);
    final page = ClosuresDesk(
      upcoming: lines.upcoming,
      past: lines.past,
      today: now,
      onOpen: canEdit
          ? (line) => switch (line) {
              ClosureLine(:final closure?) => onOpen?.call(closure),
              ClosureLine(:final holiday?) => onOpenHoliday?.call(holiday),
              _ => null,
            }
          : null,
    );
    return onRefresh == null ? page : AppRefresh(onRefresh: onRefresh!, child: page);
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

/// "יום חמישי", with the year when it is not this one. The day and the month stand beside it ([_DateMark]).
String _dayAndYear(DateTime d) => d.year == DateTime.now().year ? dayName(d.weekday % 7) : '${dayName(d.weekday % 7)}, ${d.year}';

/// The date at the start of a phone's row: the day over its month, so the list reads by date.
class _DateMark extends StatelessWidget {
  const _DateMark(this.day);

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      width: 52,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${day.day}', style: AppText.titleMedium.copyWith(color: c.textBrand, height: 1.1)),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(dayMonth(day).split(' ב').last, maxLines: 1, style: context.meta.copyWith(color: c.textSecondary)),
          ),
        ],
      ),
    );
  }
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
      subtitle: context.onPhone
          ? [_dayAndYear(next), if (closure.isRecurring) 'כל שנה'].join(' · ')
          : closure.isRecurring
          ? '${closureDateLabel(next)} · חוזר מדי שנה'
          : closureDateLabel(next),
      showDivider: showDivider,
      onTap: onTap,
      leading: context.onPhone
          ? _DateMark(next)
          : Container(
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
          '${context.onPhone ? _dayAndYear(holiday.next) : closureDateLabel(holiday.next)}${holiday.days > 1 ? ' · ${holiday.days} ימים' : ''}',
      showDivider: showDivider,
      onTap: onTap,
      leading: context.onPhone
          ? _DateMark(holiday.next)
          : Container(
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

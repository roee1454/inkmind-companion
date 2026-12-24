import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/customer_bot_models.dart';
import '../data/settings_models.dart';
import '../logic/closures_logic.dart';
import '../logic/customer_bot_format.dart';
import '../logic/settings_format.dart';
import '../settings_paths.dart';
import '../state/settings_state.dart';
import '../widgets/bot_desk.dart';
import '../widgets/bot_widgets.dart';
import '../widgets/settings_frame.dart';

const _orderError = 'שעת ההתחלה צריכה להיות לפני שעת הסיום';
const _customNote = 'מחוץ לשעות האלה הבוט שותק, וכל השעונים שלו (שריון, תזכורות, המתנה לצוות) עוצרים עד שהוא חוזר.';
const _alwaysNote = 'הבוט עונה בכל שעה, והשעונים שלו רצים כל הזמן.';
const _modes = ['תמיד עונה', 'בשעות קבועות'];

/// When the bot answers: always, or in fixed windows per weekday. Every change is saved as it is made. The closures the
/// studio has coming are listed under, since the bot offers no slot on them; they are managed on their own page.
class BotHoursScreen extends ConsumerWidget {
  const BotHoursScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(settingsViewerProvider).isAdmin;
    final closures = ref.watch(closuresProvider).value;
    return SettingsPageFrame(
      title: 'שעות פעילות',
      backTo: SettingsPaths.customerBot,
      fill: true,
      body: SectionView<CustomerBotSettings>(
        value: ref.watch(customerBotProvider),
        onRetry: ref.read(customerBotProvider.notifier).retry,
        skeleton: context.onCard ? _DeskSkeleton(canEdit: admin) : null,
        builder: (context, bot) {
          if (context.onCard) return _DeskHours(bot: bot, canEdit: admin);
          void save(Map<String, Object?> changes) =>
              saveBotSetting(context, () => ref.read(customerBotProvider.notifier).save(changes));
          void saveWindows(List<BotWindow> windows) {
            if (windows.any((w) => w.start.compareTo(w.end) >= 0)) {
              AppToast.show(context, _orderError, tone: FeedbackTone.danger);
              return;
            }
            save({
              'botActiveHours': [for (final w in sortedWindows(windows)) w.toJson()],
            });
          }

          final custom = bot.scheduleMode == BotScheduleMode.customHours;
          final today = isoDate(DateTime.now());
          final upcoming = [
            for (final c in closures ?? const [])
              if (c.isRecurring || c.date.compareTo(today) >= 0) c,
          ].take(3).toList();
          return ListView(
            padding: const EdgeInsets.only(bottom: Space.xxl),
            children: [
              if (!admin) const Padding(padding: EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0), child: ReadOnlyNotice()),
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0),
                child: AppSegmentedControl(
                  options: _modes,
                  selectedIndex: custom ? 1 : 0,
                  onChanged: (i) {
                    if (!admin || (i == 1) == custom) return;
                    save({'botScheduleMode': (i == 1 ? BotScheduleMode.customHours : BotScheduleMode.alwaysOn).wire});
                  },
                ),
              ),
              if (!context.onPhone)
                Padding(
                  padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0),
                  child: AppBanner(
                    message: custom ? _customNote : _alwaysNote,
                  ),
                ),
              if (custom)
                SettingsGroup(
                  title: 'ימים ושעות',
                  inset: true,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: Space.sm),
                      child: Column(
                        children: [
                          for (var day = 0; day < 7; day++) ..._dayRows(context, bot.activeHours, day, admin, saveWindows),
                        ],
                      ),
                    ),
                  ],
                ),
              SettingsGroup(
                title: 'הסטודיו סגור',
                footer: 'בימים סגורים הבוט לא מציע מועדים. את הסגירות מנהלים במסך "ימי סגירה", כי גם היומן נשען עליהן.',
                children: [
                  for (final c in upcoming)
                    AppListRow(
                      title: (c.reason ?? '').trim().isEmpty ? 'סגור' : c.reason!.trim(),
                      subtitle: c.isRecurring
                          ? '${dayMonth(DateTime.parse(c.date))} · כל שנה'
                          : closureDateLabel(DateTime.parse(c.date)),
                      showDivider: false,
                    ),
                  SettingsNavRow(
                    icon: AppIcons.closures,
                    title: 'כל ימי הסגירה',
                    subtitle: closures == null ? null : closuresCount(closures.length),
                    onTap: () => context.push(Paths.closures),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  /// One weekday: its switch and first window, then any further windows of the same day.
  static List<Widget> _dayRows(
    BuildContext context,
    List<BotWindow> windows,
    int day,
    bool enabled,
    void Function(List<BotWindow>) save,
  ) {
    final mine = [
      for (var i = 0; i < windows.length; i++)
        if (windows[i].day == day) i,
    ]..sort((a, b) => windows[a].start.compareTo(windows[b].start));
    final name = botDayName(day).replaceFirst('יום ', '');
    void setWindow(int index, TimeOfDay from, TimeOfDay to) => save([
      for (var i = 0; i < windows.length; i++)
        i == index ? BotWindow(day: windows[i].day, start: formatTime(from), end: formatTime(to)) : windows[i],
    ]);
    if (mine.isEmpty) {
      return [
        DayHoursRow(
          day: name,
          active: false,
          onToggle: enabled ? (_) => save([...windows, BotWindow(day: day, start: '09:00', end: '21:00')]) : (_) {},
          from: const TimeOfDay(hour: 9, minute: 0),
          to: const TimeOfDay(hour: 21, minute: 0),
          onRangeChanged: (_, _) {},
        ),
      ];
    }
    return [
      for (var n = 0; n < mine.length; n++)
        n == 0
            ? DayHoursRow(
                day: name,
                active: true,
                onToggle: enabled ? (_) => save([for (final w in windows) if (w.day != day) w]) : (_) {},
                from: parseHm(windows[mine[n]].start),
                to: parseHm(windows[mine[n]].end),
                onRangeChanged: enabled ? (f, t) => setWindow(mine[n], f, t) : (_, _) {},
                onAddWindow: enabled
                    ? () {
                        final lastEnd = parseHm(windows[mine.last].end);
                        final start = TimeOfDay(hour: (lastEnd.hour + 1).clamp(0, 22), minute: 0);
                        final end = TimeOfDay(hour: (start.hour + 2).clamp(1, 23), minute: 0);
                        save([...windows, BotWindow(day: day, start: formatTime(start), end: formatTime(end))]);
                      }
                    : null,
              )
            : Padding(
                padding: const EdgeInsets.only(bottom: Space.sm),
                child: Row(
                  children: [
                    const SizedBox(width: 56 + Space.sm + 52 + Space.md),
                    AppTimeRangeField(
                      from: parseHm(windows[mine[n]].start),
                      to: parseHm(windows[mine[n]].end),
                      enabled: enabled,
                      title: name,
                      onChanged: (f, t) => setWindow(mine[n], f, t),
                    ),
                    const Spacer(),
                    AppIconButton(
                      icon: AppIcons.trash,
                      semanticLabel: 'הסרת חלון שעות',
                      onPressed: enabled
                          ? () => save([
                              for (var i = 0; i < windows.length; i++)
                                if (i != mine[n]) windows[i],
                            ])
                          : null,
                    ),
                  ],
                ),
              ),
    ];
  }
}

List<BotWindow> sortedWindows(List<BotWindow> w) => [...w]
  ..sort((a, b) => a.day != b.day ? a.day.compareTo(b.day) : a.start.compareTo(b.start));

/// The hours on a computer: when the bot answers on one line, the week under it, and the days ahead the studio is closed.
/// Each day is saved by itself: while one is on its way only that day waits.
class _DeskHours extends ConsumerStatefulWidget {
  const _DeskHours({required this.bot, required this.canEdit});

  final CustomerBotSettings bot;
  final bool canEdit;

  @override
  ConsumerState<_DeskHours> createState() => _DeskHoursState();
}

class _DeskHoursState extends ConsumerState<_DeskHours> with BotLineSaves {
  static const _mode = 'botScheduleMode';

  /// The days that changed and are not saved yet, each with its new windows, in the order they were changed. The server
  /// takes the whole week at once, so they are sent one after the other, each on top of what is saved by then.
  final _changed = <int, List<BotWindow>>{};
  var _sending = false;

  /// The day whose hours were chosen the wrong way round, and what was chosen; nothing of it is saved.
  int? _wrongDay;
  List<BotWindow> _wrong = const [];

  CustomerBotSection get _section => ref.read(customerBotProvider.notifier);

  static List<BotWindow> _of(List<BotWindow> week, int day) => sortedWindows([for (final w in week) if (w.day == day) w]);

  Future<void> _set(int day, List<BotWindow> windows) async {
    if (windows.any((w) => w.start.compareTo(w.end) >= 0)) {
      return setState(() {
        _wrongDay = day;
        _wrong = windows;
      });
    }
    setState(() {
      if (_wrongDay == day) _wrongDay = null;
      _changed[day] = windows;
    });
    if (_sending) return;
    _sending = true;
    while (mounted && _changed.isNotEmpty) {
      final next = _changed.entries.first;
      final week = [for (final w in widget.bot.activeHours) if (w.day != next.key) w, ...next.value];
      await saveBotSetting(
        context,
        () => _section.save({
          'botActiveHours': [for (final w in sortedWindows(week)) w.toJson()],
        }),
      );
      // The page is built again with the saved week before the next day is laid over it.
      if (mounted) setState(() => _changed.remove(next.key));
      await WidgetsBinding.instance.endOfFrame;
    }
    _sending = false;
  }

  void _add(int day, List<BotWindow> windows) {
    // An hour after the last one ends, two hours long, and shorter when the day ends before that.
    final from = ((parseHm(windows.last.end).hour + 1).clamp(0, 22)) * 60;
    String hm(int minutes) => formatTime(TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60));
    _set(day, [...windows, BotWindow(day: day, start: hm(from), end: hm((from + 120).clamp(0, 23 * 60)))]);
  }

  @override
  Widget build(BuildContext context) {
    final custom = chosen(_mode, widget.bot.scheduleMode) == BotScheduleMode.customHours;
    return SettingsForm(
      readOnly: !widget.canEdit,
      children: [
        _DeskMode(
          note: custom ? _customNote : _alwaysNote,
          control: !widget.canEdit
              ? SettingsLineValue(_modes[custom ? 1 : 0], strong: true)
              : AppSegmentedControl(
                  options: _modes,
                  selectedIndex: custom ? 1 : 0,
                  shrink: true,
                  fit: true,
                  busy: isSaving(_mode),
                  onChanged: (i) {
                    if ((i == 1) == custom) return;
                    final next = i == 1 ? BotScheduleMode.customHours : BotScheduleMode.alwaysOn;
                    saveLine(_mode, next, () => _section.save({_mode: next.wire}));
                  },
                ),
        ),
        if (custom) SettingsGroup(title: 'ימים ושעות', margin: EdgeInsets.zero, children: [for (var day = 0; day < 7; day++) _day(day)]),
        const _DeskClosures(),
      ],
    );
  }

  Widget _day(int day) {
    final name = botDayName(day).replaceFirst('יום ', '');
    final wrong = _wrongDay == day;
    final windows = wrong ? _wrong : _changed[day] ?? _of(widget.bot.activeHours, day);
    if (!widget.canEdit) return _DeskDay(name: name, child: _ReadHours(windows));
    final waiting = _changed.containsKey(day);
    return _DeskDay(
      name: name,
      lead: AppSwitch(
        value: windows.isNotEmpty,
        semanticLabel: name,
        onChanged: waiting ? null : (on) => _set(day, on ? [BotWindow(day: day, start: '09:00', end: '21:00')] : const []),
      ),
      error: wrong ? _orderError : null,
      child: windows.isEmpty
          ? _closed(context, waiting: waiting)
          : Column(
              spacing: 6,
              children: [
                for (final (n, w) in windows.indexed)
                  Row(
                    children: [
                      AppTimeRangeField(
                        from: parseHm(w.start),
                        to: parseHm(w.end),
                        title: name,
                        // Beside the name, the switch and the button the narrowest card has no room for the full width.
                        width: MediaQuery.sizeOf(context).width < Breakpoints.wide ? 144 : 168,
                        enabled: !waiting,
                        onChanged: (from, to) =>
                            _set(day, [for (final (i, x) in windows.indexed) i == n ? BotWindow(day: day, start: formatTime(from), end: formatTime(to)) : x]),
                      ),
                      const Spacer(),
                      if (waiting)
                        SizedBox(width: 44, height: 44, child: n == 0 ? const Center(child: AppSpinner()) : null)
                      else if (n > 0)
                        AppIconButton(
                          icon: AppIcons.trash,
                          semanticLabel: 'הסרת חלון שעות',
                          onPressed: () => _set(day, [for (final (i, x) in windows.indexed) if (i != n) x]),
                        )
                      else
                        // A day whose last hours run to its end has no room for more.
                        AppIconButton(
                          icon: AppIcons.plus,
                          semanticLabel: 'הוספת חלון שעות',
                          onPressed: windows.last.end.compareTo('22:00') < 0 ? () => _add(day, windows) : null,
                        ),
                    ],
                  ),
              ],
            ),
    );
  }

  static Widget _closed(BuildContext context, {bool waiting = false}) => SizedBox(
    height: 44,
    child: Row(
      children: [
        Expanded(child: Text('סגור', style: AppText.bodyMedium.copyWith(color: context.colors.textSecondary))),
        if (waiting) const SizedBox(width: 44, child: Center(child: AppSpinner())),
      ],
    ),
  );
}

/// The hours of a day for a viewer who may not change them.
class _ReadHours extends StatelessWidget {
  const _ReadHours(this.windows);

  final List<BotWindow> windows;

  @override
  Widget build(BuildContext context) => windows.isEmpty
      ? _DeskHoursState._closed(context)
      : ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Wrap(
            spacing: Space.xl,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final w in windows)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text('${w.start} עד ${w.end}', style: AppText.bodyMedium.copyWith(color: context.colors.textPrimary)),
                ),
            ],
          ),
        );
}

/// One day of the week: its name, its switch, and its hours.
class _DeskDay extends StatelessWidget {
  const _DeskDay({required this.name, this.lead, required this.child, this.error});

  final String name;
  final Widget? lead;
  final Widget child;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final narrow = MediaQuery.sizeOf(context).width < Breakpoints.wide;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 56,
            height: 44,
            child: Align(alignment: AlignmentDirectional.centerStart, child: Text(name, style: AppText.labelLarge.copyWith(color: c.textPrimary))),
          ),
          SizedBox(width: narrow ? Space.xs : 14),
          if (lead != null) ...[SizedBox(height: 44, child: Center(child: lead)), SizedBox(width: narrow ? Space.sm : 14)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                child,
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: Space.xs, bottom: 6),
                    child: Semantics(liveRegion: true, child: Text(error!, style: AppText.labelMedium.copyWith(color: c.textDanger))),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "מתי הבוט עונה": the choice at the end of its line, and what it means under it.
class _DeskMode extends StatelessWidget {
  const _DeskMode({required this.note, required this.control});

  final String? note;
  final Widget control;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Space.xs,
    children: [
      ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        // Under the words where the card has no room for both.
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: Space.lg,
          runSpacing: Space.sm,
          children: [
            Text('מתי הבוט עונה', style: AppText.labelLarge.copyWith(color: context.colors.textPrimary)),
            control,
          ],
        ),
      ),
      if (note != null) BotNote(note!) else const FractionallySizedBox(widthFactor: 0.82, alignment: AlignmentDirectional.centerStart, child: AppSkeleton(height: 12)),
    ],
  );
}

/// The next days the studio is closed, and the way to all of them. They come from another place: while they are missing only
/// the way stands.
class _DeskClosures extends ConsumerWidget {
  const _DeskClosures();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final closures = ref.watch(closuresProvider);
    final all = closures.value;
    final c = context.colors;
    // The soonest first, a yearly one by the day it comes back on.
    final today = DateTime.now();
    final next = [
      for (final x in all ?? const <Closure>[])
        if (nextOccurrence(x, today) case final day?) (x, day),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    return SettingsGroup(
      title: 'הסטודיו סגור',
      intro: 'בימים סגורים הבוט לא מציע מועדים, וגם היומן נשען עליהם.',
      margin: EdgeInsets.zero,
      children: [
        for (final (x, day) in next.take(3))
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.sm),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      (x.reason ?? '').trim().isEmpty ? 'סגור' : x.reason!.trim(),
                      style: AppText.bodyMedium.copyWith(color: c.textPrimary),
                    ),
                  ),
                  const SizedBox(width: Space.lg),
                  Text(
                    x.isRecurring ? '${dayMonth(day)}, כל שנה' : closureDateLabel(day).replaceFirst(' · ', ', '),
                    style: context.under.copyWith(color: c.textSecondary),
                  ),
                ],
              ),
            ),
          ),
        BotOpenLine(
          title: 'כל ימי הסגירה',
          value: all == null ? null : closuresCount(all.length),
          loading: closures.isLoading && all == null,
          onTap: () => context.push(Paths.closures),
        ),
      ],
    );
  }
}

class _DeskSkeleton extends StatelessWidget {
  const _DeskSkeleton({required this.canEdit});

  final bool canEdit;

  @override
  Widget build(BuildContext context) => SettingsForm(
    readOnly: !canEdit,
    children: [
      const _DeskMode(note: null, control: AppSkeleton(width: 232, height: 40, radius: 20)),
      SettingsGroup(
        title: 'ימים ושעות',
        margin: EdgeInsets.zero,
        children: [
          for (var day = 0; day < 7; day++)
            _DeskDay(
              name: botDayName(day).replaceFirst('יום ', ''),
              lead: canEdit ? const AppSkeleton(width: 46, height: 28, radius: 14) : null,
              child: SizedBox(
                height: 44,
                child: Align(alignment: AlignmentDirectional.centerStart, child: AppSkeleton(width: canEdit ? 168 : 110, height: canEdit ? 44 : 14, radius: canEdit ? Radii.md : Radii.xs)),
              ),
            ),
        ],
      ),
      const _DeskClosures(),
    ],
  );
}

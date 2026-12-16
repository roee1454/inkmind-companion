import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/customer_bot_models.dart';
import '../logic/customer_bot_format.dart';
import '../logic/settings_format.dart';
import '../settings_paths.dart';
import '../state/settings_state.dart';
import '../widgets/bot_widgets.dart';
import '../widgets/settings_frame.dart';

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
      body: SectionView<CustomerBotSettings>(
        value: ref.watch(customerBotProvider),
        onRetry: ref.read(customerBotProvider.notifier).retry,
        builder: (context, bot) {
          void save(Map<String, Object?> changes) =>
              saveBotSetting(context, () => ref.read(customerBotProvider.notifier).save(changes));
          void saveWindows(List<BotWindow> windows) {
            if (windows.any((w) => w.start.compareTo(w.end) >= 0)) {
              AppToast.show(context, 'שעת ההתחלה צריכה להיות לפני שעת הסיום', tone: FeedbackTone.danger);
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
                  options: const ['תמיד עונה', 'בשעות קבועות'],
                  selectedIndex: custom ? 1 : 0,
                  onChanged: (i) {
                    if (!admin || (i == 1) == custom) return;
                    save({'botScheduleMode': (i == 1 ? BotScheduleMode.customHours : BotScheduleMode.alwaysOn).wire});
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0),
                child: AppBanner(
                  message: custom
                      ? 'מחוץ לשעות האלה הבוט שותק, וכל השעונים שלו (שריון, תזכורות, המתנה לצוות) עוצרים עד שהוא חוזר.'
                      : 'הבוט עונה בכל שעה, והשעונים שלו רצים כל הזמן.',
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

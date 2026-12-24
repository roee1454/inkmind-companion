import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/customer_bot_models.dart';
import '../logic/bot_journey.dart';
import '../logic/customer_bot_format.dart';
import '../logic/settings_format.dart';
import '../settings_paths.dart';
import '../state/settings_state.dart';
import '../widgets/bot_desk.dart';
import '../widgets/bot_widgets.dart';
import '../widgets/settings_frame.dart';

/// "בוט לקוחות": how free the bot is and when it answers, what it knows (the studio's own context and the FAQ), then the
/// customer's way through it step by step. Each step opens its own page with its settings, its messages and what the
/// customer sees. Staff reminders and every message in one list sit underneath.
class CustomerBotScreen extends ConsumerWidget {
  const CustomerBotScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final closures = ref.watch(closuresProvider).value;
    return BotPage(
      title: 'בוט לקוחות',
      backTo: SettingsPaths.home,
      skeleton: context.onCard ? const _DeskHubSkeleton() : null,
      builder: (context, data, canEdit) {
        final bot = data.bot;
        final pending = pendingTemplates(data);
        final upcoming = closures == null ? null : _upcoming(closures.map((c) => (c.date, c.isRecurring)));
        if (context.onCard) return _DeskHub(data: data, canEdit: canEdit, upcoming: upcoming);
        return ListView(
          padding: const EdgeInsets.only(bottom: Space.xxl),
          children: [
            if (!canEdit) const Padding(padding: EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0), child: ReadOnlyNotice()),
            SettingsGroup(
              title: 'רמת הבוט',
              footer: 'אפשר לשנות רמה לשיחה אחת מתוך השיחה.',
              children: [
                _LevelPanel(level: bot.level, now: botNow(bot, DateTime.now()), canEdit: canEdit),
                SettingsNavRow(
                  icon: AppIcons.clock,
                  title: 'שעות פעילות',
                  subtitle: hoursSummary(bot.scheduleMode, bot.activeHours),
                  status: upcoming == null || upcoming == 0
                      ? null
                      : SettingsStateText(_closures(upcoming)),
                  onTap: () => context.push(SettingsPaths.botHours),
                ),
              ],
            ),
            SettingsGroup(
              title: 'מה הבוט יודע',
              footer: 'את המידע הבוט מנסח במילים שלו. תשובה לשאלה נפוצה נשלחת בדיוק כמו שנכתבה.',
              children: [
                SettingsNavRow(
                  icon: AppIcons.fileText,
                  title: 'מידע על הסטודיו',
                  subtitle: botContextSummary(bot.studioContext),
                  onTap: () => context.push(SettingsPaths.botContext),
                ),
                SettingsNavRow(
                  icon: AppIcons.helpCircle,
                  title: 'שאלות נפוצות',
                  subtitle: 'תשובות קבועות',
                  status: data.faq == null ? null : SettingsStateText(faqCount(data.faq!.length)),
                  onTap: () => context.push(SettingsPaths.botFaq),
                ),
              ],
            ),
            SettingsGroup(
              title: 'הדרך של לקוח',
              footer: 'כל שלב פותח את ההגדרות וההודעות שלו, לפי הסדר שהלקוח פוגש אותן.',
              children: [
                for (final step in BotStep.values)
                  SettingsNavRow(
                    icon: step.icon,
                    title: '${step.number}. ${step.title}',
                    subtitle: _summary(step, data),
                    status: _stepBadge(step, data),
                    onTap: () => context.push(SettingsPaths.botStep(step.number)),
                  ),
              ],
            ),
            SettingsGroup(
              title: 'ברקע',
              children: [
                SettingsNavRow(
                  icon: AppIcons.bell,
                  title: 'תזכורות לצוות',
                  subtitle:
                      'שיחה בלי תשובה ${botHours(bot.staffIdleReminderHours)} · תשלום ${botHours(bot.proofReviewReminderHours)}'
                      '${bot.parkUnknownQuestions ? ' · שאלה ${botHours(bot.parkedQuestionReminderHours)}' : ''}',
                  onTap: () => context.push(SettingsPaths.botStaff),
                ),
                SettingsNavRow(
                  icon: AppIcons.fileText,
                  title: 'כל ההודעות והתבניות',
                  subtitle: '${BotTextKey.values.length} קבועות · ${data.catalog?.length ?? '…'} תבניות',
                  status: pending == null || pending == 0
                      ? null
                      : StatusBadge(label: _pendingLabel(pending), tone: StatusTone.warning, dot: false),
                  onTap: () => context.push(SettingsPaths.botMessages),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  static String _closures(int n) => n == 1 ? 'סגירה אחת' : '$n סגירות';

  static String _pendingLabel(int n) => n == 1 ? 'אחת לא אושרה' : '$n לא אושרו';

  static int _upcoming(Iterable<(String, bool)> closures) {
    final today = DateTime.now();
    final iso =
        '${today.year.toString().padLeft(4, '0')}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    return closures.where((c) => c.$2 || c.$1.compareTo(iso) >= 0).length;
  }

  /// One line of what the step does, with the step's own numbers.
  static String _summary(BotStep step, BotPageData d) {
    final b = d.bot;
    return switch (step) {
      BotStep.inquiry => 'תזכורת אחרי ${botHours(b.requestNudgeHours)}',
      BotStep.slot => 'עד ${botDays(b.bookingHorizonDays)} קדימה${b.staffApprovalBeforeHold ? ' · הצוות מאשר' : ''}',
      BotStep.hold => 'נשמר ${botHours(b.holdHours)} · ${botReminderCount(b.holdReminderHours.length)}',
      BotStep.formDeposit => b.depositSession == null ? 'הצהרה, בלי מקדמה לקעקוע' : 'הצהרה ו-${botMoney(b.depositSession)} מקדמה לקעקוע',
      BotStep.booked => 'תזכורת 3 ימים ויום לפני',
      BotStep.cancel => d.policy.cancellationCutoffHours == 0
          ? 'דרך הבוט בכל שלב'
          : 'דרך הבוט עד ${botHours(d.policy.cancellationCutoffHours)} לפני',
      BotStep.after => 'החלמה ${botDays(d.project.healingPeriodDays ?? 21)} · ביקורת',
    };
  }

  /// Only what still waits for someone gets a badge.
  static Widget? _stepBadge(BotStep step, BotPageData d) => switch (step) {
    BotStep.formDeposit when !d.policy.hasPaymentInstructions => const StatusBadge(
      label: 'חסרות הוראות תשלום',
      tone: StatusTone.warning,
      dot: false,
    ),
    BotStep.after when !d.project.touchUpDecided => const StatusBadge(
      label: 'להחלטה',
      tone: StatusTone.warning,
      dot: false,
    ),
    _ => null,
  };
}

/// The same on a computer, as one column of lines: a line says what is set now, and only what waits for somebody has a
/// badge. The numbers that come from elsewhere (closures, questions, templates) are left out while they are missing.
class _DeskHub extends ConsumerStatefulWidget {
  const _DeskHub({required this.data, required this.canEdit, required this.upcoming});

  final BotPageData data;
  final bool canEdit;

  /// Closures ahead; null while unknown.
  final int? upcoming;

  @override
  ConsumerState<_DeskHub> createState() => _DeskHubState();
}

class _DeskHubState extends ConsumerState<_DeskHub> with BotLineSaves {
  static const _level = 'botLevel';

  Widget _levels(BuildContext context) {
    final c = context.colors;
    final bot = widget.data.bot;
    final level = chosen(_level, bot.level);
    final now = botNow(bot, DateTime.now());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(child: SectionHeader(title: 'רמת הבוט')),
            // "כבוי" is said by the level itself. While the level is on its way nothing is said about now.
            if (now.answering != null && !isSaving(_level)) ...[
              const SizedBox(width: Space.md),
              Flexible(
                flex: 2,
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: StatusBadge(label: now.label, tone: now.answering! ? StatusTone.success : StatusTone.neutral),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: Space.sm),
        if (widget.canEdit)
          AppSegmentedControl(
            options: [for (final l in BotLevel.values) botLevelLabel(l)],
            selectedIndex: BotLevel.values.indexOf(level),
            busy: isSaving(_level),
            onChanged: (i) {
              final next = BotLevel.values[i];
              if (next != level) saveLine(_level, next, () => ref.read(customerBotProvider.notifier).save({_level: next.wire}));
            },
          )
        else
          Text(botLevelLabel(level), style: AppText.labelLarge.copyWith(color: c.textPrimary)),
        const SizedBox(height: Space.sm),
        Text('${botLevelDescription(level)}\nאפשר לשנות רמה לשיחה אחת מתוך השיחה.', style: context.under.copyWith(color: c.textSecondary)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final bot = data.bot;
    final upcoming = widget.upcoming ?? 0;
    final pending = pendingTemplates(data) ?? 0;
    final catalog = data.catalog;
    void open(String path) => context.push(path);
    return SettingsForm(
      readOnly: !widget.canEdit,
      children: [
        // The level and what goes with it are one part.
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.sm,
          children: [
            _levels(context),
            SettingsGroup(
              margin: EdgeInsets.zero,
              children: [
                BotOpenLine(
                  title: 'שעות פעילות',
                  value: [hoursSummary(bot.scheduleMode, bot.activeHours, to: ' עד '), if (upcoming > 0) CustomerBotScreen._closures(upcoming)].join(' · '),
                  onTap: () => open(SettingsPaths.botHours),
                ),
                BotOpenLine(
                  title: 'תזכורות לצוות',
                  value: [
                    'שיחה בלי תשובה ${botHours(bot.staffIdleReminderHours)}',
                    'תשלום ${botHours(bot.proofReviewReminderHours)}',
                    if (bot.parkUnknownQuestions) 'שאלה ${botHours(bot.parkedQuestionReminderHours)}',
                  ].join(' · '),
                  onTap: () => open(SettingsPaths.botStaff),
                ),
              ],
            ),
          ],
        ),
        SettingsGroup(
          title: 'מה הבוט יודע',
          margin: EdgeInsets.zero,
          children: [
            BotOpenLine(title: 'מידע על הסטודיו', value: botContextSummary(bot.studioContext), oneLine: true, onTap: () => open(SettingsPaths.botContext)),
            BotOpenLine(
              title: 'שאלות נפוצות',
              value: ['תשובות קבועות', if (data.faq case final faq?) faqCount(faq.length)].join(' · '),
              onTap: () => open(SettingsPaths.botFaq),
            ),
          ],
        ),
        SettingsGroup(
          title: 'הדרך של לקוח',
          margin: EdgeInsets.zero,
          children: [
            for (final step in BotStep.values)
              BotOpenLine(
                number: step.number,
                title: step.title,
                value: CustomerBotScreen._summary(step, data),
                badge: CustomerBotScreen._stepBadge(step, data),
                onTap: () => open(SettingsPaths.botStep(step.number)),
              ),
            BotOpenLine(
              title: 'כל ההודעות והתבניות',
              value: ['${BotTextKey.values.length} קבועות', if (catalog != null) '${catalog.length} תבניות'].join(' · '),
              loading: catalog == null && !data.templatesFailed,
              badge: pending == 0 ? null : StatusBadge(label: CustomerBotScreen._pendingLabel(pending), tone: StatusTone.warning, dot: false),
              onTap: () => open(SettingsPaths.botMessages),
            ),
          ],
        ),
      ],
    );
  }
}

class _DeskHubSkeleton extends StatelessWidget {
  const _DeskHubSkeleton();

  @override
  Widget build(BuildContext context) {
    Widget line(String title, double value, [int? number]) => ConstrainedBox(
      constraints: BoxConstraints(minHeight: MediaQuery.sizeOf(context).width < Breakpoints.wide ? 58 : 44),
      child: Row(
        children: [
          if (number != null) ...[BotStepNumber(number), const SizedBox(width: Space.md)],
          Text(title, style: AppText.labelLarge.copyWith(color: context.colors.textPrimary, height: 1.375)),
          const SizedBox(width: Space.lg),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: ConstrainedBox(constraints: BoxConstraints(maxWidth: value), child: const AppSkeleton(height: 12)),
            ),
          ),
        ],
      ),
    );
    return SettingsForm(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.sm,
          children: [
            const SectionHeader(title: 'רמת הבוט'),
            const AppSkeleton(height: 40, radius: 20),
            // As tall as the two lines of what the level means.
            const SizedBox(
              height: 40,
              child: FractionallySizedBox(widthFactor: 0.82, alignment: AlignmentDirectional.centerStart, child: Align(child: AppSkeleton(height: 12))),
            ),
            SettingsGroup(margin: EdgeInsets.zero, children: [line('שעות פעילות', 270), line('תזכורות לצוות', 330)]),
          ],
        ),
        SettingsGroup(title: 'מה הבוט יודע', margin: EdgeInsets.zero, children: [line('מידע על הסטודיו', 280), line('שאלות נפוצות', 150)]),
        SettingsGroup(
          title: 'הדרך של לקוח',
          margin: EdgeInsets.zero,
          children: [for (final step in BotStep.values) line(step.title, 140.0 + step.index * 47 % 90, step.number), line('כל ההודעות והתבניות', 150)],
        ),
      ],
    );
  }
}

/// Whether the bot answers right now, and the level that decides it.
class _LevelPanel extends ConsumerWidget {
  const _LevelPanel({required this.level, required this.now, required this.canEdit});

  final BotLevel level;
  final ({String label, bool? answering}) now;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.groupInset, vertical: context.onPhone ? Space.sm : Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Space.md,
        children: [
          StatusBadge(
            label: now.label,
            tone: now.answering == true ? StatusTone.success : StatusTone.neutral,
          ),
          AppSegmentedControl(
            options: [for (final l in BotLevel.values) botLevelLabel(l)],
            selectedIndex: BotLevel.values.indexOf(level),
            onChanged: (i) {
              if (!canEdit || BotLevel.values[i] == level) return;
              saveBotSetting(
                context,
                () => ref.read(customerBotProvider.notifier).save({'botLevel': BotLevel.values[i].wire}),
              );
            },
          ),
          Text(context.onPhone ? botLevelShort(level) : botLevelDescription(level), style: context.under.copyWith(color: c.textSecondary)),
        ],
      ),
    );
  }
}

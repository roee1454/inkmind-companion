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
      builder: (context, data, canEdit) {
        final bot = data.bot;
        final pending = pendingTemplates(data);
        final upcoming = closures == null ? null : _upcoming(closures.map((c) => (c.date, c.isRecurring)));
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
                      : SettingsStateText(upcoming == 1 ? 'סגירה אחת' : '$upcoming סגירות'),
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
                      : StatusBadge(label: '$pending לא אושרו', tone: StatusTone.warning, dot: false),
                  onTap: () => context.push(SettingsPaths.botMessages),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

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
      BotStep.hold => 'נשמר ${botHours(b.holdHours)} · ${b.holdReminderHours.isEmpty ? 'בלי תזכורות' : '${b.holdReminderHours.length} תזכורות'}',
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
      padding: const EdgeInsets.all(Space.lg),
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
          Text(botLevelDescription(level), style: AppText.bodySmall.copyWith(color: c.textSecondary)),
        ],
      ),
    );
  }
}

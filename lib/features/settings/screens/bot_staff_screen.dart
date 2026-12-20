import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../logic/bot_journey.dart';
import '../settings_paths.dart';
import '../state/settings_state.dart';
import '../sheets/bot_sheets.dart';
import '../widgets/bot_widgets.dart';
import '../widgets/settings_frame.dart';

/// When staff get a push for something that waits on them too long. Counted only in the bot's hours.
class BotStaffScreen extends ConsumerWidget {
  const BotStaffScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(settingsViewerProvider).isAdmin;
    final value = ref.watch(customerBotProvider);
    return SettingsPageFrame(
      title: 'תזכורות לצוות',
      backTo: SettingsPaths.customerBot,
      body: SectionView(
        value: value,
        onRetry: ref.read(customerBotProvider.notifier).retry,
        builder: (context, bot) {
          Future<void> pick(String key, String title, String subtitle, int current, {List<int> choices = staffReminderChoices}) async {
            final v = await showBotWheelSheet(
              context,
              title: title,
              subtitle: subtitle,
              choices: withCurrent(choices, current),
              current: current,
              labelOf: botHours,
            );
            if (v == null || v == current || !context.mounted) return;
            await saveBotSetting(context, () => ref.read(customerBotProvider.notifier).save({key: v}));
          }

          return ListView(
            padding: const EdgeInsets.only(bottom: Space.xxl),
            children: [
              if (!admin) const Padding(padding: EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0), child: ReadOnlyNotice()),
              const BotIntro('התראה לטלפון של הצוות כשמשהו מחכה להם יותר מדי. נספר רק בשעות הפעילות של הבוט.'),
              SettingsGroup(
                title: 'מתי להזכיר',
                children: [
                  BotValueRow(
                    title: 'שיחה אצל הצוות בלי תשובה',
                    subtitle: 'מישהו לקח את השיחה ולא כתב',
                    value: botHours(bot.staffIdleReminderHours),
                    onTap: admin
                        ? () => pick(
                            'staffIdleReminderHours',
                            'שיחה בלי תשובה',
                            'אחרי כמה זמן להזכיר לצוות על לקוח שמחכה לתשובה.',
                            bot.staffIdleReminderHours,
                          )
                        : null,
                  ),
                  BotValueRow(
                    title: 'צילום תשלום שמחכה לאישור',
                    subtitle: 'השריון עוצר עד שמאשרים',
                    value: botHours(bot.proofReviewReminderHours),
                    onTap: admin
                        ? () => pick(
                            'proofReviewReminderHours',
                            'תשלום שמחכה לאישור',
                            'אחרי כמה זמן להזכיר לצוות לבדוק צילום תשלום.',
                            bot.proofReviewReminderHours,
                          )
                        : null,
                  ),
                ],
              ),
              SettingsGroup(
                title: 'שאלות שהבוט לא יודע לענות עליהן',
                children: [
                  BotSwitchRow(
                    title: 'הבוט ממשיך בהזמנה',
                    description: bot.parkUnknownQuestions
                        ? 'הבוט אומר ללקוח שהצוות יחזור אליו, מעביר לכם את השאלה וממשיך. עונים מהשיחה בלי לקחת אותה.'
                        : 'כבוי: שאלה שהבוט לא יודע מעבירה את כל השיחה לצוות.',
                    value: bot.parkUnknownQuestions,
                    onChanged: admin
                        ? (v) => saveBotSetting(context, () => ref.read(customerBotProvider.notifier).save({'parkUnknownQuestions': v}))
                        : null,
                  ),
                  if (bot.parkUnknownQuestions) ...[
                    BotValueRow(
                      title: 'שאלה שמחכה לתשובה',
                      subtitle: 'תזכורת ראשונה',
                      value: botHours(bot.parkedQuestionReminderHours),
                      onTap: admin
                          ? () => pick(
                              'parkedQuestionReminderHours',
                              'שאלה שמחכה לתשובה',
                              'אחרי כמה זמן להזכיר לצוות על שאלה של לקוח שעוד לא נענתה.',
                              bot.parkedQuestionReminderHours,
                              choices: [for (final h in staffReminderChoices) if (h < bot.parkedQuestionEscalateHours) h],
                            )
                          : null,
                    ),
                    BotValueRow(
                      title: 'שאלה שעדיין לא נענתה',
                      subtitle: 'תזכורת שנייה, מודגשת',
                      value: botHours(bot.parkedQuestionEscalateHours),
                      onTap: admin
                          ? () => pick(
                              'parkedQuestionEscalateHours',
                              'שאלה שעדיין לא נענתה',
                              'אחרי כמה זמן מהשאלה להזכיר שוב. חייב להיות אחרי התזכורת הראשונה.',
                              bot.parkedQuestionEscalateHours,
                              choices: [for (final h in staffReminderChoices) if (h > bot.parkedQuestionReminderHours) h],
                            )
                          : null,
                    ),
                  ],
                ],
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, 0),
                child: AppBanner(
                  message: 'כרטיס החלטה חדש, הצהרה עם סימון רפואי ולקוח שמבקש לדבר עם בן אדם שולחים התראה מיד, בלי הגדרה.',
                  tone: FeedbackTone.neutral,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/customer_bot_models.dart';
import '../logic/bot_journey.dart';
import '../settings_paths.dart';
import '../state/settings_state.dart';
import '../sheets/bot_sheets.dart';
import '../widgets/bot_desk.dart';
import '../widgets/bot_widgets.dart';
import '../widgets/settings_frame.dart';

const _intro = 'התראה לטלפון של הצוות כשמשהו מחכה להם יותר מדי. נספר רק בשעות הפעילות של הבוט.';
const _goesOn = 'הבוט אומר ללקוח שהצוות יחזור אליו, מעביר לכם את השאלה וממשיך. עונים מהשיחה בלי לקחת אותה.';
const _atOnce = 'כרטיס החלטה חדש, הצהרה עם סימון רפואי ולקוח שמבקש לדבר עם בן אדם שולחים התראה מיד, בלי הגדרה.';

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
      fill: true,
      body: SectionView(
        value: value,
        onRetry: ref.read(customerBotProvider.notifier).retry,
        skeleton: context.onCard ? _DeskList(bot: null, canEdit: admin) : null,
        builder: (context, bot) {
          if (context.onCard) return _DeskList(bot: bot, canEdit: admin);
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
              const BotIntro(_intro),
              SettingsGroup(
                title: 'מתי להזכיר',
                children: [
                  BotValueRow(
                    title: 'שיחה אצל הצוות בלי תשובה',
                    subtitle: context.explain('מישהו לקח את השיחה ולא כתב'),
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
                    subtitle: context.explain('השריון עוצר עד שמאשרים'),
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
                title: context.onPhone ? 'שאלה שהבוט לא יודע' : 'שאלות שהבוט לא יודע לענות עליהן',
                children: [
                  BotSwitchRow(
                    title: context.onPhone ? 'הבוט ממשיך בלי לחכות לתשובה' : 'הבוט ממשיך בהזמנה',
                    description: bot.parkUnknownQuestions
                        ? _goesOn
                        : 'כבוי: שאלה שהבוט לא יודע מעבירה את כל השיחה לצוות.',
                    value: bot.parkUnknownQuestions,
                    onChanged: admin
                        ? (v) => saveBotSetting(context, () => ref.read(customerBotProvider.notifier).save({'parkUnknownQuestions': v}))
                        : null,
                  ),
                  if (bot.parkUnknownQuestions) ...[
                    BotValueRow(
                      title: context.onPhone ? 'תזכורת ראשונה' : 'שאלה שמחכה לתשובה',
                      subtitle: context.explain('תזכורת ראשונה'),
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
                      title: context.onPhone ? 'תזכורת שנייה' : 'שאלה שעדיין לא נענתה',
                      subtitle: context.explain('תזכורת שנייה, מודגשת'),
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
              if (!context.onPhone)
                const Padding(
                  padding: EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, 0),
                  child: AppBanner(
                    message: _atOnce,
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

/// The same on a computer: every line reads as a sentence, and its hours are changed at its end and saved on the spot. While
/// it loads ([bot] is null) the names stand already.
class _DeskList extends ConsumerStatefulWidget {
  const _DeskList({required this.bot, required this.canEdit});

  final CustomerBotSettings? bot;
  final bool canEdit;

  @override
  ConsumerState<_DeskList> createState() => _DeskListState();
}

class _DeskListState extends ConsumerState<_DeskList> with BotLineSaves {
  static const _park = 'parkUnknownQuestions';

  Future<void> _save(String key, Object value) => saveLine(key, value, () => ref.read(customerBotProvider.notifier).save({key: value}));

  Widget _hours(String key, String title, String note, int? saved, [bool Function(int)? may]) {
    String say(int h) => 'אחרי ${botHours(h)}';
    final value = saved == null ? null : chosen(key, saved);
    return SettingsLine(
      title: title,
      note: note,
      control: value == null
          ? _waiting(SettingsSelect.widthOf(context), 46, Radii.inner)
          : widget.canEdit
          ? SettingsSelect<int>(
              label: title,
              options: [for (final h in withCurrent([for (final h in staffReminderChoices) if (may == null || may(h)) h], value)) (say(h), h)],
              value: value,
              busy: isSaving(key),
              onChanged: (h) => _save(key, h),
            )
          : SettingsLineValue(say(value), strong: true),
    );
  }

  Widget _waiting(double width, double height, double radius) =>
      widget.canEdit ? AppSkeleton(width: width, height: height, radius: radius) : const AppSkeleton(width: 84, height: 16);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bot = widget.bot;
    final parks = bot == null ? null : chosen(_park, bot.parkUnknownQuestions);
    return SettingsForm(
      readOnly: !widget.canEdit,
      children: [
        const BotNote(_intro),
        SettingsGroup(
          title: 'מתי להזכיר',
          margin: EdgeInsets.zero,
          children: [
            _hours('staffIdleReminderHours', 'שיחה אצל הצוות בלי תשובה', 'מישהו לקח את השיחה ולא כתב.', bot?.staffIdleReminderHours),
            _hours('proofReviewReminderHours', 'צילום תשלום שמחכה לאישור', 'השריון עוצר עד שמאשרים.', bot?.proofReviewReminderHours),
          ],
        ),
        SettingsGroup(
          title: 'שאלות שהבוט לא יודע לענות עליהן',
          margin: EdgeInsets.zero,
          children: [
            SettingsLine(
              title: 'הבוט ממשיך בהזמנה',
              note: parks == null ? null : (parks ? _goesOn : 'שאלה שהבוט לא יודע מעבירה את כל השיחה לצוות.'),
              state: isSaving(_park) ? const AppSpinner() : null,
              control: parks == null
                  ? _waiting(46, 28, 14)
                  : widget.canEdit
                  ? AppSwitch(value: parks, semanticLabel: 'הבוט ממשיך בהזמנה', onChanged: isSaving(_park) ? null : (v) => _save(_park, v))
                  : SettingsLineValue(parks ? 'פעיל' : 'כבוי', strong: true),
            ),
            // They stand once the switch is saved: the server takes them only with it.
            if (bot != null && bot.parkUnknownQuestions && parks == true) ...[
              _hours('parkedQuestionReminderHours', 'שאלה שמחכה לתשובה', 'תזכורת ראשונה.', bot.parkedQuestionReminderHours, (h) => h < bot.parkedQuestionEscalateHours),
              _hours(
                'parkedQuestionEscalateHours',
                'שאלה שעדיין לא נענתה',
                'תזכורת שנייה, מודגשת, אחרי הראשונה. נספר מרגע השאלה.',
                bot.parkedQuestionEscalateHours,
                (h) => h > bot.parkedQuestionReminderHours,
              ),
            ],
          ],
        ),
        Container(
          padding: const EdgeInsets.only(top: 20),
          decoration: BoxDecoration(border: Border(top: BorderSide(color: c.borderHair))),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              AppGlyphIcon(AppIcons.bell, size: 20, color: c.iconSecondary),
              const Expanded(child: BotNote(_atOnce)),
            ],
          ),
        ),
      ],
    );
  }
}

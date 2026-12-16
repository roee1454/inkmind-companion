import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/settings_models.dart';
import '../logic/bot_journey.dart';
import '../logic/customer_bot_format.dart';
import '../logic/settings_format.dart';
import '../settings_paths.dart';
import '../sheets/bot_sheets.dart';
import '../sheets/faq_sheet.dart';
import '../state/settings_state.dart';
import 'bot_widgets.dart';
import 'settings_frame.dart';

const _undecided = Object();

/// The settings rows of each step. Every row opens a sheet; what the sheet returns is saved at once, to the section
/// that owns it (the bot, the studio policy or the project policy).
class BotStepSettings {
  BotStepSettings({required this.context, required this.ref, required this.data, required this.canEdit});

  final BuildContext context;
  final WidgetRef ref;
  final BotPageData data;
  final bool canEdit;

  List<Widget> groupsOf(BotStep step) => switch (step) {
    BotStep.inquiry => _inquiry(),
    BotStep.slot => _slot(),
    BotStep.hold => _hold(),
    BotStep.formDeposit => _formDeposit(),
    BotStep.booked => [
      const Padding(
        padding: EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0),
        child: AppBanner(
          message: 'אין כאן הגדרות: התזכורות יוצאות 3 ימים ויום לפני התור, ב-10:00.',
          tone: FeedbackTone.neutral,
        ),
      ),
    ],
    BotStep.cancel => _cancel(),
    BotStep.after => _after(),
  };

  // ── saving ──

  void _bot(Map<String, Object?> changes) =>
      saveBotSetting(context, () => ref.read(customerBotProvider.notifier).save(changes));

  void _project(Map<String, Object?> changes) =>
      saveBotSetting(context, () => ref.read(projectPolicyProvider.notifier).save(changes));

  PolicySection get _policy => ref.read(policyProvider.notifier);

  /// A row whose value is a number on a wheel, saved to the bot under [key].
  Widget _wheelRow({
    required String title,
    String? subtitle,
    required String sheetTitle,
    String? sheetSubtitle,
    required int value,
    required List<int> choices,
    required String Function(int) labelOf,
    required void Function(int) onSaved,
  }) => BotValueRow(
    title: title,
    subtitle: subtitle,
    value: labelOf(value),
    onTap: !canEdit
        ? null
        : () async {
            final v = await showBotWheelSheet(
              context,
              title: sheetTitle,
              subtitle: sheetSubtitle,
              choices: withCurrent(choices, value),
              current: value,
              labelOf: labelOf,
            );
            if (v != null && v != value) onSaved(v);
          },
  );

  /// A row whose value is a link or a short text, edited in a field.
  Widget _fieldRow({
    required String title,
    required String? value,
    required String sheetTitle,
    String? sheetSubtitle,
    required String label,
    String? hint,
    bool link = false,
    bool multiline = false,
    String empty = 'לא הוגדר',
    required void Function(String) onSaved,
  }) {
    final shown = (value ?? '').trim();
    return BotValueRow(
      title: title,
      subtitle: shown.isEmpty ? null : (link ? shortLink(shown) : shown),
      value: shown.isEmpty ? empty : '',
      onTap: !canEdit
          ? null
          : () async {
              final v = await showBotFieldSheet(
                context,
                title: sheetTitle,
                subtitle: sheetSubtitle,
                label: label,
                hint: hint,
                initial: shown,
                ltr: link,
                multiline: multiline,
                check: link ? linkCheck : null,
              );
              if (v != null && v != shown) onSaved(v);
            },
    );
  }

  /// A deposit for one kind of appointment: an amount, or none.
  Widget _depositRow(String title, String key, int? value) => BotValueRow(
    title: title,
    value: botMoney(value),
    onTap: !canEdit
        ? null
        : () async {
            final v = await showBotFieldSheet(
              context,
              title: 'מקדמה ל$title',
              subtitle: 'השאירו ריק אם אין מקדמה.',
              label: 'סכום',
              initial: value?.toString() ?? '',
              currency: true,
              check: (t) {
                final n = parseWhole(t);
                return t.trim().isEmpty || (n != null && n >= 1 && n <= 100000)
                    ? null
                    : 'נא להזין סכום בין 1 ל-100,000, או להשאיר ריק';
              },
            );
            if (v == null) return;
            final amount = v.trim().isEmpty ? null : parseWhole(v);
            if (amount != value) _bot({key: amount});
          },
  );

  // ── the steps ──

  List<Widget> _inquiry() {
    final b = data.bot;
    final faq = data.faq;
    return [
      SettingsGroup(
        title: 'כשהלקוח משתתק',
        footer: 'אחרי שהבקשה נסגרת הלקוח יכול לחזור בכל רגע, והבוט ממשיך מאיפה שעצרו.',
        children: [
          _wheelRow(
            title: 'תזכורת ללקוח אחרי',
            sheetTitle: 'תזכורת ללקוח שלא ענה',
            sheetSubtitle: 'כמה זמן בלי תשובה עד שהבוט מזכיר. צריך להיות לפני שהבקשה נסגרת.',
            value: b.requestNudgeHours,
            choices: nudgeChoices.where((h) => h < b.requestAbandonHours).toList(),
            labelOf: botHours,
            onSaved: (v) => _bot({'requestNudgeHours': v}),
          ),
          _wheelRow(
            title: 'הבקשה נסגרת אחרי',
            sheetTitle: 'הבקשה נסגרת אחרי',
            sheetSubtitle: 'כמה זמן בלי תשובה עד שהבקשה נסגרת בשקט. צריך להיות אחרי התזכורת.',
            value: b.requestAbandonHours,
            choices: abandonChoices.where((h) => h > b.requestNudgeHours).toList(),
            labelOf: botHours,
            onSaved: (v) => _bot({'requestAbandonHours': v}),
          ),
        ],
      ),
      SettingsGroup(
        title: faq == null ? 'שאלות נפוצות' : 'שאלות נפוצות · ${faq.length}',
        footer: 'הבוט עונה מתוך השאלות האלה ופרטי הסטודיו. מה שהוא לא יודע עובר לצוות.',
        children: [
          for (final f in (faq ?? const <FaqEntry>[]).take(3))
            SettingsNavRow(
              icon: AppIcons.helpCircle,
              title: f.question,
              subtitle: f.answer,
              onTap: () => showFaqSheet(context, entry: f, canEdit: canEdit),
            ),
          SettingsNavRow(
            icon: AppIcons.plus,
            title: faq == null || faq.length <= 3 ? 'ניהול השאלות' : 'כל השאלות',
            onTap: () => context.push(SettingsPaths.botFaq),
          ),
        ],
      ),
    ];
  }

  List<Widget> _slot() {
    final b = data.bot;
    return [
      SettingsGroup(
        title: 'קביעת מועד',
        children: [
          _wheelRow(
            title: 'מציע מועדים עד',
            sheetTitle: 'כמה זמן קדימה',
            sheetSubtitle: 'הבוט מציע מועדים פנויים עד התאריך הזה.',
            value: b.bookingHorizonDays,
            choices: horizonChoices,
            labelOf: (d) => '${botDays(d)} קדימה',
            onSaved: (v) => _bot({'bookingHorizonDays': v}),
          ),
          BotSwitchRow(
            title: 'אישור צוות לפני שריון',
            description: 'כרטיס החלטה לצוות. המועד נשמר רק אחרי אישור.',
            value: b.staffApprovalBeforeHold,
            onChanged: canEdit ? (v) => _bot({'staffApprovalBeforeHold': v}) : null,
          ),
        ],
      ),
      SettingsGroup(
        title: 'רשימת המתנה',
        footer: 'אם הלקוח לא עונה להצעה בזמן, המועד מוצע לבא בתור.',
        children: [
          _wheelRow(
            title: 'זמן לענות להצעה',
            sheetTitle: 'זמן לענות להצעה',
            sheetSubtitle: 'כמה זמן מועד שהתפנה שמור ללקוח מרשימת ההמתנה.',
            value: b.waitlistOfferMinutes,
            choices: waitlistOfferChoices,
            labelOf: botMinutes,
            onSaved: (v) => _bot({'waitlistOfferMinutes': v}),
          ),
          _wheelRow(
            title: 'לקוח נשאר ברשימה',
            sheetTitle: 'כמה זמן ברשימת ההמתנה',
            sheetSubtitle: 'אחרי הזמן הזה הבקשה נסגרת והלקוח מקבל הודעה.',
            value: b.waitlistExpiryDays,
            choices: waitlistExpiryChoices,
            labelOf: botDays,
            onSaved: (v) => _bot({'waitlistExpiryDays': v}),
          ),
        ],
      ),
    ];
  }

  List<Widget> _hold() {
    final b = data.bot;
    final lastReminder = b.holdReminderHours.isEmpty ? 0 : b.holdReminderHours.last;
    return [
      SettingsGroup(
        title: 'שריון',
        footer: 'השעון רץ רק בשעות הפעילות, ועוצר כשהצוות בודק תשלום. התזכורות נספרות מתחילת השריון.',
        children: [
          _wheelRow(
            title: 'המועד נשמר',
            sheetTitle: 'המועד נשמר',
            sheetSubtitle: 'אם ההצהרה או המקדמה לא הושלמו עד אז, המועד משתחרר.',
            value: b.holdHours,
            choices: holdChoices.where((h) => h > lastReminder).toList(),
            labelOf: botHours,
            onSaved: (v) => _bot({'holdHours': v}),
          ),
          BotValueRow(
            title: 'תזכורות ללקוח',
            value: botReminderList(b.holdReminderHours),
            onTap: !canEdit
                ? null
                : () async {
                    final v = await showBotRemindersSheet(context, current: b.holdReminderHours, holdHours: b.holdHours);
                    if (v != null && v.join(',') != b.holdReminderHours.join(',')) _bot({'holdReminderHours': v});
                  },
          ),
        ],
      ),
    ];
  }

  List<Widget> _formDeposit() {
    final b = data.bot;
    final p = data.policy;
    final project = data.project;
    final perSession = (project.depositPerSession ?? DepositPerSession.required) == DepositPerSession.required;
    return [
      SettingsGroup(
        title: 'הצהרת בריאות',
        footer: 'לקוח עם הצהרה בתוקף לא מתבקש למלא שוב.',
        children: [
          _fieldRow(
            title: 'קישור לטופס',
            value: p.healthDeclarationFormUrl,
            sheetTitle: 'קישור לטופס הצהרת בריאות',
            sheetSubtitle: 'הלקוח מקבל את הקישור אחרי שהמועד נשמר. השאירו ריק אם אין טופס.',
            label: 'קישור',
            hint: 'https://',
            link: true,
            onSaved: (v) => saveBotSetting(context, () => _policy.save(healthDeclarationFormUrl: v)),
          ),
          BotValueRow(
            title: 'ההצהרה בתוקף',
            value: validityLabel(p.healthDeclarationValidityMonths),
            onTap: !canEdit
                ? null
                : () async {
                    final v = await showAppOptionsSheet<int>(
                      context,
                      title: 'כמה זמן ההצהרה בתוקף',
                      selected: p.healthDeclarationValidityMonths,
                      options: [
                        for (final m in {...validityChoices, p.healthDeclarationValidityMonths}.toList()..sort())
                          AppOption(m, validityLabel(m)),
                      ],
                    );
                    if (v != null && v != p.healthDeclarationValidityMonths && context.mounted) {
                      await saveBotSetting(context, () => _policy.save(healthDeclarationValidityMonths: v));
                    }
                  },
          ),
        ],
      ),
      SettingsGroup(
        title: 'מקדמה',
        children: [
          _depositRow('פגישת ייעוץ', 'depositConsultation', b.depositConsultation),
          _depositRow('קעקוע', 'depositSession', b.depositSession),
          _depositRow('טאץ׳-אפ', 'depositTouchUp', b.depositTouchUp),
          BotValueRow(
            title: 'בפרויקט',
            subtitle: 'כשיש כמה מפגשים',
            value: (project.depositApplication ?? DepositApplication.firstSession) == DepositApplication.firstSession
                ? 'במפגש הראשון'
                : 'במפגש האחרון',
            onTap: !canEdit
                ? null
                : () async {
                    final v = await showAppOptionsSheet<DepositApplication>(
                      context,
                      title: 'המקדמה יורדת מ…',
                      selected: project.depositApplication ?? DepositApplication.firstSession,
                      options: const [
                        AppOption(DepositApplication.firstSession, 'מהמפגש הראשון'),
                        AppOption(DepositApplication.lastSession, 'מהמפגש האחרון'),
                      ],
                    );
                    if (v != null && v != project.depositApplication) _project({'depositApplication': v.wire});
                  },
          ),
          BotSwitchRow(
            title: 'מקדמה לכל מפגש',
            description: 'כל מפגש בפרויקט דורש מקדמה משלו.',
            value: perSession,
            onChanged: canEdit
                ? (v) => _project({
                    'depositPerSession': (v ? DepositPerSession.required : DepositPerSession.notRequired).wire,
                  })
                : null,
          ),
          _fieldRow(
            title: 'איך משלמים',
            value: p.paymentInstructions,
            sheetTitle: 'איך משלמים',
            sheetSubtitle: 'נשלח ללקוח עם סכום המקדמה.',
            label: 'הוראות תשלום',
            hint: 'לדוגמה: ביט או פייבוקס ל-050-0000000',
            multiline: true,
            empty: 'חסר',
            onSaved: (v) => saveBotSetting(context, () => _policy.save(paymentInstructions: v)),
          ),
        ],
      ),
    ];
  }

  List<Widget> _cancel() {
    final cutoff = data.policy.cancellationCutoffHours;
    return [
      SettingsGroup(
        title: 'ביטולים',
        footer: 'קרוב יותר, הבוט מעביר לצוות, וביטול עולה ללקוח את המקדמה.',
        children: [
          BotValueRow(
            title: 'ביטול או הזזה',
            subtitle: 'עד מתי הבוט מטפל לבד',
            value: cancellationValue(cutoff),
            onTap: !canEdit
                ? null
                : () async {
                    final v = await showAppOptionsSheet<int>(
                      context,
                      title: 'עד מתי אפשר לבטל בחינם',
                      selected: cutoff,
                      options: [
                        for (final h in {...cancellationChoices, cutoff}.toList()..sort())
                          AppOption(h, h == 0 ? 'בכל שלב, בלי חיוב' : 'עד ${hoursLabel(h)} לפני'),
                      ],
                    );
                    if (v != null && v != cutoff && context.mounted) {
                      await saveBotSetting(context, () => _policy.save(cancellationCutoffHours: v));
                    }
                  },
          ),
        ],
      ),
    ];
  }

  List<Widget> _after() {
    final project = data.project;
    final healing = project.healingPeriodDays ?? 21;
    return [
      SettingsGroup(
        title: 'החלמה וטאץ׳-אפ',
        footer: project.touchUpDecided
            ? null
            : 'כל עוד מדיניות הטאץ׳-אפ להחלטה, הבוט לא מבטיח כלום ומעביר לצוות.',
        children: [
          _wheelRow(
            title: 'תקופת החלמה',
            sheetTitle: 'תקופת החלמה',
            sheetSubtitle: 'בסוף התקופה הבוט בודק מה שלום הלקוח, ומזמין לסשן הבא כשיש עוד אחד בפרויקט.',
            value: healing,
            choices: healingChoices,
            labelOf: botDays,
            onSaved: (v) => _project({'healingPeriodDays': v}),
          ),
          BotValueRow(
            title: 'טאץ׳-אפ',
            value: switch (project.touchUpPolicy) {
              TouchUpPolicy.freeWithinDays => 'חינם בתוך תקופה',
              TouchUpPolicy.charged => 'תמיד בתשלום',
              null => '',
            },
            badge: project.touchUpDecided
                ? null
                : const StatusBadge(label: 'להחלטה', tone: StatusTone.warning, dot: false),
            onTap: !canEdit
                ? null
                : () async {
                    final v = await showAppOptionsSheet<Object>(
                      context,
                      title: 'מדיניות טאץ׳-אפ',
                      selected: project.touchUpPolicy ?? _undecided,
                      options: const [
                        AppOption<Object>(_undecided, 'להחלטה בכל פעם'),
                        AppOption<Object>(TouchUpPolicy.freeWithinDays, 'חינם בתוך תקופה'),
                        AppOption<Object>(TouchUpPolicy.charged, 'תמיד בתשלום'),
                      ],
                    );
                    if (v == null) return;
                    final policy = identical(v, _undecided) ? null : v as TouchUpPolicy;
                    if (policy == project.touchUpPolicy) return;
                    _project({
                      'touchUpPolicy': policy?.wire,
                      if (policy == TouchUpPolicy.freeWithinDays) 'touchUpFreeDays': project.touchUpFreeDays ?? 30,
                    });
                  },
          ),
          if (project.touchUpPolicy == TouchUpPolicy.freeWithinDays)
            _wheelRow(
              title: 'חינם עד',
              subtitle: 'מהסשן האחרון',
              sheetTitle: 'עד מתי הטאץ׳-אפ חינם',
              value: project.touchUpFreeDays ?? 30,
              choices: touchUpDaysChoices,
              labelOf: botDays,
              onSaved: (v) => _project({'touchUpFreeDays': v}),
            ),
        ],
      ),
      SettingsGroup(
        title: 'ביקורת',
        children: [
          _fieldRow(
            title: 'קישור לגוגל',
            value: data.policy.reviewLink,
            sheetTitle: 'קישור לביקורת בגוגל',
            sheetSubtitle: 'נשלח ללקוח שלושה ימים אחרי הסשן האחרון.',
            label: 'קישור',
            hint: 'https://g.page/r/…',
            link: true,
            onSaved: (v) => saveBotSetting(context, () => _policy.save(reviewLink: v)),
          ),
          _fieldRow(
            title: 'קישור קל',
            value: project.easyReviewLink,
            sheetTitle: 'קישור ביקורת קל',
            sheetSubtitle: 'קישור אחד שמוביל ישר לכתיבת ביקורת. אפשר להשאיר ריק.',
            label: 'קישור',
            hint: 'https://',
            link: true,
            onSaved: (v) => _project({'easyReviewLink': v.isEmpty ? null : v}),
          ),
        ],
      ),
    ];
  }
}

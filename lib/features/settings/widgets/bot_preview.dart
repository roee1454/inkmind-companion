import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/customer_bot_models.dart';
import '../logic/bot_journey.dart';
import '../sheets/bot_sheets.dart';
import 'bot_widgets.dart';

/// What the customer sees in a step, built from the saved texts and settings: the same bubbles and separators as the
/// chat screen. Read only; the messages are edited from their rows above it.
class BotStepPreview extends StatelessWidget {
  const BotStepPreview({super.key, required this.step, required this.data});

  final BotStep step;
  final BotPageData data;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Space.sm,
    children: [
      BotPreviewPanel(children: _parts()),
      // A computer says it beside the name of the part.
      if (!context.onDesk && !context.onPhone)
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.xs),
        child: Text(
          'לקריאה בלבד. הערכים מתמלאים מההגדרות שלמעלה.',
          style: context.under.copyWith(color: context.colors.textSecondary),
        ),
      ),
    ],
  );

  BotSample get _s => data.sample;
  CustomerBotSettings get _b => data.bot;

  Widget _fixed(BotTextKey t, String time) => MessageBubble(
    text: _s.fill(_b.texts[t.key] ?? ''),
    sender: MessageSender.bot,
    senderLabel: 'הודעה קבועה · ${t.label}',
    time: time,
  );

  /// Words the bot phrases itself; the bubble says so.
  Widget _phrased(String text, String time) =>
      MessageBubble(text: text, sender: MessageSender.bot, senderLabel: 'הבוט · ניסוח שלו', time: time);

  Widget _customer(String text, String time) => MessageBubble(text: text, sender: MessageSender.client, time: time);

  /// The approved template filled, or a note that Meta has not approved it yet. Nothing while the line is unknown.
  Widget? _template(String name) {
    final templates = data.templates;
    final t = data.catalog?.where((c) => c.name == name).firstOrNull;
    if (templates == null || t == null) return null;
    if (t.approvedIn(templates) == null) {
      return AppBanner(message: 'התבנית "${t.label}" עוד לא אושרה במטא.', tone: FeedbackTone.warning);
    }
    final text = data.sentText(t);
    if (text == null) return null;
    return MessageBubble(
      text: text,
      sender: MessageSender.bot,
      senderLabel: 'תבנית · ${t.label}',
      time: '10:00',
    );
  }

  List<Widget> _parts() {
    final b = _b;
    switch (step) {
      case BotStep.inquiry:
        final faq = data.faq?.firstOrNull;
        return [
          _customer(faq?.question ?? 'היי, אפשר לשאול משהו?', '18:40'),
          _phrased(faq?.answer ?? 'בטח, במה אפשר לעזור?', '18:40'),
          DaySeparator('אחרי ${botHours(b.requestNudgeHours)} בלי תשובה'),
          ?_template(BotTemplateName.nudge),
          DaySeparator('אחרי ${botHours(b.requestAbandonHours)} הבקשה נסגרת בשקט'),
        ];
      case BotStep.slot:
        return [
          _customer('אפשר ביום ${_s.weekday} בצהריים?', '11:20'),
          _fixed(BotTextKey.slotConfirmation, '11:21'),
          _customer('כן!', '11:22'),
          _fixed(BotTextKey.depositNotice, '11:22'),
          if (b.staffApprovalBeforeHold) const DaySeparator('הצוות מאשר בכרטיס החלטה'),
        ];
      case BotStep.hold:
        return [
          DaySeparator('המועד נשמר ל-${botHours(b.holdHours)}'),
          if (b.holdReminderHours.isNotEmpty) ...[
            DaySeparator(botReminderList(b.holdReminderHours)),
            _fixed(BotTextKey.holdReminder, '22:00'),
          ],
          DaySeparator('${botHours(b.holdHours)} עברו ומשהו חסר'),
          _fixed(BotTextKey.holdExpired, '10:00'),
          const DaySeparator('המועד חוזר ליומן ומוצע לרשימת ההמתנה'),
        ];
      case BotStep.formDeposit:
        return [
          if ((data.policy.healthDeclarationFormUrl ?? '').trim().isNotEmpty) _fixed(BotTextKey.healthFormRequest, '11:30'),
          _fixed(BotTextKey.paymentDetails, '11:30'),
          _customer('שילמתי, הנה האישור', '12:05'),
          _phrased('תודה! מעביר לבדיקה ואעדכן אותך ברגע שזה מאושר 🖤', '12:05'),
          const DaySeparator('הצוות מאשר את התשלום, והשעון של השריון עוצר'),
        ];
      case BotStep.booked:
        return [
          _fixed(BotTextKey.bookingConfirmed, '12:20'),
          for (final t in const [BotTextKey.arrivalInfo, BotTextKey.tattooPreparation])
            if ((_b.texts[t.key] ?? '').trim().isNotEmpty) _fixed(t, '12:20'),
          const DaySeparator('3 ימים לפני, ב-10:00'),
          _fixed(BotTextKey.appointmentReminder, '10:00'),
          const DaySeparator('יום לפני, ב-10:00'),
          _fixed(BotTextKey.appointmentReminder, '10:00'),
          const DaySeparator('לקוח שלא כתב 24 שעות מקבל במקומן את התבניות'),
        ];
      case BotStep.cancel:
        final cutoff = data.policy.cancellationCutoffHours;
        return [
          _customer('אני צריך לבטל את התור של ${_s.weekday}', '09:15'),
          _phrased('אין בעיה. רק מוודא שמבטלים את התור ביום ${_s.weekday} ${_s.date} בשעה ${BotSample.time}?', '09:15'),
          if (cutoff > 0) ...[
            DaySeparator('פחות מ-${botHours(cutoff)} לפני: עובר לצוות'),
            _phrased('מעביר את זה למישהו מהצוות, והוא יחזור אליך כאן בהקדם.', '09:16'),
          ],
          const DaySeparator('הסטודיו ביטל מהאפליקציה'),
          _fixed(BotTextKey.studioCancelled, '14:00'),
        ];
      case BotStep.after:
        return [
          DaySeparator('אחרי ${botDays(data.project.healingPeriodDays ?? 21)}, כשיש עוד סשן בפרויקט'),
          ?_template(BotTemplateName.nextSession),
          const DaySeparator('3 ימים אחרי הסשן האחרון'),
          ?_template(BotTemplateName.review),
        ];
    }
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../ui/ui.dart';
import '../../customers/logic/customer_format.dart' show lostReasonLabel, quoteText;
import '../data/project_models.dart';
import '../logic/booking_logic.dart';
import '../logic/project_format.dart';
import '../modals/project_booking_sheet.dart';
import '../modals/project_modals.dart';
import 'booking_widgets.dart';
import 'project_widgets.dart';

/// What the viewer should know or do before anything else in the project: that it is not theirs, the next step, why it
/// ended, an appointment that belongs here. [slim] says the plain notes in one line each, for a computer.
List<Widget> projectNotices(BuildContext context, ProjectDetail d, {required ValueChanged<ProjectAction> onAction, bool slim = false}) {
  final quote = quoteText(d.quoteMin, d.quoteMax);
  final estimate = d.estimatedSessions;
  final done = d.timeline.where((a) => a.kind == 'session' && a.status == 'completed').length;
  final next = nextStepOf(d);
  final who = customerLabel(d.customerName, d.customerPhone);
  final attach = d.attachable.length;
  return [
    if (!d.canManage) const AppBanner(message: 'הפרויקט של מקעקע אחר. אפשר לצפות בו אבל לא לערוך.', tone: FeedbackTone.neutral),
    if (next != null)
      NextStepCard(
        warning: next.kind == NextStepKind.between,
        title: next.kind == NextStepKind.first
            ? 'הצעד הבא: ${next.number == 1 ? 'לקבוע את הסשן הראשון' : 'לקבוע את סשן ${next.number}'}'
            : 'אין סשן הבא${next.weeks == null || next.weeks! < 1 ? '' : ' · ${weeksPassedText(next.weeks!)}'}',
        description: next.kind == NextStepKind.first
            ? (quote == null
                  ? 'הייעוץ הסתיים. אפשר לקבוע עכשיו את הסשן.'
                  : 'הצעת המחיר $quote${estimate == null ? '' : ' · מוערך ב־$estimate סשנים'}. כשהלקוח מוכן, קובעים את הסשן.')
            : '$done${estimate == null ? ' סשנים הושלמו' : ' מתוך ~$estimate סשנים הושלמו'}. כדאי לקבוע את ${next.number == 1 ? 'הסשן הראשון' : 'סשן ${next.number}'} לפני שהלקוח מתקרר.',
        onTap: () => showProjectBooking(context, d),
      ),
    if (d.stage == 'lost')
      AppBanner(
        message: 'סומן כאבוד · ${lostReasonLabel(d.lostReason)}${d.lostNote == null || d.lostNote!.trim().isEmpty ? '' : '\n${d.lostNote}'}',
        tone: FeedbackTone.danger,
      ),
    if (d.stage == 'completed') const AppBanner(message: 'הפרויקט הושלם.', tone: FeedbackTone.success),
    if (d.stage == 'quoted')
      if (slim)
        AppBanner(message: 'ממתינים לתשובת הלקוח${quote == null ? '' : ' להצעה $quote'}. בלי תשובה הפרויקט יסומן כאבוד אוטומטית.')
      else
        ActionPanel(
          title: 'ממתינים לתשובת הלקוח',
          description: 'הצעת המחיר${quote == null ? '' : ' $quote'} נשלחה. אם הלקוח לא יענה, הפרויקט יסומן כאבוד אוטומטית.',
        ),
    if (d.canManage && !d.closed && attach > 0)
      if (slim)
        AppBanner(
          message: 'ל$who יש ${attach == 1 ? 'תור אחד שרשום' : '$attach תורים שרשומים'} בפרויקט אחר.',
          quiet: true,
          actionLabel: 'שיוך תור לכאן',
          onAction: () => onAction(ProjectAction.attach),
        )
      else
        ActionPanel(
          title: 'יש ללקוח תור בפרויקט אחר',
          description: '${attach == 1 ? 'תור אחד' : '$attach תורים'} של $who ${attach == 1 ? 'משויך' : 'משויכים'} לפרויקט אחר. אפשר לשייך ${attach == 1 ? 'אותו' : 'אותם'} לכאן.',
          actionLabel: 'שיוך תור',
          onAction: () => onAction(ProjectAction.attach),
        ),
  ];
}

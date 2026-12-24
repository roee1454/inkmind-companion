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
/// ended, an appointment that belongs here. For a phone; a computer shows [projectBanners].
List<Widget> projectNotices(BuildContext context, ProjectDetail d, {required ValueChanged<ProjectAction> onAction}) {
  final quote = quoteText(d.quoteMin, d.quoteMax);
  final estimate = d.estimatedSessions;
  final done = d.timeline.where((a) => a.kind == 'session' && a.status == 'completed').length;
  final next = nextStepOf(d);
  final who = customerLabel(d.customerName, d.customerPhone);
  final attach = d.attachable.length;
  return [
    if (!d.canManage) const AppBanner(message: 'הפרויקט של מקעקע אחר, לצפייה בלבד.', tone: FeedbackTone.neutral),
    if (next != null)
      NextStepCard(
        warning: next.kind == NextStepKind.between,
        title: next.kind == NextStepKind.first
            ? 'הצעד הבא: ${next.number == 1 ? 'לקבוע את הסשן הראשון' : 'לקבוע את סשן ${next.number}'}'
            : 'אין סשן הבא${next.weeks == null || next.weeks! < 1 ? '' : ' · ${weeksPassedText(next.weeks!)}'}',
        // On a phone the title is the step, and under it only what is known: the price, the sessions done.
        description: context.onPhone
            ? (next.kind == NextStepKind.first
                  ? (quote == null ? null : 'הצעת המחיר $quote${estimate == null ? '' : ' · $estimate סשנים'}')
                  : '$done${estimate == null ? ' סשנים הושלמו' : ' מתוך ~$estimate סשנים הושלמו'}')
            : next.kind == NextStepKind.first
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
      ActionPanel(
        title: 'ממתינים לתשובת הלקוח',
        description: context.onPhone
            ? (quote == null ? null : 'הצעת המחיר $quote')
            : 'הצעת המחיר${quote == null ? '' : ' $quote'} נשלחה. אם הלקוח לא יענה, הפרויקט יסומן כאבוד אוטומטית.',
      ),
    if (d.canManage && !d.closed && attach > 0)
      ActionPanel(
        title: 'יש ללקוח תור בפרויקט אחר',
        description: context.onPhone ? null : '${attach == 1 ? 'תור אחד' : '$attach תורים'} של $who ${attach == 1 ? 'משויך' : 'משויכים'} לפרויקט אחר. אפשר לשייך ${attach == 1 ? 'אותו' : 'אותם'} לכאן.',
        actionLabel: 'שיוך תור',
        onAction: () => onAction(ProjectAction.attach),
      ),
  ];
}

/// The same on a computer, a title and a line each. Booking is the header's button there, and the appointment that belongs
/// here is a note under the table of the appointments.
List<Widget> projectBanners(ProjectDetail d) {
  final quote = quoteText(d.quoteMin, d.quoteMax);
  final next = nextStepOf(d);
  final lostNote = d.lostNote?.trim() ?? '';
  String book(int number) => number == 1 ? 'לקבוע את הסשן הראשון' : 'לקבוע את סשן $number';
  return [
    if (!d.canManage) const AppBanner(message: 'הפרויקט של מקעקע אחר. אפשר לצפות בו אבל לא לערוך.', tone: FeedbackTone.neutral, icon: AppIcons.eye),
    if (d.stage == 'quoted')
      AppBanner(
        icon: AppIcons.clock,
        title: 'ממתינים לתשובת הלקוח${quote == null ? '' : ' להצעה $quote'}',
        message: '${next == null ? '' : 'הצעד הבא: ${book(next.number)}. '}בלי תשובה הפרויקט יסומן כאבוד אוטומטית.',
      )
    else if (next != null && next.kind == NextStepKind.first)
      AppBanner(icon: AppIcons.sparkle, title: 'הצעד הבא: ${book(next.number)}', message: 'הייעוץ הסתיים. אפשר לקבוע עכשיו את הסשן.')
    else if (next != null)
      AppBanner(
        icon: AppIcons.clock,
        tone: FeedbackTone.warning,
        title: 'אין סשן הבא${next.weeks == null || next.weeks! < 1 ? '' : ' · ${weeksPassedText(next.weeks!)}'}',
        message:
            '${sessionsDone(d)}${d.estimatedSessions == null ? ' סשנים הושלמו' : ' מתוך ~${d.estimatedSessions} סשנים הושלמו'}. כדאי ${book(next.number)} לפני שהלקוח מתקרר.',
      ),
    if (d.stage == 'lost')
      AppBanner(
        title: lostNote.isEmpty ? null : 'סומן כאבוד · ${lostReasonLabel(d.lostReason)}',
        message: lostNote.isEmpty ? 'סומן כאבוד · ${lostReasonLabel(d.lostReason)}' : lostNote,
        tone: FeedbackTone.danger,
      ),
    if (d.stage == 'completed') const AppBanner(message: 'הפרויקט הושלם.', tone: FeedbackTone.success),
  ];
}

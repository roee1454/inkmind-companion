import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../chats/modals/sheet_frame.dart' show showSheet;
import '../../customers/logic/customer_format.dart'
    show lostReasonLabel, paymentKindLabel, paymentMethodLabel, paymentStatusLabel, paymentStatusTone, quoteText, sourceLabel, phoneDisplay, stageLabel, stageTone;
import '../data/project_models.dart';
import '../logic/booking_logic.dart';
import '../logic/project_format.dart';
import '../modals/project_booking_sheet.dart';
import '../modals/project_modals.dart';
import '../state/projects_state.dart';
import '../widgets/booking_widgets.dart';
import '../widgets/project_files.dart';
import '../widgets/project_widgets.dart';
import '../../customers/widgets/blacklist_widgets.dart' show CustomerAvatar;

/// One project's panel: where it stands, what was agreed, what is owed, the appointments and the actions the server allows.
/// [onBack] is set on a phone (the panel is a page); beside the list on desktop it is null.
class ProjectPanel extends ConsumerWidget {
  const ProjectPanel({super.key, required this.projectId, this.onBack});
  final String projectId;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final detail = ref.watch(projectDetailProvider(projectId));
    final value = detail.value;
    final row = _boardRow(ref, projectId);

    void run(ProjectAction a) => runProjectAction(context, ref, value!, a);

    // The oldest started session nobody closed (the timeline runs newest first).
    final waitingList = value == null || !value.canManage ? const <ProjectAppt>[] : [for (final a in value.timeline) if (a.awaitingClose()) a];
    final waiting = waitingList.isEmpty ? null : waitingList.last;
    // Nothing planned and nothing to close: the next thing to do is to book a session.
    final nextStep = value == null ? null : nextStepOf(value);

    // On a phone the actions sit in a bar at the bottom; beside the list on a large screen they join the header, as small
    // buttons, so the panel does not end in two half-screen-wide slabs. Under [Breakpoints.wide] the panel is too narrow
    // for the title and the buttons on one line, so the bar stays.
    final wide = onBack == null && MediaQuery.sizeOf(context).width >= Breakpoints.wide;
    final actions = value == null || !value.canManage
        ? const <_PanelAction>[]
        : value.closed
        ? [_PanelAction('פתיחה מחדש', icon: AppIcons.refresh, onPressed: () => run(ProjectAction.reopen))]
        : waiting != null
        // A started session comes first. "Mark completed" (the whole project) stays in the ⋮ menu.
        ? [
            _PanelAction(
              waiting.sessionNumber == null || waiting.kind != 'session' ? 'סגירת סשן' : 'סגירת סשן ${waiting.sessionNumber}',
              onPressed: () => showCloseSession(context, waiting.id),
            ),
            _PanelAction('עריכת פרטים', icon: AppIcons.edit, style: AppButtonStyle.tertiary, onPressed: () => run(ProjectAction.edit)),
          ]
        : nextStep != null
        // Booking the session is the one thing to do. "Mark completed" stays in the ⋮ menu.
        ? [
            _PanelAction(bookSessionLabel(nextStep.number), icon: AppIcons.calendar, flex: 3, onPressed: () => showProjectBooking(context, value)),
            _PanelAction('עריכה', icon: AppIcons.edit, style: AppButtonStyle.tertiary, flex: 2, onPressed: () => run(ProjectAction.edit)),
          ]
        : [
            _PanelAction('עריכת פרטים', icon: AppIcons.edit, onPressed: () => run(ProjectAction.edit)),
            _PanelAction('סימון כהושלם', style: AppButtonStyle.secondary, onPressed: () => run(ProjectAction.complete)),
          ];

    return Column(
      children: [
        SizedBox(
          height: 72,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.sm),
            child: Row(
              children: [
                if (onBack != null) AppBackButton(onPressed: onBack),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: Space.md),
                    child: value == null
                        ? Text(detail.hasError ? 'פרויקט' : 'טוען פרויקט…', style: AppText.titleSmall.copyWith(color: c.textPrimary))
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(value.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.titleSmall.copyWith(color: c.textPrimary)),
                              Text(
                                _subtitle(value, row),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.caption.copyWith(color: c.textSecondary),
                              ),
                            ],
                          ),
                  ),
                ),
                if (value != null) ...[
                  if (wide)
                    for (final a in actions.reversed) ...[
                      AppButton(label: a.label, icon: a.icon, style: a.style, size: AppButtonSize.small, onPressed: a.onPressed),
                      const SizedBox(width: Space.sm),
                    ],
                  StatusBadge(label: stageLabel(value.stage), tone: stageTone(value.stage)),
                  const SizedBox(width: Space.xs),
                  if (value.canManage) AppIconButton(icon: AppIcons.more, onPressed: () => showProjectActionsSheet(context, value, run), semanticLabel: 'פעולות'),
                ],
              ],
            ),
          ),
        ),
        Expanded(
          child: detail.when(
            loading: () => const _PanelSkeleton(),
            error: (e, _) => _PanelError(error: e, onBack: onBack, onRetry: () => ref.invalidate(projectDetailProvider(projectId))),
            data: (d) => _PanelBody(detail: d, row: row, onAction: run),
          ),
        ),
        if (actions.isNotEmpty && !wide)
          Container(
            padding: EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.lg + MediaQuery.viewPaddingOf(context).bottom),
            decoration: BoxDecoration(color: c.bgSurface, border: Border(top: BorderSide(color: c.borderDefault))),
            child: Row(
              children: [
                for (final (i, a) in actions.indexed) ...[
                  if (i > 0) const SizedBox(width: Space.sm),
                  Expanded(flex: a.flex, child: AppButton(label: a.label, icon: a.icon, style: a.style, expand: true, onPressed: a.onPressed)),
                ],
              ],
            ),
          ),
      ],
    );
  }

  static String _subtitle(ProjectDetail d, ProjectRow? row) {
    final who = customerLabel(d.customerName, d.customerPhone);
    return row?.staffName == null ? who : '$who · ${row!.staffName}';
  }
}

/// One of the panel's main actions: in the bottom bar on a phone, in the header on a computer.
class _PanelAction {
  const _PanelAction(this.label, {required this.onPressed, this.icon, this.style = AppButtonStyle.primary, this.flex = 1});
  final String label;
  final VoidCallback onPressed;
  final AppGlyph? icon;
  final AppButtonStyle style;
  final int flex;
}

/// The board's row of this project, when the board is loaded: it knows the artist's name and the source.
ProjectRow? _boardRow(WidgetRef ref, String id) {
  final board = ref.watch(projectBoardProvider).value?.board;
  if (board == null) return null;
  for (final p in board.projects) {
    if (p.projectId == id) return p;
  }
  return null;
}

class _PanelBody extends ConsumerWidget {
  const _PanelBody({required this.detail, required this.row, required this.onAction});
  final ProjectDetail detail;
  final ProjectRow? row;
  final ValueChanged<ProjectAction> onAction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = detail;
    final lost = d.stage == 'lost';
    final completed = d.stage == 'completed';
    final quote = quoteText(d.quoteMin, d.quoteMax);
    final done = d.timeline.where((a) => a.kind == 'session' && a.status == 'completed').length;
    final now = DateTime.now();
    final upcoming = d.timeline.where((a) => (a.status == 'pending' || a.status == 'confirmed') && a.start.isAfter(now)).toList();
    final next = upcoming.isEmpty ? null : upcoming.first;
    final estimate = d.estimatedSessions;
    final nextStep = nextStepOf(d, now: now);
    final progress = estimate == null || estimate <= 0 ? null : (done / estimate).clamp(0.0, 1.0);
    final attachCount = d.attachable.length;
    final currentIndex = completed ? projectFunnel.length : projectFunnel.indexOf(d.stage);
    final source = sourceLabel(row?.source);
    const gap = SizedBox(height: Space.md);
    const section = SizedBox(height: Space.lg);

    return AppRefresh(
      onRefresh: () async {
        ref.invalidate(projectDetailProvider(d.id));
        ref.invalidate(projectFinanceProvider(d.id));
        await ref.read(projectBoardProvider.notifier).refresh();
      },
      // On a big screen the stages and the appointments stand beside the summary and the money.
      child: AdaptiveColumns(
        primary: [
          if (!d.canManage) ...[const AppBanner(message: 'הפרויקט של מקעקע אחר. אפשר לצפות בו אבל לא לערוך.', tone: FeedbackTone.neutral), gap],
          if (nextStep != null) ...[
            NextStepCard(
              warning: nextStep.kind == NextStepKind.between,
              title: nextStep.kind == NextStepKind.first
                  ? 'הצעד הבא: ${nextStep.number == 1 ? 'לקבוע את הסשן הראשון' : 'לקבוע את סשן ${nextStep.number}'}'
                  : 'אין סשן הבא${nextStep.weeks == null || nextStep.weeks! < 1 ? '' : ' · ${weeksPassedText(nextStep.weeks!)}'}',
              description: nextStep.kind == NextStepKind.first
                  ? (quote == null
                        ? 'הייעוץ הסתיים. אפשר לקבוע עכשיו את הסשן.'
                        : 'הצעת המחיר $quote${estimate == null ? '' : ' · מוערך ב־$estimate סשנים'}. כשהלקוח מוכן, קובעים את הסשן.')
                  : '$done${estimate == null ? ' סשנים הושלמו' : ' מתוך ~$estimate סשנים הושלמו'}. כדאי לקבוע את ${nextStep.number == 1 ? 'הסשן הראשון' : 'סשן ${nextStep.number}'} לפני שהלקוח מתקרר.',
              onTap: () => showProjectBooking(context, d),
            ),
            gap,
          ],
          if (lost) ...[
            AppBanner(
              message: 'סומן כאבוד · ${lostReasonLabel(d.lostReason)}${d.lostNote == null || d.lostNote!.trim().isEmpty ? '' : '\n${d.lostNote}'}',
              tone: FeedbackTone.danger,
            ),
            gap,
          ],
          if (completed) ...[const AppBanner(message: 'הפרויקט הושלם.', tone: FeedbackTone.success), gap],
          if (d.stage == 'quoted') ...[
            ActionPanel(
              title: 'ממתינים לתשובת הלקוח',
              description: 'הצעת המחיר${quote == null ? '' : ' $quote'} נשלחה. אם הלקוח לא יענה, הפרויקט יסומן כאבוד אוטומטית.',
            ),
            gap,
          ],
          if (d.canManage && !d.closed && attachCount > 0) ...[
            ActionPanel(
              title: 'יש ללקוח תור בפרויקט אחר',
              description: '${attachCount == 1 ? 'תור אחד' : '$attachCount תורים'} של ${customerLabel(d.customerName, d.customerPhone)} ${attachCount == 1 ? 'משויך' : 'משויכים'} לפרויקט אחר. אפשר לשייך ${attachCount == 1 ? 'אותו' : 'אותם'} לכאן.',
              actionLabel: 'שיוך תור',
              onAction: () => onAction(ProjectAction.attach),
            ),
            gap,
          ],
          _CustomerTile(detail: d),
          section,
          const SectionHeader(title: 'סיכום'),
          const SizedBox(height: Space.sm),
          InfoCard(
            rows: [
              KeyValueRow(label: 'שלב', valueWidget: StatusBadge(label: stageLabel(d.stage), tone: stageTone(d.stage))),
              KeyValueRow(label: 'מקעקע/ת', value: row?.staffName ?? 'לא שויך'),
              KeyValueRow(label: 'טווח מחיר', value: quote ?? 'טרם נשלחה הצעה'),
              KeyValueRow(label: 'סשנים', value: estimate == null ? (done > 0 ? '$done הושלמו' : 'לא הוערך') : '$done מתוך ~$estimate'),
              if (progress != null && !d.closed && d.stage != 'inquiry') Padding(padding: const EdgeInsets.symmetric(vertical: Space.md), child: AppProgressBar(value: progress, thick: true)),
              if (next != null && !d.closed) KeyValueRow(label: 'התור הבא', value: whenText(next.start)),
              if (source != null) KeyValueRow(label: 'מקור הפנייה', value: source),
            ],
          ),
          // The pictures come right after the summary: what the piece looks like is what the artist opens it for.
          if (d.inspiration.isNotEmpty || !d.closed) ...[
            section,
            SectionHeader(title: d.inspiration.isEmpty ? 'תמונות השראה' : 'תמונות השראה (${d.inspiration.length})'),
            const SizedBox(height: Space.sm),
            ProjectInspiration(detail: d),
          ],
          section,
          const SectionHeader(title: 'כספים'),
          const SizedBox(height: Space.sm),
          _FinanceBlock(projectId: d.id),
          if (d.receipts.isNotEmpty) ...[
            section,
            SectionHeader(title: 'אסמכתאות (${d.receipts.length})'),
            const SizedBox(height: Space.sm),
            ProjectReceipts(detail: d),
          ],
        ],
        gap: Space.lg,
        secondary: [
          if (!lost) ...[
            const SectionHeader(title: 'שלבי הפרויקט'),
            const SizedBox(height: Space.sm),
            StageTimeline(
              steps: [
                for (var i = 0; i < projectFunnel.length; i++)
                  TimelineStepData(
                    label: stageLabel(projectFunnel[i]),
                    date: i < currentIndex
                        ? 'בוצע'
                        : i == currentIndex
                        ? (d.stageChangedAt == null ? 'כרגע' : 'עודכן ב־${shortDate(d.stageChangedAt!)}')
                        : 'בהמשך',
                    state: i < currentIndex
                        ? TimelineState.done
                        : i == currentIndex
                        ? TimelineState.current
                        : TimelineState.upcoming,
                  ),
              ],
            ),
            section,
          ],
          SectionHeader(title: 'תורים (${d.timeline.length})'),
          const SizedBox(height: Space.sm),
          if (d.timeline.isEmpty)
            AppEmptyState(
              icon: AppIcons.calendar,
              title: 'אין עדיין תורים',
              description: 'תורים שייקבעו לפרויקט יופיעו כאן.',
              actionLabel: d.canManage && !d.closed ? 'קביעת תור' : null,
              onAction: d.canManage && !d.closed ? () => showProjectBooking(context, d) : null,
            )
          else
            for (final a in d.timeline) // already newest first (see the repository)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.sm),
                child: ApptTile(
                  appt: a,
                  onClose: d.canManage ? () => showCloseSession(context, a.id) : null,
                  onTap: d.canManage
                      ? () async {
                          final moved = await showSheet<bool>(context, (_) => MoveAppointmentSheet(detail: d, appointment: a));
                          if (moved == true && context.mounted) AppToast.show(context, 'התור הועבר');
                        }
                      : null,
                ),
              ),
          if (d.reschedules.isNotEmpty) ...[
            section,
            const SectionHeader(title: 'תיאומים מחדש'),
            const SizedBox(height: Space.sm),
            InfoCard(
              rows: [
                for (final r in d.reschedules)
                  KeyValueRow(label: r.actor, value: r.from == null || r.to == null ? 'תוזמן מחדש' : '${shortDate(r.from!)} ← ${shortDate(r.to!)}'),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// The customer, with a way into their card.
class _CustomerTile extends StatelessWidget {
  const _CustomerTile({required this.detail});
  final ProjectDetail detail;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final name = customerLabel(detail.customerName, detail.customerPhone);
    return Pressable(
      onTap: () => context.push('${Paths.customers}/${detail.customerId}'),
      borderRadius: Radii.lg,
      wash: true,
      semanticLabel: 'כרטיס לקוח: $name',
      builder: (_, pressed) => Container(
        padding: const EdgeInsets.all(Space.lg),
        decoration: BoxDecoration(color: pressed ? c.bgSubtle : c.bgSurface, borderRadius: Radii.circular(Radii.lg), border: Border.all(color: c.borderDefault)),
        child: Row(
          children: [
            CustomerAvatar(customerId: detail.customerId, initials: rowInitials(detail.customerName)),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: AppText.labelLarge.copyWith(color: c.textPrimary)),
                  Text(phoneDisplay(detail.customerPhone), textDirection: TextDirection.ltr, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
                ],
              ),
            ),
            Text('כרטיס לקוח', style: AppText.labelSmall.copyWith(color: c.textLink)),
            AppGlyphIcon(AppIcons.forward, color: c.iconSecondary),
          ],
        ),
      ),
    );
  }
}

/// What was billed and paid, from `GET /projects/:id/finance`.
class _FinanceBlock extends ConsumerWidget {
  const _FinanceBlock({required this.projectId});
  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final finance = ref.watch(projectFinanceProvider(projectId));
    return finance.when(
      loading: () => const AppSkeleton.block(height: 132),
      error: (e, _) => InfoCard(
        rows: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Space.md),
            child: Row(
              children: [
                Expanded(child: Text('לא הצלחנו לטעון את הכספים.', style: AppText.bodySmall.copyWith(color: c.textSecondary))),
                AppButton(label: 'ניסיון חוזר', size: AppButtonSize.small, style: AppButtonStyle.secondary, onPressed: () => ref.invalidate(projectFinanceProvider(projectId))),
              ],
            ),
          ),
        ],
      ),
      data: (f) {
        Widget amount(int v) => AmountDisplay(v, size: AmountSize.small);
        if (!f.hasMoney) {
          return const InfoCard(rows: [KeyValueRow(label: 'חויב', value: 'עוד לא'), KeyValueRow(label: 'שולם', value: 'עוד לא')]);
        }
        final hasDeposit = f.payments.any((p) => p.kind == 'deposit');
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InfoCard(
              rows: [
                KeyValueRow(label: 'חויב', valueWidget: amount(f.billed)),
                KeyValueRow(label: 'שולם', valueWidget: amount(f.paid)),
                if (f.refunded > 0) KeyValueRow(label: 'הוחזר', valueWidget: amount(f.refunded)),
                if (f.due > 0)
                  KeyValueRow(label: 'יתרה לתשלום', valueWidget: StatusBadge(label: '₪${formatAmount(f.due)}', tone: StatusTone.danger, dot: false))
                else if (f.credit > 0)
                  KeyValueRow(label: 'זכות', valueWidget: StatusBadge(label: '₪${formatAmount(f.credit)}', tone: StatusTone.success, dot: false))
                else
                  const KeyValueRow(label: 'יתרה', valueWidget: StatusBadge(label: 'מאוזן', dot: false)),
              ],
            ),
            if (f.payments.isNotEmpty) ...[
              const SizedBox(height: Space.md),
              InfoCard(rows: [for (final p in f.payments) _PaymentRow(payment: p)]),
            ],
            if (hasDeposit) ...[
              const SizedBox(height: Space.sm),
              Text(depositApplicationLabel(f.depositApplication), style: AppText.caption.copyWith(color: c.textSecondary)),
            ],
          ],
        );
      },
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({required this.payment});
  final FinancePayment payment;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final p = payment;
    final counted = p.status == 'verified';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.md),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${paymentKindLabel(p.kind)} · ${paymentMethodLabel(p.method)}', style: AppText.labelMedium.copyWith(color: c.textPrimary)),
                if (p.receivedAt != null) Text(agoText(p.receivedAt!), style: AppText.caption.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
          if (!counted) ...[StatusBadge(label: paymentStatusLabel(p.status), tone: paymentStatusTone(p.status)), const SizedBox(width: Space.sm)],
          AmountDisplay(
            p.amount,
            size: AmountSize.small,
            style: p.kind == 'refund'
                ? AmountStyle.refund
                : (p.status == 'voided' || p.status == 'rejected')
                ? AmountStyle.voided
                : AmountStyle.normal,
          ),
        ],
      ),
    );
  }
}

class _PanelSkeleton extends StatelessWidget {
  const _PanelSkeleton();

  @override
  Widget build(BuildContext context) => ListView(
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.all(Space.lg),
    children: const [AppSkeleton.block(height: 80), SizedBox(height: Space.lg), AppSkeleton.block(height: 180), SizedBox(height: Space.lg), AppSkeleton.block(height: 140)],
  );
}

class _PanelError extends StatelessWidget {
  const _PanelError({required this.error, required this.onRetry, this.onBack});
  final Object error;
  final VoidCallback onRetry;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final e = error is AppError ? error as AppError : AppError.unexpected;
    if (e.code == 'project_not_found') {
      return Center(
        child: AppEmptyState(
          icon: AppIcons.folder,
          title: 'הפרויקט כבר לא קיים',
          description: 'ייתכן שהוא נמחק או שהקישור ישן. רעננו וחזרו לרשימה.',
          actionLabel: 'חזרה לפרויקטים',
          onAction: onBack ?? () => context.go(Paths.projects),
        ),
      );
    }
    return Center(
      child: AppEmptyState(
        icon: AppIcons.alertCircle,
        title: 'לא הצלחנו לטעון את הפרויקט',
        description: e.code == AppError.network.code ? 'אין חיבור לשרת. בדקו את החיבור ונסו שוב.' : 'יש בעיה בחיבור לשרת. נסו שוב.',
        actionLabel: 'ניסיון חוזר',
        onAction: onRetry,
      ),
    );
  }
}

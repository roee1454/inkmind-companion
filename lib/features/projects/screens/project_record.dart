import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_links.dart';
import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../calendar/data/calendar_models.dart' show Appointment, ApptStatus;
import '../../calendar/logic/calendar_format.dart' show ltrRange;
import '../../calendar/state/calendar_state.dart' show relatedAppointmentsProvider;
import '../../calendar/widgets/appointment_table.dart';
import '../../chats/modals/sheet_frame.dart' show showSheet;
import '../../customers/logic/customer_format.dart'
    show dateText, paymentKindLabel, paymentMethodLabel, paymentStatusLabel, paymentStatusTone, phoneDisplay, quoteText, sourceLabel, stageLabel, stageTone;
import '../../customers/state/customers_state.dart' show blacklistOfProvider, customerProvider;
import '../../customers/widgets/blacklist_widgets.dart';
import '../../customers/widgets/health_link.dart';
import '../data/project_models.dart';
import '../logic/project_format.dart';
import '../modals/project_booking_sheet.dart';
import '../modals/project_modals.dart';
import '../state/projects_state.dart';
import '../widgets/project_files.dart';
import '../widgets/project_notices.dart';

/// A project beside the list on a computer: where it stands across the top, its appointments and money as tables, and at
/// the side the pictures, everything it is related to as links, and its details. A phone shows [ProjectPanel]'s cards.
class ProjectRecord extends ConsumerWidget {
  const ProjectRecord({super.key, required this.detail, required this.row, required this.onAction, required this.actions});

  final ProjectDetail detail;

  /// The board's row, once the board is loaded: the artist's name, the source and the conversation.
  final ProjectRow? row;
  final ValueChanged<ProjectAction> onAction;

  /// The main actions, as buttons of the header.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = detail;
    final who = customerLabel(d.customerName, d.customerPhone);
    final staffId = d.primaryStaffId ?? row?.staffId;
    final staffName = row?.staffName;
    final current = d.stage == 'completed' ? projectFunnel.length : projectFunnel.indexOf(d.stage);
    final related = RecordSection(title: 'קשור לפרויקט', child: _Related(detail: d, row: row));
    final details = RecordSection(title: 'פרטים', child: _Details(detail: d, row: row));
    final pictures = d.inspiration.isEmpty && d.closed
        ? null
        : RecordSection(
            title: d.inspiration.isEmpty ? 'תמונות השראה' : 'תמונות השראה (${d.inspiration.length})',
            child: ProjectInspiration(detail: d, wrap: true),
          );
    return AppRefresh(
      onRefresh: () async {
        ref.invalidate(projectDetailProvider(d.id));
        ref.invalidate(projectFinanceProvider(d.id));
        await ref.read(projectBoardProvider.notifier).refresh();
      },
      child: RecordColumns(
        header: RecordHeader(
          title: d.title,
          badges: [StatusBadge(label: stageLabel(d.stage), tone: stageTone(d.stage))],
          details: [
            AppLinkText(who, icon: AppIcons.user, semanticLabel: 'כרטיס הלקוח: $who', onTap: () => AppLinks.customer(context, d.customerId)),
            if (ref.watch(blacklistOfProvider(d.customerId)) != null) const BlacklistBadge(),
            if (staffName != null)
              AppLinkText(staffName, icon: AppIcons.team, semanticLabel: 'המקעקע: $staffName', onTap: staffId == null ? null : () => AppLinks.member(context, staffId)),
          ],
          actions: [
            ...actions,
            if (d.canManage) AppIconButton(icon: AppIcons.more, onPressed: () => showProjectActionsSheet(context, d, onAction), semanticLabel: 'פעולות'),
          ],
        ),
        top: [
          if (d.stage != 'lost')
            StageTrack(
              steps: [
                for (final (i, stage) in projectFunnel.indexed)
                  TimelineStepData(
                    label: stageLabel(stage),
                    date: i < current
                        ? 'בוצע'
                        : i > current
                        ? 'בהמשך'
                        : d.stageChangedAt == null
                        ? 'כרגע'
                        : 'מאז ${shortDate(d.stageChangedAt!)}',
                    state: i < current
                        ? TimelineState.done
                        : i == current
                        ? TimelineState.current
                        : TimelineState.upcoming,
                  ),
              ],
            ),
          ...projectNotices(context, d, onAction: onAction, slim: true),
        ],
        main: [_Appointments(detail: d, staffName: staffName, staffId: staffId), _Money(detail: d)],
        side: [?pictures, related, details],
        // On a laptop the links come first: the pictures would push them off the screen.
        sideStacked: [related, ?pictures, details],
        rest: [
          _Payments(detail: d),
          if (d.receipts.isNotEmpty) RecordSection(title: 'אסמכתאות (${d.receipts.length})', child: ProjectReceipts(detail: d)),
        ],
      ),
    );
  }
}

class _Appointments extends ConsumerWidget {
  const _Appointments({required this.detail, required this.staffName, required this.staffId});
  final ProjectDetail detail;
  final String? staffName;
  final String? staffId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = detail;
    final book = d.canManage && !d.closed ? () => showProjectBooking(context, d) : null;
    if (d.timeline.isEmpty) {
      return RecordSection(
        title: 'תורים',
        child: _Framed(
          child: AppEmptyState(
            icon: AppIcons.calendar,
            title: 'אין עדיין תורים',
            description: 'תורים שייקבעו לפרויקט יופיעו כאן.',
            actionLabel: book == null ? null : 'קביעת תור',
            onAction: book,
          ),
        ),
      );
    }
    // The project knows the appointments and their place in it; who takes each and what it cost come from their own
    // answers, and the table does not wait for them.
    final full = {for (final a in ref.watch(relatedAppointmentsProvider((customerId: null, projectId: d.id, staffId: null, from: null))).value ?? const <Appointment>[]) a.id: a};
    final money = {for (final a in ref.watch(projectFinanceProvider(d.id)).value?.appointments ?? const <FinanceAppt>[]) a.id: a};
    return RecordSection(
      title: 'תורים (${d.timeline.length})',
      actionLabel: book == null ? null : 'קביעת תור',
      onAction: book,
      child: LayoutBuilder(
        builder: (context, box) {
          final roomy = box.maxWidth >= 720;
          return AppointmentTable(
            limit: roomy ? 8 : 4,
            columns: [
              AppointmentColumn.what,
              AppointmentColumn.when,
              if (roomy) AppointmentColumn.artist,
              AppointmentColumn.status,
              AppointmentColumn.price,
            ],
            onClose: d.canManage ? (id) => showCloseSession(context, id) : null,
            menuOf: d.canManage
                ? (l) => [
                    AppMenuEntry(
                      label: 'העברה לפרויקט אחר',
                      icon: AppIcons.folder,
                      onSelected: () => _move(context, d.timeline.firstWhere((a) => a.id == l.id)),
                    ),
                  ]
                : null,
            lines: [
              for (final a in d.timeline) // already newest first (see the repository)
                AppointmentLine(
                  id: a.id,
                  what: apptLabel(a),
                  start: a.start.toLocal(),
                  status: ApptStatus.parse(a.status),
                  waiting: a.awaitingClose(),
                  staffId: full.isEmpty ? staffId : full[a.id]?.staffId,
                  staffName: full.isEmpty ? staffName : full[a.id]?.staffName,
                  price: _price(a, money[a.id]),
                ),
            ],
          );
        },
      ),
    );
  }

  static String? _price(ProjectAppt a, FinanceAppt? f) {
    if (a.status == 'cancelled' || a.status == 'no_show') return null;
    if (f != null && (f.chargeWaived || f.finalPrice == 0)) return 'ללא חיוב';
    if (f?.finalPrice != null) return '₪${formatAmount(f!.finalPrice!)}';
    if (a.kind == 'consultation') return 'ללא חיוב';
    return a.status == 'completed' ? null : 'טרם נקבע';
  }

  Future<void> _move(BuildContext context, ProjectAppt a) async {
    final moved = await showSheet<bool>(context, (_) => MoveAppointmentSheet(detail: detail, appointment: a));
    if (moved == true && context.mounted) AppToast.show(context, 'התור הועבר');
  }
}

/// The project's balance, as figures. The payments behind it are a table of their own ([_Payments]).
class _Money extends ConsumerWidget {
  const _Money({required this.detail});
  final ProjectDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = detail;
    final finance = ref.watch(projectFinanceProvider(d.id));
    final quote = quoteText(d.quoteMin, d.quoteMax);
    String money(int v) => '₪${formatAmount(v)}';
    return RecordSection(
      title: 'כספים',
      actionLabel: 'לדף התשלומים',
      onAction: () => AppLinks.open(context, Paths.payments),
      child: finance.when(
        loading: () => const AppSkeleton.block(height: 68),
        error: (_, _) => AppBanner(
          message: 'לא הצלחנו לטעון את הכספים.',
          tone: FeedbackTone.danger,
          actionLabel: 'ניסיון חוזר',
          onAction: () => ref.invalidate(projectFinanceProvider(d.id)),
        ),
        data: (f) => AppStatRow(
          stats: [
            AppStat('חויב', f.billed == 0 ? 'עוד לא' : money(f.billed)),
            AppStat('שולם', f.paid == 0 ? 'עוד לא' : money(f.paid)),
            if (f.refunded > 0) AppStat('הוחזר', money(f.refunded)),
            if (f.due > 0)
              AppStat('יתרה לתשלום', money(f.due), tone: StatusTone.danger)
            else if (f.credit > 0)
              AppStat('זכות', money(f.credit), tone: StatusTone.success)
            else if (f.hasMoney)
              const AppStat('יתרה', 'מאוזן'),
            AppStat('הצעת המחיר', quote == null ? 'טרם נשלחה' : ltrRange(quote)),
          ],
        ),
      ),
    );
  }
}

class _Payments extends ConsumerWidget {
  const _Payments({required this.detail});
  final ProjectDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final f = ref.watch(projectFinanceProvider(detail.id)).value;
    if (f == null || f.payments.isEmpty) return const SizedBox.shrink();
    Widget soft(String s) => Text(s, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodySmall.copyWith(color: c.textSecondary));
    return RecordSection(
      title: 'תשלומים (${f.payments.length})',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.sm,
        children: [
          AppTable(
            arrows: true,
            columns: const [AppTableColumn('סוג', flex: 5), AppTableColumn('תאריך', flex: 6), AppTableColumn('אמצעי', flex: 5), AppTableColumn('סטטוס', flex: 6), AppTableColumn('סכום', flex: 4)],
            rows: [
              for (final p in f.payments)
                AppTableRow(
                  semanticLabel: '${paymentKindLabel(p.kind)}, ₪${formatAmount(p.amount)}',
                  // A payment has no page of its own: it opens the appointment it was for.
                  onTap: p.appointmentId == null ? null : () => AppLinks.appointment(context, p.appointmentId!),
                  cells: [
                    Text(paymentKindLabel(p.kind), style: AppText.labelMedium.copyWith(color: c.textPrimary)),
                    soft(p.receivedAt == null ? '—' : dateText(p.receivedAt!)),
                    soft(paymentMethodLabel(p.method)),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: StatusBadge(label: paymentStatusLabel(p.status), tone: paymentStatusTone(p.status)),
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: AmountDisplay(
                        p.amount,
                        size: AmountSize.small,
                        style: p.kind == 'refund'
                            ? AmountStyle.refund
                            : p.status == 'voided' || p.status == 'rejected'
                            ? AmountStyle.voided
                            : AmountStyle.normal,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          if (f.payments.any((p) => p.kind == 'deposit')) Text(depositApplicationLabel(f.depositApplication), style: AppText.caption.copyWith(color: c.textSecondary)),
        ],
      ),
    );
  }
}

/// Everything the project leads to, one row each.
class _Related extends ConsumerWidget {
  const _Related({required this.detail, required this.row});
  final ProjectDetail detail;
  final ProjectRow? row;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = detail;
    final who = customerLabel(d.customerName, d.customerPhone);
    final customer = ref.watch(customerProvider(d.customerId)).value;
    final chat = row?.conversationId ?? customer?.chatId;
    final staffId = d.primaryStaffId ?? row?.staffId;
    final now = DateTime.now();
    // The timeline runs newest first: the last one still ahead is the nearest.
    final next = d.timeline.where((a) => (a.status == 'pending' || a.status == 'confirmed') && a.start.isAfter(now)).lastOrNull;
    return AppLinkList(
      rows: [
        AppLinkRow(
          icon: AppIcons.user,
          leading: CustomerAvatar(customerId: d.customerId, initials: rowInitials(d.customerName), size: AvatarSize.small),
          label: 'לקוח',
          value: who,
          detail: d.customerName == null ? null : ltrRange(phoneDisplay(d.customerPhone)),
          onTap: () => AppLinks.customer(context, d.customerId),
        ),
        if (chat != null) AppLinkRow(icon: AppIcons.chat, label: 'שיחה בוואטסאפ', value: 'השיחה עם $who', onTap: () => AppLinks.chat(context, chat)),
        if (staffId != null && row?.staffName != null)
          AppLinkRow(icon: AppIcons.team, label: 'מקעקע', value: row!.staffName!, detail: 'התורים והפרויקטים', onTap: () => AppLinks.member(context, staffId)),
        if (customer != null) healthLinkRow(context, customer),
        if (next != null)
          AppLinkRow(
            icon: AppIcons.calendar,
            label: 'ביומן',
            value: recordWhen(next.start.toLocal()),
            detail: 'התור הבא של הפרויקט',
            onTap: () => AppLinks.calendarDay(context, next.start.toLocal()),
          ),
        for (final o in d.otherProjects)
          AppLinkRow(icon: AppIcons.folder, label: 'פרויקט נוסף של הלקוח', value: o.title, detail: stageLabel(o.stage), onTap: () => AppLinks.project(context, o.id)),
      ],
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.detail, required this.row});
  final ProjectDetail detail;
  final ProjectRow? row;

  @override
  Widget build(BuildContext context) {
    final d = detail;
    final quote = quoteText(d.quoteMin, d.quoteMax);
    final done = d.timeline.where((a) => a.kind == 'session' && a.status == 'completed').length;
    final estimate = d.estimatedSessions;
    final source = sourceLabel(row?.source);
    return InfoCard(
      rows: [
        KeyValueRow(label: 'טווח מחיר', value: quote == null ? 'טרם נשלחה הצעה' : ltrRange(quote)),
        KeyValueRow(label: 'סשנים', value: estimate == null ? (done > 0 ? '$done הושלמו' : 'לא הוערך') : '$done מתוך ~$estimate'),
        if (estimate != null && estimate > 0 && !d.closed && d.stage != 'inquiry')
          Padding(padding: const EdgeInsets.symmetric(vertical: Space.md), child: AppProgressBar(value: (done / estimate).clamp(0.0, 1.0), thick: true)),
        if (row?.staffName == null) const KeyValueRow(label: 'מקעקע', value: 'לא שויך'),
        if (source != null) KeyValueRow(label: 'מקור הפנייה', value: source),
        for (final r in d.reschedules)
          KeyValueRow(label: 'תואם מחדש · ${r.actor}', value: r.from == null || r.to == null ? shortDate(r.at) : '${shortDate(r.from!)} ← ${shortDate(r.to!)}'),
      ],
    );
  }
}

/// A surface like a table's, for a section with nothing in it yet.
class _Framed extends StatelessWidget {
  const _Framed({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      decoration: BoxDecoration(color: c.bgSurface, borderRadius: Radii.circular(Radii.md), border: Border.all(color: c.borderDefault)),
      child: child,
    );
  }
}

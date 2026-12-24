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
import '../../customers/data/customer_models.dart' show Customer;
import '../../customers/logic/customer_format.dart'
    show dateText, paymentKindLabel, paymentMethodLabel, paymentStatusLabel, paymentStatusTone, phoneDisplay, quoteText, sourceLabel, stageLabel, stageTone;
import '../../customers/state/customers_state.dart' show blacklistOfProvider, customerProvider;
import '../../customers/widgets/blacklist_widgets.dart';
import '../../customers/widgets/health_link.dart';
import '../data/project_models.dart';
import '../logic/booking_logic.dart';
import '../logic/project_format.dart';
import '../modals/project_booking_sheet.dart';
import '../modals/project_modals.dart';
import '../state/projects_state.dart';
import '../widgets/project_files.dart';
import '../widgets/project_notices.dart';

/// A project beside the list on a computer: where it stands across the top, its appointments and money as tables, and at
/// the side the pictures, what else it is related to, and its details. The customer, the artist and the conversation are
/// in its head. A phone shows [ProjectPanel]'s cards.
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
    final c = context.colors;
    final d = detail;
    final who = customerLabel(d.customerName, d.customerPhone);
    final staffId = d.primaryStaffId ?? row?.staffId;
    final staffName = row?.staffName;
    final chat = row?.conversationId ?? ref.watch(customerProvider(d.customerId)).value?.chatId;
    final current = d.stage == 'completed' ? projectFunnel.length : projectFunnel.indexOf(d.stage);
    final quiet = AppText.bodySmall.copyWith(color: c.textSecondary);
    final pictures = d.inspiration.isEmpty && d.closed
        ? null
        : RecordSection(
            title: d.inspiration.isEmpty ? 'תמונות השראה' : 'תמונות השראה (${d.inspiration.length})',
            child: ProjectInspiration(detail: d, wrap: true),
          );
    final facts = _details();
    return AppRefresh(
      onRefresh: () async {
        ref.invalidate(projectDetailProvider(d.id));
        ref.invalidate(projectFinanceProvider(d.id));
        await ref.read(projectBoardProvider.notifier).refresh();
      },
      child: RecordColumns(
        header: RecordHeader(
          title: d.title,
          badges: [StatusBadge(label: stageLabel(d.stage), tone: stageTone(d.stage), dot: false)],
          details: [
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: Space.sm,
              children: [
                Flexible(
                  child: AppLinkText(who, icon: AppIcons.user, semanticLabel: 'כרטיס הלקוח: $who', onTap: () => AppLinks.customer(context, d.customerId)),
                ),
                if (d.customerName?.trim().isNotEmpty ?? false) Text(ltrRange(phoneDisplay(d.customerPhone)), maxLines: 1, style: quiet),
              ],
            ),
            if (ref.watch(blacklistOfProvider(d.customerId)) != null) const BlacklistBadge(),
            if (staffName != null)
              AppLinkText(staffName, icon: AppIcons.team, semanticLabel: 'המקעקע: $staffName', onTap: staffId == null ? null : () => AppLinks.member(context, staffId))
            else if (row != null)
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  AppGlyphIcon(AppIcons.team, size: 16, color: c.iconSecondary),
                  Text('לא שויך מקעקע', style: quiet),
                ],
              ),
            if (chat != null) AppLinkText('שיחה בוואטסאפ', icon: AppIcons.chat, semanticLabel: 'השיחה עם $who', onTap: () => AppLinks.chat(context, chat)),
          ],
          actions: [
            ...actions,
            if (d.canManage)
              AppMenuButton(
                entries: projectMenu(d, onAction),
                builder: (_, toggle) => AppIconButton(icon: AppIcons.moreVertical, onPressed: toggle, semanticLabel: 'פעולות'),
              ),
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
          ...projectBanners(d),
        ],
        main: [_Appointments(detail: d, staffName: staffName, staffId: staffId, onAction: onAction), _Money(detail: d)],
        side: [
          ?pictures,
          if (_Related.any(ref, d)) RecordSection(title: 'קשור לפרויקט', child: _Related(detail: d)),
          if (facts.isNotEmpty) RecordSection(title: 'פרטים', child: InfoCard(rows: facts)),
        ],
      ),
    );
  }

  /// What no other part of the page says.
  List<Widget> _details() {
    final d = detail;
    final done = sessionsDone(d);
    final source = sourceLabel(row?.source);
    return [
      // With an estimate the progress stands over the appointments, and the banner between two sessions counts them itself.
      if (d.estimatedSessions == null && nextStepOf(d)?.kind != NextStepKind.between) _Fact('סשנים', done > 0 ? '$done הושלמו' : 'לא הוערך'),
      if (source != null) _Fact('מקור הפנייה', source),
      for (final r in d.reschedules)
        _Fact('תואם מחדש · ${r.actor}', r.from == null || r.to == null ? shortDate(r.at) : '${shortDate(r.from!)} ← ${shortDate(r.to!)}'),
    ];
  }
}

/// A fact in the narrow column at the side: what it is, which gives way when it is long (a person's name), and the value.
class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 42),
      child: Row(
        children: [
          Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodySmall.copyWith(color: c.textSecondary))),
          const SizedBox(width: Space.md),
          Text(value, style: AppText.labelMedium.copyWith(color: c.textPrimary)),
        ],
      ),
    );
  }
}

class _Appointments extends ConsumerWidget {
  const _Appointments({required this.detail, required this.staffName, required this.staffId, required this.onAction});
  final ProjectDetail detail;
  final String? staffName;
  final String? staffId;
  final ValueChanged<ProjectAction> onAction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = detail;
    final attach = d.canManage && !d.closed && d.attachable.isNotEmpty ? _AttachNote(detail: d, onTap: () => onAction(ProjectAction.attach)) : null;
    final book = d.canManage && !d.closed ? () => showProjectBooking(context, d) : null;
    if (d.timeline.isEmpty) {
      return RecordSection(
        title: 'תורים',
        beside: _progress(),
        child: Column(
          children: [
            AppEmptyState(
              icon: AppIcons.calendar,
              title: 'אין עדיין תורים',
              description: 'תורים שייקבעו לפרויקט יופיעו כאן.',
              actionLabel: book == null ? null : 'קביעת תור',
              onAction: book,
            ),
            ?attach,
          ],
        ),
      );
    }
    // The project knows the appointments and their place in it; who takes each and what it cost come from their own
    // answers, and the table does not wait for them.
    final full = {for (final a in ref.watch(relatedAppointmentsProvider((customerId: null, projectId: d.id, staffId: null, from: null))).value ?? const <Appointment>[]) a.id: a};
    final money = {for (final a in ref.watch(projectFinanceProvider(d.id)).value?.appointments ?? const <FinanceAppt>[]) a.id: a};
    return RecordSection(
      title: 'תורים (${d.timeline.length})',
      beside: _progress(),
      actionLabel: book == null ? null : 'קביעת תור',
      onAction: book,
      child: LayoutBuilder(
        builder: (context, box) {
          final roomy = box.maxWidth >= 720;
          final table = AppointmentTable(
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
          return attach == null ? table : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [table, attach]);
        },
      ),
    );
  }

  /// How far the project is, when somebody estimated it. Between two sessions the banner says it.
  Widget? _progress() {
    final d = detail;
    final estimate = d.estimatedSessions;
    if (estimate == null || estimate <= 0 || nextStepOf(d)?.kind == NextStepKind.between) return null;
    final done = sessionsDone(d);
    return _Progress('$done מתוך ~$estimate סשנים', value: d.closed || d.stage == 'inquiry' ? null : (done / estimate).clamp(0.0, 1.0));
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

/// How many sessions are done, after a short bar of the same thing where there is room for one.
class _Progress extends StatelessWidget {
  const _Progress(this.text, {required this.value});
  final String text;

  /// 0 to 1; null leaves the bar out (a project that is over).
  final double? value;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Space.sm,
      children: [
        if (value != null && box.maxWidth >= 180) SizedBox(width: 64, child: AppProgressBar(value: value!)),
        Flexible(
          child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodySmall.copyWith(color: context.colors.textSecondary)),
        ),
      ],
    ),
  );
}

/// Under the appointments: the customer has others, filed under another project.
class _AttachNote extends StatelessWidget {
  const _AttachNote({required this.detail, required this.onTap});
  final ProjectDetail detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final n = detail.attachable.length;
    return Padding(
      padding: const EdgeInsets.only(top: Space.md),
      child: Row(
        spacing: Space.sm,
        children: [
          AppGlyphIcon(AppIcons.link, size: 18, color: c.iconSecondary),
          Flexible(
            child: Text(
              'ל${customerLabel(detail.customerName, detail.customerPhone)} יש ${n == 1 ? 'תור אחד שרשום' : '$n תורים שרשומים'} בפרויקט אחר.',
              style: AppText.bodySmall.copyWith(color: c.textSecondary),
            ),
          ),
          AppLinkText('שיוך תור לכאן', onTap: onTap),
        ],
      ),
    );
  }
}

/// The project's balance as figures, the payments behind it and the receipts the customer sent.
class _Money extends ConsumerWidget {
  const _Money({required this.detail});
  final ProjectDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final d = detail;
    final finance = ref.watch(projectFinanceProvider(d.id));
    final f = finance.value;
    return RecordSection(
      title: 'כספים',
      actionLabel: 'לדף התשלומים',
      onAction: () => AppLinks.open(context, Paths.payments),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          finance.when(
            loading: () => const _FiguresSkeleton(),
            error: (_, _) => AppBanner(
              message: 'לא הצלחנו לטעון את הכספים.',
              tone: FeedbackTone.danger,
              actionLabel: 'ניסיון חוזר',
              onAction: () => ref.invalidate(projectFinanceProvider(d.id)),
            ),
            data: _figures,
          ),
          if (f != null && f.payments.isNotEmpty) ...[
            const SizedBox(height: Space.sm),
            _PaymentTable(payments: f.payments),
            if (f.payments.any((p) => p.kind == 'deposit'))
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 10, top: Space.xs),
                child: Text(depositApplicationLabel(f.depositApplication), style: AppText.bodySmall.copyWith(color: c.textSecondary)),
              ),
          ],
          if (d.receipts.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text('אסמכתאות (${d.receipts.length})', style: AppText.labelLarge.copyWith(color: c.textSecondary)),
            const SizedBox(height: Space.xs),
            ProjectReceipts(detail: d),
          ],
        ],
      ),
    );
  }

  Widget _figures(ProjectFinance f) {
    final quote = quoteText(detail.quoteMin, detail.quoteMax);
    String money(int v) => '₪${formatAmount(v)}';
    return AppStatRow(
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
    );
  }
}

/// The figures while they load, in tiles of the same height.
class _FiguresSkeleton extends StatelessWidget {
  const _FiguresSkeleton();

  @override
  Widget build(BuildContext context) => Row(
    spacing: Space.md,
    children: [
      for (var i = 0; i < 4; i++)
        Expanded(
          child: Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: Space.md),
            decoration: BoxDecoration(color: context.inset, borderRadius: Radii.circular(Radii.inner)),
            child: const FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Space.sm,
                children: [AppSkeleton(width: 48, height: 11), AppSkeleton(width: 80, height: 18)],
              ),
            ),
          ),
        ),
    ],
  );
}

class _PaymentTable extends StatelessWidget {
  const _PaymentTable({required this.payments});
  final List<FinancePayment> payments;

  /// Under this width a payment takes two lines: what and how much, then when, how and its state.
  static const double _oneLineFrom = 540;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final c = context.colors;
      final short = box.maxWidth < _oneLineFrom;
      Widget soft(String s) => Text(s, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodySmall.copyWith(color: c.textSecondary));
      Widget kind(FinancePayment p) => Text(paymentKindLabel(p.kind), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelMedium.copyWith(color: c.textPrimary));
      Widget status(FinancePayment p) => StatusBadge(label: paymentStatusLabel(p.status), tone: paymentStatusTone(p.status), dot: false);
      // A sum that is longer than its column shrinks: half a sum of money is a wrong one.
      Widget amount(FinancePayment p) => FittedBox(
        fit: BoxFit.scaleDown,
        child: AmountDisplay(
          p.amount,
          size: AmountSize.small,
          style: p.kind == 'refund'
              ? AmountStyle.refund
              : p.status == 'voided' || p.status == 'rejected'
              ? AmountStyle.voided
              : AmountStyle.normal,
        ),
      );
      Widget start(Widget child) => Align(alignment: AlignmentDirectional.centerStart, child: child);
      final date = [for (final p in payments) p.receivedAt == null ? null : dateText(p.receivedAt!)];
      return AppTable(
        arrows: true,
        showHeader: !short,
        columns: short
            ? const [AppTableColumn('תשלום', flex: 5), AppTableColumn('סכום', flex: 4)]
            : const [AppTableColumn('סוג', flex: 5), AppTableColumn('תאריך', flex: 6), AppTableColumn('אמצעי', flex: 6), AppTableColumn('סטטוס', flex: 7), AppTableColumn('סכום', flex: 5)],
        rows: [
          for (final (i, p) in payments.indexed)
            AppTableRow(
              semanticLabel: '${paymentKindLabel(p.kind)}, ₪${formatAmount(p.amount)}',
              // A payment has no page of its own: it opens the appointment it was for.
              onTap: p.appointmentId == null ? null : () => AppLinks.appointment(context, p.appointmentId!),
              cells: short
                  ? [
                      AppTableStack(kind(p), soft([paymentMethodLabel(p.method), ?date[i]].join(' · '))),
                      AppTableStack(amount(p), status(p), atEnd: true),
                    ]
                  : [kind(p), soft(date[i] ?? '—'), soft(paymentMethodLabel(p.method)), start(status(p)), start(amount(p))],
            ),
        ],
      );
    },
  );
}

/// What the project leads to besides the people in its head: the health declaration, its next appointment in the calendar
/// and the customer's other projects.
class _Related extends ConsumerWidget {
  const _Related({required this.detail});
  final ProjectDetail detail;

  /// Whether there is anything to list.
  static bool any(WidgetRef ref, ProjectDetail d) =>
      d.otherProjects.isNotEmpty || _next(d) != null || !ref.watch(customerProvider(d.customerId)).hasError;

  /// The timeline runs newest first: the last one still ahead is the nearest.
  static ProjectAppt? _next(ProjectDetail d) {
    final now = DateTime.now();
    return d.timeline.where((a) => (a.status == 'pending' || a.status == 'confirmed') && a.start.isAfter(now)).lastOrNull;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = detail;
    final customer = ref.watch(customerProvider(d.customerId));
    final next = _next(d);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (customer.isLoading && !customer.hasValue) const Padding(padding: EdgeInsets.symmetric(vertical: Space.sm), child: AppSkeleton(height: 40, radius: Radii.md)),
        AppLinkList(
          rows: [
            if (customer.value case final person?) _health(context, person),
            if (next != null)
              AppLinkRow(
                icon: AppIcons.calendar,
                value: 'התור הבא ביומן',
                detail: recordWhen(next.start.toLocal()),
                onTap: () => AppLinks.calendarDay(context, next.start.toLocal()),
              ),
            for (final o in d.otherProjects)
              AppLinkRow(icon: AppIcons.folder, value: o.title, detail: 'פרויקט נוסף של הלקוח · ${stageLabel(o.stage)}', onTap: () => AppLinks.project(context, o.id)),
          ],
        ),
      ],
    );
  }

  /// The customer's declaration in two lines: a signed one says so in its name, and any other says under it where it stands.
  static AppLinkRow _health(BuildContext context, Customer customer) {
    final r = healthLinkRow(context, customer);
    return AppLinkRow(
      icon: r.icon,
      value: customer.healthSigned ? 'הצהרת בריאות ${r.value}' : 'הצהרת בריאות',
      detail: customer.healthSigned ? r.detail : [r.value, ?r.detail].join(' · '),
      onTap: r.onTap,
    );
  }
}

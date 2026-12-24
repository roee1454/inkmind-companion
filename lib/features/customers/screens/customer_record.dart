import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/device_apis.dart';
import '../../../core/routing/app_links.dart';
import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../calendar/data/calendar_models.dart' show Appointment, CalCustomer;
import '../../calendar/logic/calendar_format.dart' show dateOnly, ltrRange;
import '../../calendar/modals/calendar_sheet_frame.dart' show showCalSheet;
import '../../calendar/modals/new_appointment_wizard.dart' show NewAppointmentSheet;
import '../../calendar/state/calendar_state.dart' show relatedAppointmentsProvider;
import '../../calendar/widgets/appointment_table.dart';
import '../../parked_questions/data/parked_question_models.dart' show ParkedQuestion;
import '../../parked_questions/state/parked_questions_state.dart' show parkedQuestionsProvider;
import '../../projects/modals/project_modals.dart' show showCloseSession;
import '../../projects/widgets/project_table.dart';
import '../data/customer_models.dart';
import '../logic/customer_format.dart';
import '../modals/blacklist_modals.dart';
import '../modals/customer_modals.dart';
import '../state/customers_state.dart';
import '../widgets/blacklist_widgets.dart';
import '../widgets/customer_widgets.dart';

/// A customer beside the list on a computer: who they are and how to reach them in the head, their projects, appointments and
/// money as tables, and at the side the health declaration and what else they lead to. A phone shows [CustomerCard]'s cards.
class CustomerRecord extends ConsumerWidget {
  const CustomerRecord({super.key, required this.customer, required this.onChat});

  final Customer customer;

  /// Opens the conversation, or starts one.
  final VoidCallback onChat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final p = customer;
    final email = p.email?.trim() ?? '';
    final source = sourceLabel(p.source);
    final device = ref.watch(deviceApisProvider);
    Widget fact(String s, {bool missing = false}) =>
        Text(s, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodySmall.copyWith(color: missing ? c.textTertiary : c.textSecondary));
    final menu = [
      if (device.canShare)
        AppMenuEntry(
          label: 'שיתוף פרטי הלקוח',
          icon: AppIcons.share,
          onSelected: () {
            final (title, text) = customerToShare(p);
            device.share(title: title, text: text);
          },
        ),
      if (!p.blacklisted) AppMenuEntry(label: 'סימון כלקוח מושחר', icon: AppIcons.warning, danger: true, onSelected: () => showBlacklistSheet(context, customerId: p.id)),
    ];
    final related = _related(context, ref, p);
    // Its place is kept while the page's other answers are on their way, so the declaration does not jump to half its width.
    bool first(AsyncValue<Object?> v) => v.isLoading && !v.hasValue && !v.hasError;
    final waiting = first(ref.watch(customerOverviewProvider(p.id))) || first(ref.watch(relatedAppointmentsProvider(_appointmentsOf(p.id))));
    return AppRefresh(
      onRefresh: () async {
        ref.invalidate(customerProvider(p.id));
        ref.invalidate(customerOverviewProvider(p.id));
        ref.invalidate(relatedAppointmentsProvider(_appointmentsOf(p.id)));
      },
      child: RecordColumns(
        header: RecordHeader(
          leading: AppAvatar(initials: p.hasName ? initialsOf(p.displayName) : null, colorKey: p.id, size: AvatarSize.large, blackened: p.blacklisted),
          title: p.hasName ? p.displayName : ltrRange(phoneDisplay(p.phone)),
          titleLines: 3,
          badges: [
            if (p.blacklisted) const BlacklistBadge(),
            LifecycleBadge(p.lifecycle, dot: false),
            if (p.isVip) const StatusBadge(label: 'VIP', tone: StatusTone.warning, dot: false),
          ],
          details: [
            if (p.hasName) fact(ltrRange(phoneDisplay(p.phone))),
            email.isEmpty ? fact('אימייל לא הוזן', missing: true) : fact(ltrRange(email)),
            source == null ? fact('מקור לא ידוע', missing: true) : fact('מקור: $source'),
            fact('לקוח מאז ${dateText(p.createdAt)}'),
          ],
          actions: [
            AppButton(label: 'עריכה', icon: AppIcons.edit, style: AppButtonStyle.secondary, size: AppButtonSize.small, onPressed: () => showCustomerFormSheet(context, customer: p)),
            AppButton(label: p.hasChat ? 'פתיחת שיחה' : 'שיחה חדשה', icon: AppIcons.chat, size: AppButtonSize.small, onPressed: onChat),
            if (menu.isNotEmpty)
              AppMenuButton(
                entries: menu,
                builder: (_, toggle) => AppIconButton(icon: AppIcons.moreVertical, onPressed: toggle, semanticLabel: 'פעולות'),
              ),
          ],
        ),
        top: [if (p.blacklisted) BlacklistBlock(customer: p)],
        main: [_Projects(customerId: p.id)],
        side: [
          _Health(customer: p),
          if (related.isNotEmpty || waiting)
            RecordSection(title: 'קשור ללקוח', child: related.isEmpty ? const _LinesSkeleton(titled: false) : AppLinkList(rows: related)),
        ],
        rest: [_Appointments(customer: p), _Money(customerId: p.id)],
      ),
    );
  }
}

/// The record while the customer loads, in its own shape.
class CustomerRecordSkeleton extends StatelessWidget {
  const CustomerRecordSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const RecordColumns(
    header: Row(
      spacing: Space.lg,
      children: [
        AppSkeleton.circle(size: 56),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [AppSkeleton(width: 160, height: 22), AppSkeleton.line(width: 240)],
          ),
        ),
      ],
    ),
    main: [_LinesSkeleton()],
    side: [_LinesSkeleton(lines: 2), _LinesSkeleton(lines: 2)],
    rest: [_LinesSkeleton(lines: 3)],
  );
}

/// A part of the page while it loads: its title, when the page itself is loading too, and lines as high as a table's.
class _LinesSkeleton extends StatelessWidget {
  const _LinesSkeleton({this.lines = 2, this.titled = true});
  final int lines;
  final bool titled;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (titled) const Padding(padding: EdgeInsets.only(bottom: Space.md), child: AppSkeleton(width: 96, height: 18)),
      for (var i = 0; i < lines; i++)
        Container(
          height: AppTable.lineExtent,
          decoration: BoxDecoration(border: Border(top: BorderSide(color: context.colors.borderHair))),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: Space.lg,
            children: [Flexible(child: AppSkeleton.line(width: 140)), Flexible(child: AppSkeleton.line(width: 90))],
          ),
        ),
    ],
  );
}

({String? customerId, String? projectId, String? staffId, DateTime? from}) _appointmentsOf(String customerId) =>
    (customerId: customerId, projectId: null, staffId: null, from: null);

/// What a table says while there is nothing in it.
class _Empty extends StatelessWidget {
  const _Empty(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(text, style: AppText.bodySmall.copyWith(color: context.colors.textSecondary));
}

class _Failed extends StatelessWidget {
  const _Failed(this.message, this.onRetry);
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => AppBanner(message: message, tone: FeedbackTone.danger, actionLabel: 'ניסיון חוזר', onAction: onRetry);
}

class _Projects extends ConsumerWidget {
  const _Projects({required this.customerId});
  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(customerOverviewProvider(customerId));
    final n = overview.value?.projects.length ?? 0;
    return RecordSection(
      title: n == 0 ? 'פרויקטים' : 'פרויקטים ($n)',
      child: overview.when(
        loading: () => const _LinesSkeleton(titled: false),
        error: (_, _) => _Failed('לא הצלחנו לטעון את הפרויקטים והכספים.', () => ref.invalidate(customerOverviewProvider(customerId))),
        data: (o) => o.projects.isEmpty
            ? const _Empty('אין פרויקטים עדיין.')
            : ProjectTable(
                limit: 5,
                columns: const [ProjectColumn.title, ProjectColumn.stage, ProjectColumn.sessions, ProjectColumn.next, ProjectColumn.balance],
                lines: [for (final p in o.projects) ProjectLine.ofCustomer(p)],
              ),
      ),
    );
  }
}

class _Appointments extends ConsumerWidget {
  const _Appointments({required this.customer});
  final Customer customer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = customer;
    final to = _appointmentsOf(p.id);
    final appointments = ref.watch(relatedAppointmentsProvider(to));
    final titles = {for (final x in ref.watch(customerOverviewProvider(p.id)).value?.projects ?? const <CustomerProject>[]) x.id: x.title};
    final now = DateTime.now();
    final n = appointments.value?.length ?? 0;
    return RecordSection(
      title: n == 0 ? 'תורים' : 'תורים ($n)',
      actionLabel: 'תור חדש',
      onAction: () => showCalSheet<void>(
        context,
        NewAppointmentSheet(day: dateOnly(now), customer: CalCustomer(id: p.id, name: p.displayName, phone: p.phone)),
      ),
      child: appointments.when(
        loading: () => const _LinesSkeleton(lines: 3, titled: false),
        error: (_, _) => _Failed('לא הצלחנו לטעון את התורים.', () => ref.invalidate(relatedAppointmentsProvider(to))),
        data: (all) => all.isEmpty
            ? const _Empty('אין תורים עדיין.')
            : LayoutBuilder(
                builder: (context, box) {
                  final roomy = box.maxWidth >= 720;
                  return AppointmentTable(
                    limit: roomy ? 6 : 4,
                    columns: [
                      AppointmentColumn.what,
                      AppointmentColumn.when,
                      AppointmentColumn.project,
                      if (roomy) AppointmentColumn.artist,
                      AppointmentColumn.status,
                    ],
                    onClose: (id) => showCloseSession(context, id),
                    lines: [for (final a in all) AppointmentLine.of(a, now: now, projectTitle: titles[a.projectId])],
                  );
                },
              ),
      ),
    );
  }
}

/// What was paid and what is owed as figures, and the payments behind them.
class _Money extends ConsumerWidget {
  const _Money({required this.customerId});
  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(customerOverviewProvider(customerId));
    final o = overview.value;
    // The projects' section already says that this answer failed.
    if (o == null && overview.hasError) return const SizedBox.shrink();
    String money(int v) => '₪${shekels(v)}';
    final t = o?.totals;
    return RecordSection(
      title: 'כספים',
      actionLabel: 'לדף התשלומים',
      onAction: () => AppLinks.open(context, Paths.payments),
      child: o == null || t == null
          ? const AppStatRowSkeleton()
          : o.payments.isEmpty && t.paid == 0 && t.due == 0 && t.credit == 0 && t.awaitingVerification == 0
          ? const _Empty('אין תשלומים עדיין.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.sm,
              children: [
                AppStatRow(
                  stats: [
                    AppStat('שולם', money(t.paid)),
                    AppStat('יתרה לתשלום', money(t.due), tone: t.due > 0 ? StatusTone.danger : StatusTone.neutral),
                    AppStat('זיכוי', money(t.credit), tone: t.credit > 0 ? StatusTone.success : StatusTone.neutral),
                    AppStat('ממתין לאימות', money(t.awaitingVerification), tone: t.awaitingVerification > 0 ? StatusTone.warning : StatusTone.neutral),
                  ],
                ),
                if (o.payments.isNotEmpty) _Payments(payments: o.payments),
              ],
            ),
    );
  }
}

class _Payments extends StatefulWidget {
  const _Payments({required this.payments});
  final List<CustomerPayment> payments;

  @override
  State<_Payments> createState() => _PaymentsState();
}

class _PaymentsState extends State<_Payments> {
  static const _limit = 6;

  /// Under this width a payment takes two lines: what and how much, then when, for what and its state.
  static const double _columnsFrom = 540;
  bool _all = false;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) => _table(context, short: box.maxWidth < _columnsFrom));

  Widget _table(BuildContext context, {required bool short}) {
    final c = context.colors;
    final payments = widget.payments;
    final cut = !_all && payments.length > _limit + 1;
    bool dead(CustomerPayment p) => p.status == 'voided' || p.status == 'rejected';
    Widget start(Widget child) => Align(alignment: AlignmentDirectional.centerStart, child: child);
    Widget kind(CustomerPayment p) => Text(
      '${paymentKindLabel(p.kind)} · ${paymentMethodLabel(p.method)}',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppText.labelMedium.copyWith(color: dead(p) ? c.textTertiary : c.textPrimary),
    );
    Widget date(CustomerPayment p) =>
        Text(p.receivedAt == null ? '—' : dateText(p.receivedAt!), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodySmall.copyWith(color: c.textSecondary));
    Widget project(CustomerPayment p) => AppLinkText(p.projectTitle, onTap: () => AppLinks.project(context, p.projectId));
    Widget status(CustomerPayment p) => StatusBadge(label: paymentStatusLabel(p.status), tone: paymentStatusTone(p.status), dot: false);
    // A sum that is longer than its column shrinks: half a sum of money is a wrong one.
    Widget amount(CustomerPayment p) => FittedBox(
      fit: BoxFit.scaleDown,
      child: AmountDisplay(
        p.amount,
        size: AmountSize.small,
        style: dead(p)
            ? AmountStyle.voided
            : p.kind == 'refund'
            ? AmountStyle.refund
            : AmountStyle.normal,
      ),
    );
    return AppTable(
      showHeader: !short,
      columns: short
          ? const [AppTableColumn('תשלום', flex: 3), AppTableColumn('סכום', flex: 2)]
          : const [AppTableColumn('סוג', flex: 8), AppTableColumn('תאריך', flex: 5), AppTableColumn('פרויקט', flex: 8), AppTableColumn('סטטוס', flex: 6), AppTableColumn('סכום', flex: 4)],
      rows: [
        for (final p in cut ? payments.take(_limit) : payments)
          AppTableRow(
            cells: short
                ? [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: Space.xs,
                      children: [kind(p), if (p.receivedAt != null) date(p), project(p)],
                    ),
                    AppTableStack(amount(p), status(p), atEnd: true),
                  ]
                : [kind(p), date(p), start(project(p)), start(status(p)), start(amount(p))],
          ),
      ],
      footer: cut ? AppLinkText('עוד ${payments.length - _limit} תשלומים', onTap: () => setState(() => _all = true)) : null,
    );
  }
}

/// The declaration at a glance: its state, what the artist must be careful with, and every answer a click away.
class _Health extends StatelessWidget {
  const _Health({required this.customer});
  final Customer customer;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final p = customer;
    final n = p.healthAnswers.length;
    const title = 'הצהרת בריאות';
    // Nothing was filled in: the page says what that stops.
    if (!p.healthSigned && n == 0) {
      return const RecordSection(title: title, child: AppBanner(message: healthMissing, tone: FeedbackTone.warning, icon: AppIcons.shield));
    }
    final (state, tone) = healthState(p);
    final careful = p.healthAnswers.where((a) => a.alert).length;
    Widget words(String label, String? value) {
      final v = value?.trim() ?? '';
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
            Text(v.isEmpty ? 'לא צוינו' : v, style: AppText.labelMedium.copyWith(color: v.isEmpty ? c.textTertiary : c.textPrimary)),
          ],
        ),
      );
    }

    return RecordSection(
      title: title,
      beside: p.healthDate == null ? null : Text(dateText(p.healthDate!), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
      atEnd: StatusBadge(label: state, tone: tone, dot: false),
      child: InfoCard(
        rows: [
          words('אלרגיות', p.allergies),
          if ((p.medicalNotes?.trim() ?? '').isNotEmpty) words('הערות רפואיות', p.medicalNotes),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Row(
              spacing: Space.md,
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: AppLinkText(n > 0 ? 'כל $n התשובות' : 'ההצהרה המלאה', onTap: () => showHealthDeclarationSheet(context, p)),
                  ),
                ),
                if (careful > 0) StatusBadge(label: careful == 1 ? 'תשובה אחת לבדוק' : '$careful תשובות לבדוק', tone: StatusTone.warning, dot: false),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// What else the customer leads to, besides the conversation, which has the page's main button.
List<AppLinkRow> _related(BuildContext context, WidgetRef ref, Customer p) {
  final question = [for (final q in ref.watch(parkedQuestionsProvider).value ?? const <ParkedQuestion>[]) if (q.customerId == p.id && q.waiting) q].firstOrNull;
  final now = DateTime.now();
  final all = ref.watch(relatedAppointmentsProvider(_appointmentsOf(p.id))).value ?? const <Appointment>[];
  // Newest first: the last one still ahead is the nearest.
  final next = all.where((a) => a.isOpen && a.start.isAfter(now)).lastOrNull;
  final artists = <String, String>{
    for (final x in ref.watch(customerOverviewProvider(p.id)).value?.projects ?? const <CustomerProject>[])
      if (x.staffId != null && x.staffName != null) x.staffId!: x.staffName!,
    for (final a in all)
      if (a.staffId != null && a.staffName != null) a.staffId!: a.staffName!,
  };
  return [
    if (question != null)
      AppLinkRow(icon: AppIcons.helpCircle, value: 'שאלה שמחכה לתשובה', detail: question.question, onTap: () => AppLinks.chat(context, question.conversationId)),
    if (next != null)
      AppLinkRow(icon: AppIcons.calendar, value: 'התור הבא ביומן', detail: '${recordWhen(next.start)} · ${next.what}', onTap: () => AppLinks.calendarDay(context, next.start)),
    for (final a in artists.entries)
      AppLinkRow(
        icon: AppIcons.team,
        leading: AppAvatar(initials: initialsOf(a.value), colorKey: a.key, size: AvatarSize.small),
        value: a.value,
        detail: 'מקעקע',
        onTap: () => AppLinks.member(context, a.key),
      ),
  ];
}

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

/// A customer beside the list on a computer: their projects, appointments and payments as tables, and at the side the
/// health declaration, everything they are related to as links, and their details. A phone shows [CustomerCard]'s cards.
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
    final device = ref.watch(deviceApisProvider);
    Widget fact(String s) => Text(s, style: AppText.bodySmall.copyWith(color: c.textSecondary));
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
          badges: [
            if (p.blacklisted) const BlacklistBadge(),
            LifecycleBadge(p.lifecycle),
            if (p.isVip) const StatusBadge(label: 'VIP', tone: StatusTone.warning, dot: false),
          ],
          details: [
            if (p.hasName) fact(ltrRange(phoneDisplay(p.phone))),
            if (email.isNotEmpty) fact(ltrRange(email)),
            fact('לקוח מאז ${monthYear(p.createdAt)}'),
          ],
          actions: [
            AppButton(label: 'עריכה', icon: AppIcons.edit, style: AppButtonStyle.tertiary, size: AppButtonSize.small, onPressed: () => showCustomerFormSheet(context, customer: p)),
            AppButton(
              label: 'תור חדש',
              icon: AppIcons.calendar,
              style: AppButtonStyle.tertiary,
              size: AppButtonSize.small,
              onPressed: () => showCalSheet<void>(
                context,
                NewAppointmentSheet(day: dateOnly(DateTime.now()), customer: CalCustomer(id: p.id, name: p.displayName, phone: p.phone)),
              ),
            ),
            AppButton(label: p.hasChat ? 'פתיחת שיחה' : 'שיחה חדשה', icon: AppIcons.chat, size: AppButtonSize.small, onPressed: onChat),
            if (device.canShare)
              AppIconButton(
                icon: AppIcons.share,
                semanticLabel: 'שיתוף פרטי הלקוח',
                onPressed: () => device.share(title: p.name, text: '${p.name}\n${phoneDisplay(p.phone)}'),
              ),
          ],
        ),
        top: [if (p.blacklisted) BlacklistBlock(customer: p)],
        main: [_Projects(customerId: p.id), _Appointments(customerId: p.id), _Money(customerId: p.id)],
        side: [
          RecordSection(title: 'הצהרת בריאות', child: _Health(customer: p)),
          _Related(customer: p),
          RecordSection(title: 'פרטים', child: _Details(customer: p)),
          // A rare step, so it waits quietly under everything there is to read.
          if (!p.blacklisted)
            AppButton(
              label: 'סימון כלקוח מושחר',
              icon: AppIcons.warning,
              style: AppButtonStyle.tertiary,
              expand: true,
              onPressed: () => showBlacklistSheet(context, customerId: p.id),
            ),
        ],
        rest: [_Payments(customerId: p.id)],
      ),
    );
  }
}

({String? customerId, String? projectId, String? staffId, DateTime? from}) _appointmentsOf(String customerId) =>
    (customerId: customerId, projectId: null, staffId: null, from: null);

/// What a table says while there is nothing in it.
class _Empty extends StatelessWidget {
  const _Empty(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(text, style: AppText.bodySmall.copyWith(color: context.colors.textTertiary));
}

class _Failed extends StatelessWidget {
  const _Failed(this.message, this.onRetry);
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => AppBanner(message: message, tone: FeedbackTone.danger, quiet: true, actionLabel: 'ניסיון חוזר', onAction: onRetry);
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
        loading: () => const AppSkeleton.block(height: 112),
        error: (_, _) => _Failed('לא הצלחנו לטעון את הפרויקטים והכסף.', () => ref.invalidate(customerOverviewProvider(customerId))),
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
  const _Appointments({required this.customerId});
  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final to = _appointmentsOf(customerId);
    final appointments = ref.watch(relatedAppointmentsProvider(to));
    final titles = {for (final p in ref.watch(customerOverviewProvider(customerId)).value?.projects ?? const <CustomerProject>[]) p.id: p.title};
    final now = DateTime.now();
    final n = appointments.value?.length ?? 0;
    return RecordSection(
      title: n == 0 ? 'תורים' : 'תורים ($n)',
      child: appointments.when(
        loading: () => const AppSkeleton.block(height: 168),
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

class _Money extends ConsumerWidget {
  const _Money({required this.customerId});
  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(customerOverviewProvider(customerId));
    final t = overview.value?.totals;
    // The projects' section already says that this answer failed.
    if (t == null && overview.hasError) return const SizedBox.shrink();
    String money(int v) => '₪${shekels(v)}';
    return RecordSection(
      title: 'כסף',
      actionLabel: 'לדף התשלומים',
      onAction: () => AppLinks.open(context, Paths.payments),
      child: t == null
          ? const AppSkeleton.block(height: 68)
          : AppStatRow(
              stats: [
                AppStat('שולם', money(t.paid)),
                AppStat('יתרה לתשלום', money(t.due), tone: t.due > 0 ? StatusTone.danger : StatusTone.neutral),
                AppStat('זיכוי', money(t.credit), tone: t.credit > 0 ? StatusTone.success : StatusTone.neutral),
                AppStat('ממתין לאימות', money(t.awaitingVerification), tone: t.awaitingVerification > 0 ? StatusTone.warning : StatusTone.neutral),
              ],
            ),
    );
  }
}

class _Payments extends ConsumerStatefulWidget {
  const _Payments({required this.customerId});
  final String customerId;

  @override
  ConsumerState<_Payments> createState() => _PaymentsState();
}

class _PaymentsState extends ConsumerState<_Payments> {
  static const _limit = 6;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final payments = ref.watch(customerOverviewProvider(widget.customerId)).value?.payments ?? const <CustomerPayment>[];
    if (payments.isEmpty) return const SizedBox.shrink();
    final cut = !_all && payments.length > _limit + 1;
    Widget soft(String s) => Text(s, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodySmall.copyWith(color: c.textSecondary));
    Widget start(Widget child) => Align(alignment: AlignmentDirectional.centerStart, child: child);
    return RecordSection(
      title: 'תשלומים (${payments.length})',
      child: AppTable(
        columns: const [AppTableColumn('סוג', flex: 7), AppTableColumn('תאריך', flex: 5), AppTableColumn('פרויקט', flex: 8), AppTableColumn('סטטוס', flex: 6), AppTableColumn('סכום', flex: 4)],
        rows: [
          for (final p in cut ? payments.take(_limit) : payments)
            AppTableRow(
              cells: [
                Text(
                  '${paymentKindLabel(p.kind)} · ${paymentMethodLabel(p.method)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.labelMedium.copyWith(color: c.textPrimary),
                ),
                soft(p.receivedAt == null ? '—' : dateText(p.receivedAt!)),
                start(AppLinkText(p.projectTitle, onTap: () => AppLinks.project(context, p.projectId))),
                start(StatusBadge(label: paymentStatusLabel(p.status), tone: paymentStatusTone(p.status))),
                start(
                  AmountDisplay(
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
        footer: cut ? AppLinkText('עוד ${payments.length - _limit} תשלומים', onTap: () => setState(() => _all = true)) : null,
      ),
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
    // Nothing was filled in: the card says what that stops.
    if (!p.healthSigned && n == 0) return HealthCard(customer: p);
    final (state, tone) = healthState(p);
    final careful = [for (final a in p.healthAnswers) if (a.alert) a];
    Widget words(String label, String? value) {
      final v = value?.trim() ?? '';
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label, style: AppText.caption.copyWith(color: c.textSecondary)),
            Text(v.isEmpty ? 'לא צוינו' : v, style: AppText.labelMedium.copyWith(color: v.isEmpty ? c.textTertiary : c.textPrimary)),
          ],
        ),
      );
    }

    return InfoCard(
      rows: [
        KeyValueRow(
          label: p.healthDate == null ? 'מצב' : dateText(p.healthDate!),
          valueWidget: StatusBadge(label: state, tone: tone),
        ),
        words('אלרגיות', p.allergies),
        if ((p.medicalNotes?.trim() ?? '').isNotEmpty) words('הערות רפואיות', p.medicalNotes),
        SizedBox(
          height: 44,
          child: Row(
            children: [
              AppLinkText(n > 0 ? 'כל $n התשובות' : 'ההצהרה המלאה', onTap: () => showHealthDeclarationSheet(context, p)),
              const SizedBox(width: Space.md),
              if (careful.isNotEmpty)
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: StatusBadge(label: careful.length == 1 ? 'תשובה אחת לבדוק' : '${careful.length} תשובות לבדוק', tone: StatusTone.warning, dot: false),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Everything else the customer leads to.
class _Related extends ConsumerWidget {
  const _Related({required this.customer});
  final Customer customer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = customer;
    final chat = p.chatId;
    final question = [for (final q in ref.watch(parkedQuestionsProvider).value ?? const []) if (q.customerId == p.id && q.waiting) q].firstOrNull;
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
    final rows = [
      if (chat != null) AppLinkRow(icon: AppIcons.chat, label: 'שיחה בוואטסאפ', value: 'השיחה עם ${p.displayName}', onTap: () => AppLinks.chat(context, chat)),
      if (question != null)
        AppLinkRow(
          icon: AppIcons.helpCircle,
          label: 'שאלה שמחכה לתשובה',
          value: question.question,
          onTap: () => AppLinks.chat(context, question.conversationId),
        ),
      if (next != null)
        AppLinkRow(
          icon: AppIcons.calendar,
          label: 'ביומן',
          value: recordWhen(next.start),
          detail: 'התור הבא · ${next.what}',
          onTap: () => AppLinks.calendarDay(context, next.start),
        ),
      for (final a in artists.entries) AppLinkRow(icon: AppIcons.team, label: 'מקעקע', value: a.value, onTap: () => AppLinks.member(context, a.key)),
    ];
    return rows.isEmpty ? const SizedBox.shrink() : RecordSection(title: 'קשור ללקוח', child: AppLinkList(rows: rows));
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.customer});
  final Customer customer;

  @override
  Widget build(BuildContext context) {
    final p = customer;
    final email = p.email?.trim() ?? '';
    final source = sourceLabel(p.source);
    return InfoCard(
      rows: [
        DetailRow('טלפון', phoneDisplay(p.phone), ltr: true),
        DetailRow('אימייל', email.isEmpty ? 'לא הוזן' : email, ltr: email.isNotEmpty, muted: email.isEmpty),
        DetailRow('מקור', source ?? 'לא ידוע', muted: source == null),
        DetailRow('נוצר ב', dateText(p.createdAt)),
      ],
    );
  }
}

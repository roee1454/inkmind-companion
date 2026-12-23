import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_links.dart';
import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../calendar/data/calendar_models.dart' show ApptStatus;
import '../../calendar/logic/calendar_format.dart' show addDays, dateOnly, weekStart;
import '../../calendar/modals/calendar_sheet_frame.dart' show showCalSheet;
import '../../calendar/modals/calendar_sheets.dart' show TimeBlockSheet;
import '../../calendar/state/calendar_state.dart' show RelatedTo, relatedAppointmentsProvider;
import '../../calendar/widgets/appointment_table.dart';
import '../../projects/data/project_models.dart' show ProjectRow;
import '../../projects/modals/project_modals.dart' show showCloseSession;
import '../../projects/state/projects_state.dart' show projectBoardProvider, projectQueryProvider, projectTitlesProvider;
import '../../projects/widgets/project_table.dart';
import '../data/team_models.dart';
import '../logic/team_format.dart';
import '../sheets/member_sheet.dart';
import '../state/team_state.dart';
import '../widgets/member_row.dart' show MemberAvatar;

/// A member beside the team list on a computer: what they have ahead and their open projects as tables, and at the side
/// their calendar, contact details, working hours and, for an admin looking at someone else, the management controls.
/// A narrower pane shows the sections of the phone's sheet, laid out as a page.
class MemberPane extends ConsumerStatefulWidget {
  const MemberPane({super.key, required this.memberId, required this.onDeleted});

  final String memberId;

  /// The member was deleted from here: the list picks who to show next.
  final VoidCallback onDeleted;

  @override
  ConsumerState<MemberPane> createState() => _MemberPaneState();
}

class _MemberPaneState extends ConsumerState<MemberPane> with MemberActions<MemberPane> {
  @override
  void onDeleted() => widget.onDeleted();

  @override
  Widget build(BuildContext context) {
    final member = ref.watch(memberProvider(widget.memberId));
    final viewer = ref.watch(teamViewerProvider);
    if (member == null) return const SizedBox.shrink();
    final isMe = member.id == viewer.id;
    final canEdit = viewer.isAdmin || isMe;
    final details = MemberDetails(
      member: member,
      isMe: isMe,
      manage: viewer.isAdmin && !isMe ? manageFor(member) : null,
      onEditHours: canEdit ? () => editHours(member) : null,
      onResend: viewer.isAdmin && member.status == MemberStatus.invited ? () => resend(member) : null,
    );
    final edit = canEdit ? AppButton(label: 'עריכת פרטים', icon: AppIcons.edit, style: AppButtonStyle.tertiary, size: AppButtonSize.small, onPressed: busy ? null : () => editMember(member)) : null;
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth < RecordColumns.minWidth ? _narrow(context, details, edit) : _record(context, member, details, edit, isMe: isMe, canEdit: canEdit),
    );
  }

  Widget _narrow(BuildContext context, MemberDetails details, Widget? edit) => AdaptiveColumns(
    narrowMaxWidth: 640,
    padding: const EdgeInsets.fromLTRB(Space.xl, Space.xl, Space.xl, Space.xxl),
    gap: Space.md,
    header: [
      ...details.header(context, trailing: [?edit]),
      const SizedBox(height: Space.xl),
    ],
    primary: [...details.contact(context), const SizedBox(height: Space.lg), ...details.hours(context)],
    secondary: [...details.calendar(context), ...details.management(context)],
  );

  Widget _record(BuildContext context, TeamMember m, MemberDetails details, Widget? edit, {required bool isMe, required bool canEdit}) {
    final first = m.name.split(' ').first;
    void calendar() => AppLinks.calendarDay(context, dateOnly(DateTime.now()), staffId: m.id);
    // An artist sees only their own projects, so on a colleague's page the board would say "none" where there may be some.
    final projects = canEdit ? [for (final p in ref.watch(projectBoardProvider).value?.board.projects ?? const <ProjectRow>[]) if (p.staffId == m.id) p] : null;
    return RecordColumns(
      header: RecordHeader(
        leading: MemberAvatar(member: m, size: AvatarSize.large),
        title: m.name,
        badges: [
          StatusBadge(label: roleLabel(m.role), tone: roleTone(m.role), dot: false),
          StatusBadge(label: statusLabel(m.status), tone: statusTone(m.status)),
          if (isMe) const StatusBadge(label: 'החשבון שלי', dot: false),
        ],
        actions: [?edit, AppButton(label: 'היומן של $first', icon: AppIcons.calendar, size: AppButtonSize.small, onPressed: calendar)],
      ),
      top: [if (m.status == MemberStatus.invited) Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: details.inviteNotice())],
      main: [
        _Figures(memberId: m.id, projects: projects),
        _Upcoming(memberId: m.id, canClose: canEdit),
        if (projects != null) _OpenProjects(projects: projects),
      ],
      side: [
        RecordSection(
          title: 'קשור ל$first',
          child: AppLinkList(
            rows: [
              AppLinkRow(icon: AppIcons.calendar, label: 'יומן', value: 'היומן של $first', detail: 'היום, רק התורים של $first', onTap: calendar),
              if (projects != null && projects.isNotEmpty)
                AppLinkRow(
                  icon: AppIcons.folder,
                  label: 'פרויקטים',
                  value: 'כל הפרויקטים של $first',
                  detail: projects.length == 1 ? 'פרויקט אחד, גם אם נסגר' : '${projects.length} פרויקטים, גם אלה שנסגרו',
                  onTap: () {
                    ref.read(projectQueryProvider.notifier).set(m.name);
                    AppLinks.open(context, Paths.projects);
                  },
                ),
              if (canEdit)
                AppLinkRow(
                  icon: AppIcons.clock,
                  label: 'חסימת זמן',
                  value: 'חסימת שעות ביומן',
                  detail: 'חופש, הפסקה או סידורים',
                  onTap: () => showCalSheet<void>(context, TimeBlockSheet(day: dateOnly(DateTime.now()), staffId: m.id)),
                ),
            ],
          ),
        ),
        RecordSection(title: 'פרטי קשר', child: InfoCard(rows: [...details.contactRows(context), details.googleRow()])),
        RecordSection(title: 'שעות עבודה', actionLabel: details.onEditHours == null ? null : 'עריכה', onAction: details.onEditHours, child: InfoCard(rows: details.hoursRows(context))),
        if (details.manage != null)
          RecordSection(
            title: 'ניהול',
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: details.managementControls(context)),
          ),
      ],
    );
  }
}

/// The artist's appointments from a month back, so one that started and was never closed is still among them.
RelatedTo _recentOf(String memberId) => (customerId: null, projectId: null, staffId: memberId, from: addDays(dateOnly(DateTime.now()), -30));

/// The member's week and open work in numbers.
class _Figures extends ConsumerWidget {
  const _Figures({required this.memberId, required this.projects});
  final String memberId;

  /// Null when the viewer may not see them.
  final List<ProjectRow>? projects;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final from = weekStart(DateTime.now());
    final to = addDays(from, 7);
    final appointments = ref.watch(relatedAppointmentsProvider(_recentOf(memberId))).value;
    final week = appointments?.where((a) => a.status != ApptStatus.cancelled && !a.start.isBefore(from) && a.start.isBefore(to)).length;
    final now = DateTime.now();
    final waiting = appointments?.where((a) => a.awaitingClose(now)).length;
    final open = projects?.where((p) => !p.closed);
    return AppStatRow(
      stats: [
        AppStat('תורים השבוע', week == null ? '—' : '$week'),
        AppStat('מחכים לסגירה', waiting == null ? '—' : '$waiting', tone: (waiting ?? 0) > 0 ? StatusTone.warning : StatusTone.neutral),
        if (open != null) ...[AppStat('פרויקטים פתוחים', '${open.length}'), AppStat('לקוחות פעילים', '${{for (final p in open) p.customerId}.length}')],
      ],
    );
  }
}

class _Upcoming extends ConsumerWidget {
  const _Upcoming({required this.memberId, required this.canClose});
  final String memberId;
  final bool canClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final to = _recentOf(memberId);
    final appointments = ref.watch(relatedAppointmentsProvider(to));
    final titles = ref.watch(projectTitlesProvider);
    final now = DateTime.now();
    // Soonest first, after the sessions that already happened and wait to be closed.
    final ahead = [for (final a in (appointments.value ?? const []).reversed) if (a.awaitingClose(now) || (a.isOpen && a.end.isAfter(now))) a];
    return RecordSection(
      title: ahead.isEmpty ? 'התורים הקרובים' : 'התורים הקרובים (${ahead.length})',
      child: appointments.when(
        loading: () => const AppSkeleton.block(height: 168),
        error: (_, _) => AppBanner(
          message: 'לא הצלחנו לטעון את התורים.',
          tone: FeedbackTone.danger,
          quiet: true,
          actionLabel: 'ניסיון חוזר',
          onAction: () => ref.invalidate(relatedAppointmentsProvider(to)),
        ),
        data: (_) => ahead.isEmpty
            ? Text('אין תורים קרובים.', style: AppText.bodySmall.copyWith(color: context.colors.textTertiary))
            : LayoutBuilder(
                builder: (context, box) {
                  final roomy = box.maxWidth >= 720;
                  return AppointmentTable(
                    limit: roomy ? 8 : 5,
                    columns: [
                      AppointmentColumn.when,
                      AppointmentColumn.customer,
                      AppointmentColumn.what,
                      if (roomy) AppointmentColumn.project,
                      AppointmentColumn.status,
                    ],
                    onClose: canClose ? (id) => showCloseSession(context, id) : null,
                    lines: [for (final a in ahead) AppointmentLine.of(a, now: now, projectTitle: titles[a.projectId])],
                  );
                },
              ),
      ),
    );
  }
}

class _OpenProjects extends StatelessWidget {
  const _OpenProjects({required this.projects});
  final List<ProjectRow> projects;

  @override
  Widget build(BuildContext context) {
    final open = [for (final p in projects) if (!p.closed) p];
    return RecordSection(
      title: open.isEmpty ? 'פרויקטים פתוחים' : 'פרויקטים פתוחים (${open.length})',
      child: open.isEmpty
          ? Text('אין פרויקטים פתוחים.', style: AppText.bodySmall.copyWith(color: context.colors.textTertiary))
          : LayoutBuilder(
              builder: (context, box) => ProjectTable(
                limit: 6,
                columns: [
                  ProjectColumn.title,
                  ProjectColumn.customer,
                  ProjectColumn.stage,
                  if (box.maxWidth >= 720) ProjectColumn.sessions,
                  ProjectColumn.next,
                ],
                lines: [for (final p in open) ProjectLine.ofRow(p)],
              ),
            ),
    );
  }
}

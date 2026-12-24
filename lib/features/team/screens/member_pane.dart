import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_links.dart';
import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../calendar/data/calendar_models.dart' show ApptStatus;
import '../../calendar/logic/calendar_format.dart' show addDays, dateOnly, ltrRange, weekStart;
import '../../calendar/modals/calendar_sheet_frame.dart' show showCalSheet;
import '../../calendar/modals/calendar_sheets.dart' show TimeBlockSheet;
import '../../calendar/state/calendar_state.dart' show RelatedTo, relatedAppointmentsProvider;
import '../../calendar/widgets/appointment_table.dart';
import '../../projects/data/project_models.dart' show ProjectRow;
import '../../projects/modals/project_modals.dart' show showCloseSession;
import '../../projects/state/projects_state.dart' show projectBoardProvider, projectQueryProvider, projectTitlesProvider;
import '../../projects/widgets/project_table.dart';
import '../../settings/widgets/settings_line.dart' show SettingsLine;
import '../data/team_models.dart';
import '../logic/team_format.dart';
import '../sheets/member_sheet.dart';
import '../state/team_state.dart';
import '../widgets/member_row.dart' show MemberAvatar;
import '../widgets/member_week.dart';
import '../widgets/role_field.dart';

/// A member beside the team list on a computer: who they are and how to reach them in the head, their numbers, working
/// week, what is ahead and their open projects, and for an admin looking at someone else, the management controls. A wide
/// window has the week and the management in a rail; in the narrowest one the week comes after the tables.
class MemberPane extends ConsumerStatefulWidget {
  const MemberPane({super.key, required this.memberId, required this.onDeleted});

  final String memberId;

  /// The member was deleted from here: the list picks who to show next.
  final VoidCallback onDeleted;

  @override
  ConsumerState<MemberPane> createState() => _MemberPaneState();
}

class _MemberPaneState extends ConsumerState<MemberPane> with MemberActions<MemberPane> {
  /// The role being saved: the field already shows it.
  StaffRole? _savingRole;

  @override
  void onDeleted() => widget.onDeleted();

  Future<void> _setRole(TeamMember m, StaffRole role) async {
    setState(() => _savingRole = role);
    await setRole(m, role);
    if (mounted) setState(() => _savingRole = null);
  }

  @override
  Widget build(BuildContext context) {
    final m = ref.watch(memberProvider(widget.memberId));
    final viewer = ref.watch(teamViewerProvider);
    if (m == null) return const SizedBox.shrink();
    final isMe = m.id == viewer.id;
    final canEdit = viewer.isAdmin || isMe;
    final figures = _Figures(memberId: m.id, canEdit: canEdit);
    return LayoutBuilder(
      builder: (context, box) {
        final rail = box.maxWidth >= RecordColumns.railFrom;
        final narrow = box.maxWidth < RecordColumns.narrowUnder;
        final management = [if (viewer.isAdmin && !isMe) _management(m, rail: rail)];
        final hours = _hours(m, canEdit: canEdit, strip: !rail && !narrow);
        return RecordColumns(
          header: _header(m, isMe: isMe, canEdit: canEdit),
          top: [
            if (m.status == MemberStatus.invited)
              AppBanner(
                message: inviteNotice(m),
                tone: FeedbackTone.warning,
                actionLabel: viewer.isAdmin ? 'שליחת הזמנה מחדש' : null,
                actionIcon: AppIcons.send,
                wraps: true,
                onAction: busy ? null : () => resend(m),
              ),
          ],
          main: [
            figures,
            if (!rail && !narrow) hours,
            _Upcoming(memberId: m.id, canClose: canEdit),
            // An artist sees only their own projects, so on a colleague's page the board would say "none" where there may be some.
            if (canEdit) _OpenProjects(member: m, short: box.maxWidth < 420),
            if (narrow) hours,
            if (!rail) ...management,
          ],
          side: [if (rail) ...[hours, ...management]],
        );
      },
    );
  }

  Widget _header(TeamMember m, {required bool isMe, required bool canEdit}) {
    final c = context.colors;
    Widget fact(String s, {bool missing = false}) =>
        Text(s, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.bodySmall.copyWith(color: missing ? c.textTertiary : c.textSecondary));
    final phone = m.phone, portfolio = m.portfolioUrl;
    return RecordHeader(
      leading: MemberAvatar(member: m, size: AvatarSize.large),
      title: m.name,
      titleLines: 3,
      badges: [
        StatusBadge(label: roleLabel(m.role), tone: roleTone(m.role), dot: false),
        StatusBadge(label: statusLabel(m.status), tone: statusTone(m.status), dot: false),
      ],
      details: [
        if (isMe) Text('החשבון שלי', style: AppText.labelMedium.copyWith(color: c.textPrimary)),
        fact(ltrRange(m.email)),
        phone == null ? fact('טלפון לא הוזן', missing: true) : fact(ltrRange(phone)),
        portfolio == null ? fact('תיק עבודות לא הוזן', missing: true) : fact('תיק עבודות: ${ltrRange(shortUrl(portfolio))}'),
        fact('חבר מאז ${monthYear(m.createdAt)}'),
        _GoogleFact(connected: m.calendarConnected),
      ],
      actions: [
        if (canEdit)
          AppButton(label: 'עריכת פרטים', icon: AppIcons.edit, style: AppButtonStyle.secondary, size: AppButtonSize.small, onPressed: busy ? null : () => editMember(m)),
        AppButton(
          label: 'היומן של ${m.name.split(' ').first}',
          icon: AppIcons.calendar,
          size: AppButtonSize.small,
          onPressed: () => AppLinks.calendarDay(context, dateOnly(DateTime.now()), staffId: m.id),
        ),
      ],
    );
  }

  Widget _hours(TeamMember m, {required bool canEdit, required bool strip}) => RecordSection(
    title: 'שעות עבודה',
    atEnd: canEdit
        ? Padding(
            padding: const EdgeInsetsDirectional.only(end: Space.sm),
            child: AppLinkText('חסימת זמן', onTap: () => showCalSheet<void>(context, TimeBlockSheet(day: dateOnly(DateTime.now()), staffId: m.id))),
          )
        : null,
    actionLabel: canEdit ? 'עריכה' : null,
    onAction: () => editHours(m),
    child: MemberWeek(windows: m.workHours, strip: strip),
  );

  Widget _management(TeamMember m, {required bool rail}) {
    final hair = Container(height: 1, color: context.colors.borderHair);
    final role = _savingRole ?? m.role;
    return RecordSection(
      title: 'ניהול',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          hair,
          SettingsLine(
            title: 'תפקיד',
            note: roleHint(role),
            wraps: true,
            control: SizedBox(
              width: rail ? double.infinity : 200,
              child: RoleField(value: role, roles: StaffRole.values, busy: _savingRole != null, onChanged: busy ? null : (r) => _setRole(m, r)),
            ),
          ),
          hair,
          SettingsLine(
            title: 'חשבון פעיל',
            note: 'מי שמושבת לא יכול להתחבר.',
            control: AppSwitch(value: m.active, semanticLabel: 'חשבון פעיל', onChanged: busy ? null : (v) => setActive(m, v)),
          ),
          hair,
          const SizedBox(height: 14),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppButton(label: 'מחיקת איש צוות', style: AppButtonStyle.dangerSubtle, size: AppButtonSize.small, icon: AppIcons.trash, onPressed: busy ? null : () => deleteMember(m)),
          ),
        ],
      ),
    );
  }
}

/// The page while the team loads, in its own shape.
class MemberPaneSkeleton extends StatelessWidget {
  const MemberPaneSkeleton({super.key});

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
            children: [AppSkeleton(width: 180, height: 22), AppSkeleton.line(width: 380)],
          ),
        ),
      ],
    ),
    main: [AppStatRowSkeleton(count: 4), RecordLinesSkeleton(), RecordLinesSkeleton(lines: 4)],
    side: [],
  );
}

/// Whether their Google calendar is connected, with the service's own mark; without its colours while it is not.
class _GoogleFact extends StatelessWidget {
  const _GoogleFact({required this.connected});
  final bool connected;

  static const _grey = ColorFilter.matrix([0.21, 0.72, 0.07, 0, 0, 0.21, 0.72, 0.07, 0, 0, 0.21, 0.72, 0.07, 0, 0, 0, 0, 0, 0.6, 0]);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final mark = SvgPicture.asset('assets/brands/google_calendar.svg', width: 16, height: 16, excludeFromSemantics: true);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        connected ? mark : ColorFiltered(colorFilter: _grey, child: mark),
        Flexible(
          child: Text(connected ? 'יומן גוגל מחובר' : 'יומן גוגל לא מחובר', style: AppText.bodySmall.copyWith(color: connected ? c.textSecondary : c.textTertiary)),
        ),
      ],
    );
  }
}

/// The artist's appointments from a month back, so one that started and was never closed is still among them.
RelatedTo _recentOf(String memberId) => (customerId: null, projectId: null, staffId: memberId, from: addDays(dateOnly(DateTime.now()), -30));

/// On its way for the first time.
bool _first(AsyncValue<Object?> v) => v.isLoading && !v.hasValue && !v.hasError;

/// The member's week and open work in numbers. What did not arrive is a dash, never a zero.
class _Figures extends ConsumerWidget {
  const _Figures({required this.memberId, required this.canEdit});
  final String memberId;

  /// The projects are shown only to whoever sees all of them.
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(relatedAppointmentsProvider(_recentOf(memberId)));
    final board = canEdit ? ref.watch(projectBoardProvider) : null;
    if (_first(recent) || (board != null && _first(board))) return AppStatRowSkeleton(count: canEdit ? 4 : 2);
    final from = weekStart(DateTime.now());
    final to = addDays(from, 7);
    final appointments = recent.value;
    final week = appointments?.where((a) => a.status != ApptStatus.cancelled && !a.start.isBefore(from) && a.start.isBefore(to)).length;
    final now = DateTime.now();
    final waiting = appointments?.where((a) => a.awaitingClose(now)).length;
    final open = board?.value?.board.projects.where((p) => p.staffId == memberId && !p.closed);
    return AppStatRow(
      stats: [
        AppStat('תורים השבוע', week == null ? '—' : '$week'),
        AppStat('מחכים לסגירה', waiting == null ? '—' : '$waiting', tone: (waiting ?? 0) > 0 ? StatusTone.warning : StatusTone.neutral),
        if (canEdit) ...[
          AppStat('פרויקטים פתוחים', open == null ? '—' : '${open.length}'),
          AppStat('לקוחות פעילים', open == null ? '—' : '${{for (final p in open) p.customerId}.length}'),
        ],
      ],
    );
  }
}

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
        loading: () => const RecordLinesSkeleton(lines: 4, titled: false),
        error: (_, _) => _Failed('לא הצלחנו לטעון את התורים.', () => ref.invalidate(relatedAppointmentsProvider(to))),
        data: (_) => ahead.isEmpty
            ? const _Empty('אין תורים קרובים.')
            : AppointmentTable(
                limit: 5,
                columns: const [AppointmentColumn.when, AppointmentColumn.customer, AppointmentColumn.session, AppointmentColumn.status],
                onClose: canClose ? (id) => showCloseSession(context, id) : null,
                lines: [for (final a in ahead) AppointmentLine.of(a, now: now, projectTitle: titles[a.projectId])],
              ),
      ),
    );
  }
}

class _OpenProjects extends ConsumerWidget {
  const _OpenProjects({required this.member, required this.short});
  final TeamMember member;

  /// No room for the link's whole name beside the title.
  final bool short;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final board = ref.watch(projectBoardProvider);
    final projects = board.value?.board.projects.where((p) => p.staffId == member.id).toList();
    final open = [for (final p in projects ?? const <ProjectRow>[]) if (!p.closed) p];
    final all = projects?.length ?? 0;
    return RecordSection(
      // How many are open is said by the figures above.
      title: 'פרויקטים פתוחים',
      actionLabel: all == 0
          ? null
          : all == 1
          ? 'פרויקט אחד, גם אם נסגר'
          : short
          ? 'כל $all הפרויקטים'
          : 'כל $all הפרויקטים, גם אלה שנסגרו',
      onAction: () {
        ref.read(projectQueryProvider.notifier).set(member.name);
        AppLinks.open(context, Paths.projects);
      },
      child: projects == null
          ? board.hasError && !board.isLoading
                ? _Failed('לא הצלחנו לטעון את הפרויקטים.', ref.read(projectBoardProvider.notifier).retry)
                : const RecordLinesSkeleton(lines: 3, titled: false)
          : open.isEmpty
          ? const _Empty('אין פרויקטים פתוחים.')
          : ProjectTable(
              limit: 6,
              columns: const [ProjectColumn.title, ProjectColumn.customer, ProjectColumn.stage, ProjectColumn.sessions, ProjectColumn.next],
              lines: [for (final p in open) ProjectLine.ofRow(p)],
            ),
    );
  }
}

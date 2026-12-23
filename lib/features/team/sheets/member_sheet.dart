import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/team_models.dart';
import '../logic/team_format.dart';
import '../state/team_state.dart';
import '../widgets/member_row.dart';
import '../widgets/team_sheet.dart';
import 'edit_hours_sheet.dart';
import 'edit_member_sheet.dart';
import 'invite_sheets.dart';

Future<void> showMemberSheet(BuildContext context, String memberId) =>
    showTeamSheet<void>(context, (_) => MemberSheet(memberId: memberId));

/// One member: contact details, working hours, calendar link and, for admins, role, status, a fresh invite and deletion.
class MemberSheet extends ConsumerStatefulWidget {
  const MemberSheet({super.key, required this.memberId});

  final String memberId;

  @override
  ConsumerState<MemberSheet> createState() => _MemberSheetState();
}

/// What can be done to a member from their details, shared by the sheet (phone) and the pane beside the list (computer).
/// A refusal (`last_owner`, `forbidden`) is said in a toast and nothing else moves.
mixin MemberActions<W extends ConsumerStatefulWidget> on ConsumerState<W> {
  bool busy = false;

  TeamController get _team => ref.read(teamListProvider.notifier);

  Future<T?> _run<T>(Future<T> Function() change, {String? done}) async {
    setState(() => busy = true);
    try {
      final result = await change();
      if (mounted && done != null) AppToast.show(context, done);
      return result;
    } on AppError catch (e) {
      if (mounted) AppToast.show(context, e.message, tone: FeedbackTone.danger);
      return null;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> pickRole(TeamMember m) async {
    final picked = await showAppOptionsSheet<StaffRole>(
      context,
      title: 'תפקיד',
      selected: m.role,
      options: [for (final r in StaffRole.values) AppOption(r, roleLabel(r))],
    );
    if (picked == null || picked == m.role) return;
    await _run(() => _team.save(m.id, role: picked), done: 'התפקיד עודכן ל${roleLabel(picked)}');
  }

  Future<void> setActive(TeamMember m, bool active) async {
    if (!active) {
      final sure = await showAppDialog(
        context,
        title: 'השבתת ${m.name}',
        body: '${m.name} לא יוכל להתחבר לאפליקציה עד שתפעילו אותו שוב. השיחות והתורים שלו נשארים כמו שהם.',
        confirmLabel: 'השבתה',
        cancelLabel: 'ביטול',
        destructive: true,
      );
      if (sure != true) return;
    }
    await _run(() => _team.save(m.id, active: active), done: active ? '${m.name} פעיל שוב' : '${m.name} הושבת');
  }

  Future<void> resend(TeamMember m) async {
    final invite = await _run(() => _team.resend(m.id));
    if (invite != null && mounted) await showInviteLinkSheet(context, name: m.name, invite: invite);
  }

  Future<void> deleteMember(TeamMember m) async {
    final sure = await showAppDialog(
      context,
      title: 'מחיקת ${m.name}',
      body: 'החשבון יימחק ולא ניתן יהיה לשחזר אותו. אם רק רוצים לעצור כניסה, עדיף להשבית.',
      confirmLabel: 'מחיקה',
      cancelLabel: 'ביטול',
      destructive: true,
    );
    if (sure != true) return;
    final removed = await _run(() async {
      await _team.remove(m.id);
      return true;
    });
    if (removed == true && mounted) {
      AppToast.show(context, '${m.name} נמחק מהצוות');
      onDeleted();
    }
  }

  /// After a member was deleted from here: the sheet closes, the pane moves on.
  void onDeleted();

  Future<void> editMember(TeamMember m) => showEditMemberSheet(context, m);

  Future<void> editHours(TeamMember m) => showEditHoursSheet(context, m);

  /// The management controls, for an admin looking at someone else.
  MemberManagement manageFor(TeamMember m) => MemberManagement(
    busy: busy,
    onPickRole: () => pickRole(m),
    onToggleActive: (v) => setActive(m, v),
    onDelete: () => deleteMember(m),
  );
}

class _MemberSheetState extends ConsumerState<MemberSheet> with MemberActions<MemberSheet> {
  @override
  void onDeleted() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    final member = ref.watch(memberProvider(widget.memberId));
    final viewer = ref.watch(teamViewerProvider);
    if (member == null) {
      // Opened by a link from another page, the team may still be on its way from the server.
      final team = ref.watch(teamListProvider);
      if (team.isLoading && team.value == null) return const TeamSheetFrame(title: 'פרטי איש צוות', body: AppSkeleton.block(height: 160));
      // Deleted from here or by someone else: nothing left to show.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && Navigator.of(context).canPop()) Navigator.of(context).pop();
      });
      return const SizedBox(height: 120);
    }
    final isMe = member.id == viewer.id;
    final canEdit = viewer.isAdmin || isMe;
    return TeamSheetFrame(
      title: 'פרטי איש צוות',
      onClose: () => Navigator.of(context).pop(),
      body: MemberDetails(
        member: member,
        isMe: isMe,
        manage: viewer.isAdmin && !isMe ? manageFor(member) : null,
        onEditHours: canEdit ? () => editHours(member) : null,
        onResend: viewer.isAdmin && member.status == MemberStatus.invited ? () => resend(member) : null,
      ),
      footer: canEdit
          ? SheetActions(primaryLabel: 'עריכת פרטים', onPrimary: busy ? null : () => editMember(member), secondaryLabel: 'סגירה', onSecondary: () => Navigator.of(context).pop())
          : SheetActions(primaryLabel: 'סגירה', onPrimary: () => Navigator.of(context).pop()),
    );
  }
}

/// What an admin may do to another member from the sheet.
class MemberManagement {
  const MemberManagement({required this.busy, required this.onPickRole, required this.onToggleActive, required this.onDelete});

  final bool busy;
  final VoidCallback onPickRole;
  final ValueChanged<bool> onToggleActive;
  final VoidCallback onDelete;
}

/// The body of the details sheet, without any state of its own (the same widget fills the Widgetbook and the tests).
class MemberDetails extends StatelessWidget {
  const MemberDetails({super.key, required this.member, this.isMe = false, this.manage, this.onResend, this.onEditHours});

  final TeamMember member;
  final bool isMe;

  /// Role, status and deletion controls: admins looking at someone else.
  final MemberManagement? manage;

  /// Offered for a member whose invite is still open.
  final VoidCallback? onResend;

  /// Opens the working-hours editor: the member themselves and admins.
  final VoidCallback? onEditHours;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ...header(context),
      const SizedBox(height: Space.lg),
      ...contact(context),
      const SizedBox(height: Space.md),
      ...hours(context),
      const SizedBox(height: Space.md),
      ...calendar(context),
      ...management(context),
    ],
  );

  /// Picture, name and badges, and the invite's state while it is open. [trailing] sits at the end of the name's row (the
  /// pane's buttons).
  List<Widget> header(BuildContext context, {List<Widget> trailing = const []}) {
    final c = context.colors;
    return [
      Row(
        children: [
          MemberAvatar(member: member, size: AvatarSize.large),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(member.name, style: AppText.titleMedium.copyWith(color: c.textPrimary)),
                const SizedBox(height: Space.xs),
                Wrap(
                  spacing: Space.sm,
                  runSpacing: Space.xs,
                  children: [
                    StatusBadge(label: roleLabel(member.role), tone: roleTone(member.role), dot: false),
                    StatusBadge(label: statusLabel(member.status), tone: statusTone(member.status)),
                    if (isMe) const StatusBadge(label: 'החשבון שלי', dot: false),
                  ],
                ),
              ],
            ),
          ),
          for (final t in trailing) ...[const SizedBox(width: Space.sm), t],
        ],
      ),
      if (member.status == MemberStatus.invited) ...[const SizedBox(height: Space.lg), ...inviteNotice()],
    ];
  }

  /// That the invite is still open, with a way to send it again.
  List<Widget> inviteNotice() => [
        AppBanner(
          message: 'ההזמנה נשלחה ועדיין לא אושרה${member.inviteExpiresAt == null ? '' : ' · ${inviteExpiry(member.inviteExpiresAt)}'}.',
          tone: FeedbackTone.warning,
        ),
        if (onResend != null) ...[
          const SizedBox(height: Space.sm),
          AppButton(label: 'שליחת הזמנה מחדש', style: AppButtonStyle.secondary, size: AppButtonSize.small, icon: AppIcons.send, expand: true, onPressed: onResend),
        ],
      ];

  List<Widget> contact(BuildContext context) => [const SectionHeader(title: 'פרטי קשר'), ...contactRows(context)];

  List<Widget> contactRows(BuildContext context) => [
    KeyValueRow(label: 'אימייל', valueWidget: _ltr(context, member.email)),
    KeyValueRow(label: 'טלפון', valueWidget: member.phone == null ? _muted(context, 'לא הוזן') : _ltr(context, member.phone!)),
    KeyValueRow(label: 'תיק עבודות', valueWidget: member.portfolioUrl == null ? _muted(context, 'לא הוזן') : _ltr(context, member.portfolioUrl!)),
    KeyValueRow(label: 'חבר מאז', value: monthYear(member.createdAt)),
  ];

  List<Widget> hours(BuildContext context) => [
    SectionHeader(title: 'שעות עבודה', actionLabel: onEditHours == null ? null : 'עריכה', onAction: onEditHours),
    ...hoursRows(context),
  ];

  List<Widget> hoursRows(BuildContext context) {
    final week = weekHours(member.workHours);
    return [
      if (week.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.sm),
          child: Text('לא הוגדרו שעות עבודה.', style: AppText.bodyMedium.copyWith(color: context.colors.textTertiary)),
        )
      else
        for (final (day, range) in week) KeyValueRow(label: day, valueWidget: _ltr(context, range)),
    ];
  }

  List<Widget> calendar(BuildContext context) => [
    const SectionHeader(title: 'סנכרון יומן'),
    googleRow(),
  ];

  Widget googleRow() => KeyValueRow(
    label: 'יומן גוגל',
    valueWidget: StatusBadge(label: member.calendarConnected ? 'מחובר' : 'לא מחובר', tone: member.calendarConnected ? StatusTone.success : StatusTone.neutral),
  );

  /// Role, status and deletion; empty unless [manage] is set. Starts with its own gap.
  List<Widget> management(BuildContext context) {
    if (manage == null) return const [];
    return [const SizedBox(height: Space.md), const SectionHeader(title: 'ניהול'), const SizedBox(height: Space.sm), ...managementControls(context)];
  }

  List<Widget> managementControls(BuildContext context) {
    final m = manage;
    if (m == null) return const [];
    final c = context.colors;
    return [
      AppSelectField(label: 'תפקיד', value: roleLabel(member.role), helper: roleHint(member.role), enabled: !m.busy, onTap: m.onPickRole),
      const SizedBox(height: Space.md),
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('חשבון פעיל', style: AppText.labelLarge.copyWith(color: c.textPrimary)),
                Text('מי שמושבת לא יכול להתחבר.', style: AppText.bodySmall.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
          AppSwitch(value: member.active, semanticLabel: 'חשבון פעיל', onChanged: m.busy ? null : m.onToggleActive),
        ],
      ),
      const SizedBox(height: Space.lg),
      AppButton(label: 'מחיקת איש צוות', style: AppButtonStyle.danger, size: AppButtonSize.small, icon: AppIcons.trash, expand: true, onPressed: m.busy ? null : m.onDelete),
    ];
  }

  /// E-mail, phone and times are Latin: they read left to right even on a right-to-left page, and stay on one line.
  static Widget _ltr(BuildContext context, String text) => Directionality(
    textDirection: TextDirection.ltr,
    child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelLarge.copyWith(color: context.colors.textPrimary)),
  );

  static Widget _muted(BuildContext context, String text) => Text(text, style: AppText.bodyMedium.copyWith(color: context.colors.textTertiary));
}

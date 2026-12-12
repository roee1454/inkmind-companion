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

class _MemberSheetState extends ConsumerState<MemberSheet> {
  bool _busy = false;

  TeamController get _team => ref.read(teamListProvider.notifier);

  /// Runs one change; a refusal (`last_owner`, `forbidden`) is said in a toast and nothing else moves.
  Future<T?> _run<T>(Future<T> Function() change, {String? done}) async {
    setState(() => _busy = true);
    try {
      final result = await change();
      if (mounted && done != null) AppToast.show(context, done);
      return result;
    } on AppError catch (e) {
      if (mounted) AppToast.show(context, e.message, tone: FeedbackTone.danger);
      return null;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickRole(TeamMember m) async {
    final picked = await showAppOptionsSheet<StaffRole>(
      context,
      title: 'תפקיד',
      selected: m.role,
      options: [for (final r in StaffRole.values) AppOption(r, roleLabel(r))],
    );
    if (picked == null || picked == m.role) return;
    await _run(() => _team.save(m.id, role: picked), done: 'התפקיד עודכן ל${roleLabel(picked)}');
  }

  Future<void> _setActive(TeamMember m, bool active) async {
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

  Future<void> _resend(TeamMember m) async {
    final invite = await _run(() => _team.resend(m.id));
    if (invite != null && mounted) await showInviteLinkSheet(context, name: m.name, invite: invite);
  }

  Future<void> _delete(TeamMember m) async {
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
      Navigator.of(context).pop();
      AppToast.show(context, '${m.name} נמחק מהצוות');
    }
  }

  Future<void> _edit(TeamMember m) => showEditMemberSheet(context, m);

  Future<void> _editHours(TeamMember m) => showEditHoursSheet(context, m);

  @override
  Widget build(BuildContext context) {
    final member = ref.watch(memberProvider(widget.memberId));
    final viewer = ref.watch(teamViewerProvider);
    if (member == null) {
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
        manage: viewer.isAdmin && !isMe
            ? MemberManagement(
                busy: _busy,
                onPickRole: () => _pickRole(member),
                onToggleActive: (v) => _setActive(member, v),
                onDelete: () => _delete(member),
              )
            : null,
        onEditHours: canEdit ? () => _editHours(member) : null,
        onResend: viewer.isAdmin && member.status == MemberStatus.invited ? () => _resend(member) : null,
      ),
      footer: canEdit
          ? SheetActions(primaryLabel: 'עריכת פרטים', onPrimary: _busy ? null : () => _edit(member), secondaryLabel: 'סגירה', onSecondary: () => Navigator.of(context).pop())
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
  Widget build(BuildContext context) {
    final c = context.colors;
    final hours = weekHours(member.workHours);
    final bio = member.bio?.trim() ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
          ],
        ),
        if (member.status == MemberStatus.invited) ...[
          const SizedBox(height: Space.lg),
          AppBanner(
            message: 'ההזמנה נשלחה ועדיין לא אושרה${member.inviteExpiresAt == null ? '' : ' · ${inviteExpiry(member.inviteExpiresAt)}'}.',
            tone: FeedbackTone.warning,
          ),
          if (onResend != null) ...[
            const SizedBox(height: Space.sm),
            AppButton(label: 'שליחת הזמנה מחדש', style: AppButtonStyle.secondary, size: AppButtonSize.small, icon: AppIcons.send, expand: true, onPressed: onResend),
          ],
        ],
        const SizedBox(height: Space.lg),
        const SectionHeader(title: 'פרטי קשר'),
        KeyValueRow(label: 'אימייל', valueWidget: _ltr(context, member.email)),
        KeyValueRow(label: 'טלפון', valueWidget: member.phone == null ? _muted(context, 'לא הוזן') : _ltr(context, member.phone!)),
        KeyValueRow(label: 'תיק עבודות', valueWidget: member.portfolioUrl == null ? _muted(context, 'לא הוזן') : _ltr(context, member.portfolioUrl!)),
        KeyValueRow(label: 'חבר מאז', value: monthYear(member.createdAt)),
        if (bio.isNotEmpty) ...[
          const SizedBox(height: Space.md),
          const SectionHeader(title: 'אודות'),
          Text(bio, style: AppText.bodyMedium.copyWith(color: c.textSecondary)),
        ],
        const SizedBox(height: Space.md),
        SectionHeader(title: 'שעות עבודה', actionLabel: onEditHours == null ? null : 'עריכה', onAction: onEditHours),
        if (hours.isEmpty)
          Padding(padding: const EdgeInsets.symmetric(vertical: Space.sm), child: Text('לא הוגדרו שעות עבודה.', style: AppText.bodyMedium.copyWith(color: c.textTertiary)))
        else
          for (final (day, range) in hours) KeyValueRow(label: day, valueWidget: _ltr(context, range)),
        const SizedBox(height: Space.md),
        const SectionHeader(title: 'סנכרון יומן'),
        KeyValueRow(
          label: 'יומן גוגל',
          valueWidget: StatusBadge(label: member.calendarConnected ? 'מחובר' : 'לא מחובר', tone: member.calendarConnected ? StatusTone.success : StatusTone.neutral),
        ),
        if (manage != null) ...[
          const SizedBox(height: Space.md),
          const SectionHeader(title: 'ניהול'),
          const SizedBox(height: Space.sm),
          AppSelectField(label: 'תפקיד', value: roleLabel(member.role), helper: roleHint(member.role), enabled: !manage!.busy, onTap: manage!.onPickRole),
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
              AppSwitch(value: member.active, semanticLabel: 'חשבון פעיל', onChanged: manage!.busy ? null : manage!.onToggleActive),
            ],
          ),
          const SizedBox(height: Space.lg),
          AppButton(label: 'מחיקת איש צוות', style: AppButtonStyle.danger, size: AppButtonSize.small, icon: AppIcons.trash, expand: true, onPressed: manage!.busy ? null : manage!.onDelete),
        ],
      ],
    );
  }

  /// E-mail, phone and times are Latin: they read left to right even on a right-to-left page, and stay on one line.
  static Widget _ltr(BuildContext context, String text) => Directionality(
    textDirection: TextDirection.ltr,
    child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelLarge.copyWith(color: context.colors.textPrimary)),
  );

  static Widget _muted(BuildContext context, String text) => Text(text, style: AppText.bodyMedium.copyWith(color: context.colors.textTertiary));
}

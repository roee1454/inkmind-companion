import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/team_models.dart';
import '../sheets/member_sheet.dart';
import '../state/team_state.dart';

/// A member's details beside the team list on a computer: the same sections as the phone's sheet, laid out as a page.
/// The name row carries the edit button; contact details and working hours stand in the first column, the calendar and,
/// for an admin looking at someone else, the management controls in the second.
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
    return AdaptiveColumns(
      narrowMaxWidth: 640,
      padding: const EdgeInsets.fromLTRB(Space.xl, Space.xl, Space.xl, Space.xxl),
      gap: Space.md,
      header: [
        ...details.header(
          context,
          trailing: [
            if (canEdit) AppButton(label: 'עריכת פרטים', icon: AppIcons.edit, size: AppButtonSize.small, onPressed: busy ? null : () => editMember(member)),
          ],
        ),
        const SizedBox(height: Space.xl),
      ],
      primary: [...details.contact(context), const SizedBox(height: Space.lg), ...details.hours(context)],
      secondary: [...details.calendar(context), ...details.management(context)],
    );
  }
}

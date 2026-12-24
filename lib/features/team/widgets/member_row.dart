import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/team_models.dart';
import '../logic/team_format.dart';

/// One member in the list: avatar, name and e-mail, and on the trailing side the role with the state beneath when it is not "active".
class MemberRow extends StatelessWidget {
  const MemberRow({super.key, required this.member, this.onTap, this.isMe = false, this.showDivider = true, this.selected = false});

  final TeamMember member;
  final VoidCallback? onTap;

  /// The signed-in member's own row says so.
  final bool isMe;
  final bool showDivider;

  /// The member open beside the list (computer).
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final inactive = member.status == MemberStatus.inactive;
    if (context.onCard) return _desk(c, inactive: inactive);
    final row = AppListRow(
      title: isMe ? '${member.name} (אני)' : member.name,
      subtitle: member.email,
      leading: MemberAvatar(member: member),
      onTap: onTap,
      showDivider: showDivider,
      selected: selected,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              StatusBadge(label: roleLabel(member.role), tone: roleTone(member.role), dot: false),
              if (member.status != MemberStatus.active) ...[
                const SizedBox(height: Space.xs),
                Text(
                  statusLabel(member.status),
                  style: AppText.caption.copyWith(color: member.status == MemberStatus.invited ? c.textWarning : c.textTertiary),
                ),
              ],
            ],
          ),
          const SizedBox(width: Space.sm),
          // chevron_right flips itself in right-to-left, so it points toward the end of the row (left in Hebrew).
          // AppListRow's own chevron uses the left glyph, which ends up pointing the wrong way there.
          AppGlyphIcon(AppIcons.forward, color: c.iconSecondary),
        ],
      ),
    );
    return inactive ? Opacity(opacity: 0.65, child: row) : row;
  }

  /// On a computer the row opens beside the list, so nothing points onward.
  Widget _desk(AppColors c, {required bool inactive}) => AppListRow(
    title: isMe ? '${member.name} (אני)' : member.name,
    subtitle: member.email,
    subtitleLtr: true,
    leading: Opacity(opacity: inactive ? 0.55 : 1, child: MemberAvatar(member: member, ring: selected)),
    onTap: onTap,
    showDivider: showDivider,
    selected: selected,
    muted: inactive && !selected,
    trailing: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        StatusBadge(label: roleLabel(member.role), tone: roleTone(member.role), dot: false, onTint: selected),
        if (member.status != MemberStatus.active)
          Text(
            statusLabel(member.status),
            style: member.status == MemberStatus.invited ? AppText.labelSmall.copyWith(color: c.textWarning) : AppText.caption.copyWith(color: c.textTertiary),
          ),
      ],
    ),
  );
}

/// The member's picture, or their initials while they have none (or it does not load).
class MemberAvatar extends StatelessWidget {
  const MemberAvatar({super.key, required this.member, this.size = AvatarSize.medium, this.ring = false});

  final TeamMember member;
  final AvatarSize size;

  /// An outline of the surface's colour, on a row that is tinted like the picture itself.
  final bool ring;

  @override
  Widget build(BuildContext context) => AppAvatar(
    size: size,
    ring: ring,
    initials: initialsOf(member.name),
    image: member.avatarUrl == null ? null : NetworkImage(member.avatarUrl!),
  );
}

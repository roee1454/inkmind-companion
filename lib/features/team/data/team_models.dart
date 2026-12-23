import '../../../core/auth/session.dart' show StaffRole;
import '../../onboarding/data/onboarding_models.dart' show WorkWindow;

export '../../../core/auth/session.dart' show StaffRole;
export '../../onboarding/data/onboarding_models.dart' show WorkWindow;

/// Where a member stands: signed in before, invited but not yet in, or switched off by an admin.
enum MemberStatus { active, invited, inactive }

/// What a member chose to be told about. The server lists and pushes notifications by it; each level holds the one before.
enum NotificationLevel {
  /// Only what concerns them: their customers, and for an owner or admin what concerns nobody in particular.
  mine,

  /// Also every system notification.
  system,

  /// Also every customer's WhatsApp message.
  everything,
}

/// One person on the studio's team, as the server describes them.
class TeamMember {
  const TeamMember({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.active,
    required this.portfolioUrl,
    required this.avatarUrl,
    required this.workHours,
    required this.invitePending,
    required this.inviteExpiresAt,
    required this.createdAt,
    this.calendarConnected = false,
    this.notificationsEnabled = true,
    this.notificationLevel = NotificationLevel.everything,
  });

  final String id;
  final String name;
  final String email;
  final String? phone;
  final StaffRole role;
  final bool active;
  final String? portfolioUrl;

  /// A time-limited link; the member is fetched again when it expires.
  final String? avatarUrl;
  final List<WorkWindow> workHours;

  /// An invite was sent and not accepted yet.
  final bool invitePending;
  final DateTime? inviteExpiresAt;
  final DateTime createdAt;

  /// Whether the member connected a Google calendar (from the studio's connections list, not the member itself).
  final bool calendarConnected;

  /// Off: nothing is pushed to any of the member's devices. The list in the app still follows [notificationLevel].
  final bool notificationsEnabled;
  final NotificationLevel notificationLevel;

  /// Inactive wins: a switched-off member cannot sign in whether or not an invite is still open.
  MemberStatus get status => !active
      ? MemberStatus.inactive
      : invitePending
      ? MemberStatus.invited
      : MemberStatus.active;

  bool get isOwner => role == StaffRole.owner;

  TeamMember copyWith({bool? calendarConnected, bool? notificationsEnabled, NotificationLevel? notificationLevel}) => TeamMember(
    id: id,
    name: name,
    email: email,
    phone: phone,
    role: role,
    active: active,
    portfolioUrl: portfolioUrl,
    avatarUrl: avatarUrl,
    workHours: workHours,
    invitePending: invitePending,
    inviteExpiresAt: inviteExpiresAt,
    createdAt: createdAt,
    calendarConnected: calendarConnected ?? this.calendarConnected,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    notificationLevel: notificationLevel ?? this.notificationLevel,
  );
}

/// The invite link the server returns once, and whether it also mailed it.
class MemberInvite {
  const MemberInvite({required this.inviteUrl, required this.emailSent});

  final String inviteUrl;
  final bool emailSent;
}

/// The team as last loaded; [offline] means the last refresh failed and these are the ones kept from before.
class TeamSnapshot {
  const TeamSnapshot({required this.members, this.offline = false});

  final List<TeamMember> members;
  final bool offline;
}

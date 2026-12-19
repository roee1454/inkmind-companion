import 'package:material_ui/material_ui.dart' show TimeOfDay;

/// What first-run setup still needs, in the order the server lists it.
/// What the server says is missing. [name] and [phone] are both asked on the wizard's details step.
enum GapStep { name, phone, portfolio, hours }

class OnboardingGap {
  const OnboardingGap({required this.step, required this.message});

  final GapStep step;

  /// Hebrew, from the server.
  final String message;
}

/// One block of working hours on a day. `dayOfWeek` counts from Sunday = 0.
class WorkWindow {
  const WorkWindow({required this.dayOfWeek, required this.start, required this.end});

  final int dayOfWeek;
  final TimeOfDay start;
  final TimeOfDay end;

  static TimeOfDay parse(String hhmm) => TimeOfDay(hour: int.parse(hhmm.substring(0, 2)), minute: int.parse(hhmm.substring(3, 5)));

  static String format(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}

/// The signed-in member's own details the wizard fills in.
class MemberProfile {
  const MemberProfile({required this.phone, required this.portfolioUrl, required this.workHours});

  final String? phone;
  final String? portfolioUrl;
  final List<WorkWindow> workHours;
}

/// The result of inviting a team member. The link is shown once: only its hash is stored.
class TeamInvite {
  const TeamInvite({required this.inviteUrl, required this.emailSent});

  final String inviteUrl;
  final bool emailSent;
}

enum InviteRole { staff, admin }

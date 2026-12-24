import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/ui.dart';
import '../../team/data/team_models.dart';
import '../../team/state/team_state.dart';
import '../logic/notification_choice_words.dart';
import '../widgets/notification_choice_panel.dart';

/// An owner or admin sets what reaches a member of the team. The member can change it again from their own account.
Future<void> showNotificationChoiceSheet(BuildContext context, TeamMember member) {
  final name = firstNameOf(member.name);
  return showAppSheet<void>(
    context,
    title: 'ההתראות של $name',
    subtitle: context.explain('הבחירה שמורה בחשבון של $name, ואפשר לשנות אותה גם משם.'),
    body: _MemberChoice(id: member.id),
  );
}

/// Follows the member in the loaded team, so the sheet shows what was just saved.
class _MemberChoice extends ConsumerWidget {
  const _MemberChoice({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final member = ref.watch(memberProvider(id));
    return member == null ? const SizedBox.shrink() : NotificationChoicePanel(member: member, self: false);
  }
}

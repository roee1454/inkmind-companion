import 'package:material_ui/material_ui.dart';

import '../../../ui/ui.dart';
import '../../customers/logic/customer_format.dart' show initialsOf;
import '../data/past_chat_models.dart';
import '../logic/past_words.dart';

/// Whoever a past chat was with, in a circle: their letters, or a figure when only their number is known.
class PastAvatar extends StatelessWidget {
  const PastAvatar(this.chat, {super.key, this.size = AvatarSize.medium});

  final PastChat chat;
  final AvatarSize size;

  @override
  Widget build(BuildContext context) {
    // Names of a phone's contacts hold anything: "דנה גב 2", "Lena (tourist)".
    final words = (chat.anyName ?? '').split(' ').where(RegExp(r'^\p{L}', unicode: true).hasMatch).join(' ');
    return AppAvatar(initials: words.isEmpty ? null : initialsOf(words), colorKey: chat.id, size: size);
  }
}

/// A row of the history archive: who, the last thing that was written, and when.
class PastChatRow extends StatelessWidget {
  const PastChatRow({super.key, required this.chat, required this.now, this.selected = false, this.showDivider = true, required this.onTap});

  final PastChat chat;
  final DateTime now;

  /// Open beside the list (on a computer).
  final bool selected;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppListRow(
    title: chat.title,
    subtitle: lastLine(chat.last),
    leading: PastAvatar(chat),
    trailing: ConversationTrailing(time: pastTime(chat.last.sentAt, now)),
    selected: selected,
    showDivider: showDivider,
    onTap: onTap,
  );
}

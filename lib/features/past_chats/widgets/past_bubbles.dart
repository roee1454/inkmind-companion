import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../chats/logic/chat_format.dart' show clock, dayLabel;
import '../data/past_chat_models.dart';

/// A message of the past: words only. What was a picture, a recording or a file says so.
class PastBubble extends StatelessWidget {
  const PastBubble(this.message, {super.key});

  final PastMessage message;

  @override
  Widget build(BuildContext context) {
    final icon = message.kind.icon;
    return MessageBubble(
      text: message.body,
      was: icon == null ? null : (icon, message.kind.label),
      sender: message.fromStudio ? MessageSender.staff : MessageSender.client,
      time: clock(message.sentAt.toLocal()),
    );
  }
}

/// [messages], oldest first, with the day above the first one of each day.
List<Widget> pastBubbles(List<PastMessage> messages, DateTime now) {
  final out = <Widget>[];
  DateTime? lastDay;
  for (final m in messages) {
    final at = m.sentAt.toLocal(), day = DateTime(at.year, at.month, at.day);
    if (day != lastDay) {
      out.add(
        Padding(
          key: ValueKey('past-day-$day'),
          padding: const EdgeInsets.only(top: Space.md, bottom: Space.xs),
          child: DaySeparator(dayLabel(m.sentAt, now)),
        ),
      );
      lastDay = day;
    }
    out.add(Padding(key: ValueKey('past-${m.id}'), padding: const EdgeInsets.only(top: Space.sm), child: PastBubble(m)));
  }
  return out;
}

import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../../ui/ui.dart';
import '../play_widgets.dart';

class MessagingSection extends StatefulWidget {
  const MessagingSection({super.key});

  @override
  State<MessagingSection> createState() => _MessagingSectionState();
}

class _MessagingSectionState extends State<MessagingSection> {
  final List<String> _sent = [];
  bool _botActive = true;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return PlaySection(
      title: 'שיחה ושורת כתיבה',
      children: [
        PlayDemo(
          label: 'שיחה: לקוח, בוט, צוות',
          child: Container(
            color: c.bgCanvas,
            padding: const EdgeInsets.all(Space.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                const DaySeparator('היום'),
                const MessageBubble(text: 'היי, אשמח לקבוע תור לקעקוע', sender: MessageSender.client, time: '14:30'),
                const MessageBubble(
                  text: 'שלום דנה! איזה גודל קעקוע חשבת עליו, ובאיזה אזור בגוף?',
                  sender: MessageSender.bot,
                  time: '14:30',
                  delivered: true,
                ),
                const MessageBubble(text: 'קטן, על פרק היד', sender: MessageSender.client, time: '14:32'),
                const MessageBubble(text: 'אני לוקח את זה מכאן, מחר בשעה 14:00 מתאים?', sender: MessageSender.staff, time: '14:35', delivered: true),
                for (final m in _sent) MessageBubble(text: m, sender: MessageSender.staff, time: 'עכשיו'),
                const TypingIndicator(),
              ],
            ),
          ),
        ),
        PlayDemo(
          label: 'שורת כתיבה',
          padded: false,
          child: ComposerBar(onSend: (text) => setState(() => _sent.add(text)), onAttach: () {}),
        ),
        PlayDemo(
          label: 'השתלטות על שיחה',
          padded: false,
          child: _botActive
              ? TakeoverBar.botActive(onTakeover: () => setState(() => _botActive = false))
              : TakeoverBar.youReply(onReturnToBot: () => setState(() => _botActive = true)),
        ),
      ],
    );
  }
}

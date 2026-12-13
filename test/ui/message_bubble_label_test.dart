import 'package:companion/features/chats/data/chat_models.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('a message shows who sent it: the bot, a staff member, nobody for the customer', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: Column(
            children: [
              MessageBubble(text: 'תשובת בוט', sender: MessageSender.bot, time: '10:00', senderLabel: 'הבוט'),
              MessageBubble(text: 'תשובת צוות', sender: MessageSender.staff, time: '10:01', senderLabel: 'דנה'),
              MessageBubble(text: 'שאלה', sender: MessageSender.client, time: '10:02'),
            ],
          ),
        ),
      ),
    );
    expect(find.text('הבוט'), findsOneWidget);
    expect(find.text('דנה'), findsOneWidget);
    expect(find.text('שאלה'), findsOneWidget);
    expect(find.text('צוות'), findsNothing);
  });
}

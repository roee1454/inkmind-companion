import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../chats/data/chats_repository.dart';
import '../../chats/modals/chat_modals.dart' show SendTemplateSheet;
import '../../chats/modals/sheet_frame.dart' show showSheet;
import '../../chats/state/chats_state.dart' show chatListProvider;
import '../data/past_chat_models.dart';

/// Writes to someone from the history. After so long only an approved template reaches them, and any of them will do.
/// Answers with the conversation it became, or null when nothing was sent.
Future<String?> showResumeSheet(BuildContext context, PastChat chat) async {
  String? conversation;
  await showSheet<bool>(
    context,
    (_) => SendTemplateSheet(
      title: 'חידוש השיחה',
      subtitle: 'בוחרים תבנית, רואים איך היא תיראה ושולחים',
      sendLabel: 'שליחה וחידוש השיחה',
      customerName: chat.anyName ?? '',
      send: (ref, template, values) async {
        try {
          conversation = await ref
              .read(chatsRepositoryProvider)
              .startWithTemplate(template: template, values: values, phone: chat.phone, customerName: chat.anyName);
        } on AppError catch (e) {
          return e.message;
        }
        // It is a conversation now: the inbox has it, and the history has not.
        await ref.read(chatListProvider.notifier).refresh();
        return null;
      },
    ),
  );
  return conversation;
}

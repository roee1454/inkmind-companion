import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../chats/modals/sheet_frame.dart';
import '../../customers/logic/customer_format.dart' show phoneDisplay;
import '../data/past_chats_file.dart';
import '../widgets/past_bubbles.dart';

/// A look at the last messages of a chat of the file, to decide whether to bring it. Answers with the decision: true to
/// bring it, false not to, null when it was only looked at.
Future<bool?> showPeekSheet(BuildContext context, {required FileChat chat, required bool picked}) =>
    showSheet<bool>(context, (_) => PeekSheet(chat: chat, picked: picked));

class PeekSheet extends StatelessWidget {
  const PeekSheet({super.key, required this.chat, required this.picked});

  final FileChat chat;
  final bool picked;

  /// Enough to tell who this is.
  static const _shown = 15;

  @override
  Widget build(BuildContext context) {
    final all = chat.messages, last = all.length > _shown ? all.sublist(all.length - _shown) : all;
    final phone = phoneDisplay(chat.phone);
    return SheetFrame(
      title: chat.title,
      subtitle: chat.title == phone ? null : phone,
      footer: SheetActions(
        primaryLabel: picked ? 'לא להביא את השיחה' : 'להביא את השיחה',
        onPrimary: () => Navigator.of(context).pop(!picked),
        secondaryLabel: 'סגירה',
        onSecondary: () => Navigator.of(context).pop(),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (last.length < all.length)
            Text(
              '${formatAmount(last.length)} ההודעות האחרונות מתוך ${formatAmount(all.length)}',
              style: context.under.copyWith(color: context.colors.textSecondary),
            ),
          ...pastBubbles(last, DateTime.now()),
        ],
      ),
    );
  }
}

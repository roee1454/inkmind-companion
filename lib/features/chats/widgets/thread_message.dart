import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../ui/ui.dart';
import '../data/chat_models.dart';
import '../data/chats_repository.dart';
import '../logic/message_quote.dart';
import '../logic/thread_view.dart';
import '../state/thread_state.dart';

/// One bubble of a conversation with everything it can be asked: an answer that quotes it, an emoji, its text. An album
/// ([messages] with more than one) is answered and marked as its last picture.
class ThreadMessage extends ConsumerWidget {
  const ThreadMessage({super.key, required this.chat, required this.messages, required this.footer, this.lit = false, required this.onJump, required this.child});

  final ChatSummary chat;
  final List<ChatMessage> messages;

  /// How the bottom of the thread looks now, which says whether anything can be sent.
  final ThreadFooter footer;
  final bool lit;

  /// Goes to the message with this id.
  final ValueChanged<String> onJump;
  final Widget child;

  /// WhatsApp takes no emoji for a message older than this.
  static const reactionLimit = Duration(days: 30);

  ChatMessage get _last => messages.last;

  void _answer(BuildContext context, WidgetRef ref) {
    final answering = ref.read(answeringProvider(chat.id).notifier);
    if (footer != ThreadFooter.botActive) return answering.to(_last);
    // The answer goes from staff, and the bot would speak over it.
    AppToast.show(
      context,
      'הבוט מנהל את השיחה. קחו אותה כדי לענות.',
      tone: FeedbackTone.info,
      actionLabel: 'קחו את השיחה',
      onAction: () async {
        final err = await ref.read(threadProvider(chat.id).notifier).takeOver();
        if (err == null) return answering.to(_last);
        if (context.mounted) AppToast.show(context, err, tone: FeedbackTone.danger);
      },
    );
  }

  Future<void> _react(BuildContext context, WidgetRef ref, String? emoji) async {
    final err = await ref.read(threadProvider(chat.id).notifier).react(_last, emoji);
    if (err != null && context.mounted) AppToast.show(context, err, tone: FeedbackTone.danger);
  }

  Future<void> _inspire(BuildContext context, WidgetRef ref) async {
    String? err;
    try {
      for (final m in messages) {
        await ref.read(chatsRepositoryProvider).setMediaCategory(m.id, MediaCategory.inspiration);
      }
    } on AppError catch (e) {
      err = e.message;
    }
    if (!context.mounted) return;
    AppToast.show(context, err ?? (messages.length == 1 ? 'התמונה נשמרה כהשראה' : 'התמונות נשמרו כהשראה'), tone: err == null ? FeedbackTone.success : FeedbackTone.danger);
    await ref.read(threadProvider(chat.id).notifier).refresh();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = _last, quoted = messages.first.quoted;
    final open = m.reachable && footer != ThreadFooter.disabled;
    final words = [for (final x in messages) if (x.body.trim().isNotEmpty) x.body.trim()].join('\n');
    final inspires = m.sender == MessageSender.client && messages.every((x) => x.isImage && !x.local) && messages.any((x) => x.mediaCategory != MediaCategory.inspiration);
    return MessageTouch(
      sender: m.sender,
      quote: quoted == null ? null : bubbleQuote(quoted, customer: chat.customerName, onTap: () => onJump(quoted.id)),
      customerReaction: messages.map((x) => x.customerReaction).nonNulls.lastOrNull,
      studioReaction: messages.map((x) => x.studioReaction).nonNulls.lastOrNull,
      words: !m.isVoice && !m.isImage && !m.isFile && m.attachment == null,
      lit: lit,
      onAnswer: open ? () => _answer(context, ref) : null,
      entries: () => [
        if (open) AppMenuEntry(label: 'תשובה', icon: AppIcons.reply, onSelected: () => _answer(context, ref)),
        if (words.isNotEmpty) AppMenuEntry(label: 'העתקת הטקסט', icon: AppIcons.copy, onSelected: () => copyText(context, words)),
        if (inspires) AppMenuEntry(label: 'שמירה כהשראה לפרויקט', icon: AppIcons.star, onSelected: () => _inspire(context, ref)),
      ],
      reactions: open && DateTime.now().difference(m.timestamp) < reactionLimit
          ? () => LiftReactions(picked: m.studioReaction, more: LiftReactions.all, onPick: (emoji) => _react(context, ref, emoji))
          : null,
      child: child,
    );
  }
}

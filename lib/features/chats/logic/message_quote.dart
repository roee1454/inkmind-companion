import 'package:flutter/foundation.dart' show VoidCallback;

import '../../../ui/ui.dart';
import '../data/chat_models.dart';

/// [q] as its quote shows it: whose it is ([customer] is the customer's name), and its words or what kind of thing it is.
BubbleQuote bubbleQuote(QuotedMessage q, {required String customer, VoidCallback? onTap}) {
  final (kind, icon) = switch (q.type) {
    'image' => ('תמונה', AppIcons.image),
    'audio' => ('הודעה קולית', AppIcons.mic),
    'video' => ('סרטון', AppIcons.play),
    'document' => ('קובץ', AppIcons.fileText),
    _ => ('הודעה', null),
  };
  final words = q.body.trim().replaceAll(RegExp(r'\s*\n\s*'), ' ');
  final (name, to) = switch (q.sender) {
    MessageSender.client => (customer.isEmpty ? 'הלקוח' : customer, customer.isEmpty ? 'ללקוח' : 'ל$customer'),
    MessageSender.bot => ('הבוט', 'לבוט'),
    MessageSender.staff => (q.senderName ?? 'צוות', 'ל${q.senderName ?? 'צוות'}'),
  };
  return BubbleQuote(name: name, to: to, text: words.isEmpty ? kind : words, icon: icon, onTap: onTap);
}

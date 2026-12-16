import '../../../ui/app_messaging.dart' show MessageSender;
import '../data/chat_models.dart';

/// Puts a freshly loaded tail of a thread together with what is on screen, so a reload never loses anything:
/// - messages before the page stay (pages loaded by scrolling up);
/// - messages after the page stay (a reload that started before a newer one landed answers with older data);
/// - messages made on this device stay at the end: a send still on its way, or one that failed and waits for
///   "try again". A send the page already holds (same text from staff, not older than the send) is dropped,
///   so it is not shown twice while its own answer is still coming.
List<ChatMessage> mergeThreadPage(
  List<ChatMessage> current,
  List<ChatMessage> page,
) {
  if (page.isEmpty) return current;
  final inPage = {for (final m in page) m.id};
  final first = page.first.timestamp;
  final last = page.last.timestamp;
  final older = current.where(
    (m) => !m.local && !inPage.contains(m.id) && m.timestamp.isBefore(first),
  );
  final newer = current.where(
    (m) => !m.local && !inPage.contains(m.id) && m.timestamp.isAfter(last),
  );
  final locals = current.where((m) => m.local && !_arrived(m, page));
  return [...older, ...page, ...newer, ...locals];
}

bool _arrived(ChatMessage local, List<ChatMessage> page) =>
    page.any((m) => _copyOf(m, local));

/// The server's message is the copy of this device's send: the same client id, or (from a server that keeps none) the
/// same text from staff, not older than the send.
bool _copyOf(ChatMessage m, ChatMessage local) {
  if (m.clientId != null) return m.clientId == local.clientId;
  return local.sending &&
      m.sender == MessageSender.staff &&
      m.body == local.body &&
      !m.timestamp.isBefore(
        local.timestamp.subtract(const Duration(minutes: 2)),
      );
}

/// Swaps a local message for the server's copy, or for itself marked failed (same id); when a reload already brought
/// the server's copy, the local one just goes.
List<ChatMessage> replaceLocal(
  List<ChatMessage> current,
  String localId,
  ChatMessage replacement,
) {
  final already = replacement.id != localId && current.any((m) => m.id == replacement.id);
  return [
    for (final m in current)
      if (m.id != localId) m else if (!already) replacement,
  ];
}

/// Puts one message the live stream sent into the thread: it replaces its older copy, or the local send it is the
/// server's copy of, or goes in by time.
List<ChatMessage> upsertMessage(List<ChatMessage> current, ChatMessage message) {
  if (current.any((m) => m.id == message.id)) {
    return [for (final m in current) m.id == message.id ? message : m];
  }
  final local = current.where((m) => m.local && _copyOf(message, m)).firstOrNull;
  if (local != null) {
    return [for (final m in current) identical(m, local) ? message : m];
  }
  final settled = current.where((m) => !m.local).toList();
  final at = settled.indexWhere((m) => m.timestamp.isAfter(message.timestamp));
  if (at >= 0) {
    settled.insert(at, message);
  } else {
    settled.add(message);
  }
  return [...settled, ...current.where((m) => m.local)];
}

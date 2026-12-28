import '../data/chat_models.dart';

/// The messages of [now] that came after what [before] had, in their order: those that arrived while the thread was open.
/// Older ones that were loaded are not among them, nor a send whose own copy came back from the server. After a long
/// silence a reload brings many at once; then none counts as just arrived.
List<ChatMessage> arrivalsIn(List<ChatMessage> before, List<ChatMessage> now, {int most = 6}) {
  if (identical(before, now)) return const [];
  final known = {for (final m in before) m.key};
  // This device's own sends stay at the end, so what arrives goes in before them.
  final last = now.lastIndexWhere((m) => !m.local && known.contains(m.key));
  final fresh = [
    for (final m in now.skip(last + 1))
      if (!known.contains(m.key)) m,
  ];
  return fresh.length > most ? const [] : fresh;
}

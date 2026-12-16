import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/ui.dart';
import '../data/chat_models.dart';
import '../logic/chat_format.dart';
import 'voice_player.dart';

/// A voice note in the thread, wired to the conversation's one player. The transcript is the bot's and is never shown.
class VoiceNoteMessage extends ConsumerWidget {
  const VoiceNoteMessage({super.key, required this.message});
  final ChatMessage message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = message;
    final player = ref.watch(voicePlayerProvider.select((p) => p.messageId == m.id ? p : null));
    final controls = ref.read(voicePlayerProvider.notifier);
    final playable = !m.local && (m.mediaUrl?.startsWith('http') ?? false);
    final info = m.audio ?? (m.localVoice == null ? null : VoiceInfo(duration: m.localVoice!.duration, waveform: m.localVoice!.waveform));
    return VoiceNoteBubble(
      sender: m.sender,
      time: clock(m.timestamp.toLocal()),
      duration: info?.duration ?? player?.duration,
      waveform: info?.waveform ?? const [],
      position: player?.position ?? Duration.zero,
      active: player != null,
      playing: player?.playing ?? false,
      loading: player?.loading ?? false,
      speed: ref.watch(voicePlayerProvider.select((p) => p.speed)),
      onTogglePlay: playable ? () => controls.toggle(m) : null,
      onSeek: playable ? (f) => controls.seek(m, f) : null,
      onSpeed: controls.cycleSpeed,
      delivered: m.status == DeliveryStatus.delivered || m.status == DeliveryStatus.read,
      pending: m.sending,
      senderLabel: switch (m.sender) {
        MessageSender.bot => 'הבוט',
        MessageSender.staff => m.senderName ?? 'צוות',
        MessageSender.client => null,
      },
    );
  }
}

import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/chat_models.dart';

/// Which voice note plays in the open conversation, and where. One at a time, as on WhatsApp: starting another stops it.
class VoicePlayback {
  const VoicePlayback({
    this.messageId,
    this.position = Duration.zero,
    this.duration,
    this.playing = false,
    this.loading = false,
    this.speed = 1,
  });

  /// The note playing or paused part-way; null when none is.
  final String? messageId;
  final Duration position;

  /// As the player measured it; a note without a server length uses this.
  final Duration? duration;
  final bool playing;
  final bool loading;
  final double speed;

  VoicePlayback copyWith({
    String? messageId,
    Duration? position,
    Duration? duration,
    bool? playing,
    bool? loading,
    double? speed,
  }) => VoicePlayback(
    messageId: messageId ?? this.messageId,
    position: position ?? this.position,
    duration: duration ?? this.duration,
    playing: playing ?? this.playing,
    loading: loading ?? this.loading,
    speed: speed ?? this.speed,
  );
}

/// Stops with the conversation: leaving it ends playback.
final voicePlayerProvider = NotifierProvider.autoDispose<VoicePlayer, VoicePlayback>(VoicePlayer.new);

class VoicePlayer extends Notifier<VoicePlayback> {
  static const speeds = [1.0, 1.5, 2.0];

  AudioPlayer? _player;

  AudioPlayer get _p {
    final existing = _player;
    if (existing != null) return existing;
    final p = AudioPlayer();
    _player = p;
    final subs = [
      p.onPositionChanged.listen((d) => state = state.copyWith(position: d)),
      p.onDurationChanged.listen((d) => state = state.copyWith(duration: d)),
      p.onPlayerStateChanged.listen(
        (s) => state = state.copyWith(playing: s == PlayerState.playing, loading: false),
      ),
      p.onPlayerComplete.listen((_) => state = VoicePlayback(speed: state.speed)),
    ];
    ref.onDispose(() {
      for (final s in subs) {
        unawaited(s.cancel());
      }
      unawaited(p.dispose());
    });
    return p;
  }

  @override
  VoicePlayback build() => const VoicePlayback();

  Future<void> toggle(ChatMessage m) async {
    final url = m.mediaUrl;
    if (url == null || !url.startsWith('http')) return;
    if (state.messageId == m.id) {
      if (state.playing) {
        await _p.pause();
      } else {
        await _p.resume();
      }
      return;
    }
    await _start(m, url);
  }

  /// Jumps to [fraction] of the note; a note that is not the current one starts playing from there.
  Future<void> seek(ChatMessage m, double fraction) async {
    final url = m.mediaUrl;
    if (url == null || !url.startsWith('http')) return;
    if (state.messageId != m.id) await _start(m, url);
    final total = m.audio?.duration ?? state.duration;
    if (total == null) return;
    final to = Duration(milliseconds: (total.inMilliseconds * fraction).round());
    state = state.copyWith(position: to);
    await _p.seek(to);
  }

  Future<void> cycleSpeed() async {
    final next = speeds[(speeds.indexOf(state.speed) + 1) % speeds.length];
    state = state.copyWith(speed: next);
    if (state.messageId != null) await _p.setPlaybackRate(next);
  }

  Future<void> _start(ChatMessage m, String url) async {
    state = VoicePlayback(messageId: m.id, duration: m.audio?.duration, loading: true, speed: state.speed);
    try {
      await _p.stop();
      await _p.play(UrlSource(url));
      await _p.setPlaybackRate(state.speed);
    } on Object {
      // A file the platform cannot play (or a link that expired): back to idle, the bubble shows play again.
      state = VoicePlayback(speed: state.speed);
    }
  }
}

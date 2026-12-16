import 'dart:async';
import 'dart:math' as math;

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
  final List<VoiceClip> _voices = [];
  final _FakeVoiceCapture _mic = _FakeVoiceCapture();
  bool _botActive = true;
  double _demoProgress = 0.35;
  bool _demoPlaying = false;
  double _demoSpeed = 1;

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
                VoiceNoteBubble(
                  sender: MessageSender.client,
                  time: '14:33',
                  duration: const Duration(seconds: 23),
                  waveform: _demoWave,
                  position: Duration(milliseconds: (23000 * _demoProgress).round()),
                  active: true,
                  playing: _demoPlaying,
                  speed: _demoSpeed,
                  onTogglePlay: () => setState(() => _demoPlaying = !_demoPlaying),
                  onSeek: (f) => setState(() => _demoProgress = f),
                  onSpeed: () => setState(() => _demoSpeed = _demoSpeed == 2 ? 1 : _demoSpeed + 0.5),
                ),
                for (final m in _sent) MessageBubble(text: m, sender: MessageSender.staff, time: 'עכשיו'),
                for (final v in _voices)
                  VoiceNoteBubble(
                    sender: MessageSender.staff,
                    senderLabel: 'רועי',
                    time: 'עכשיו',
                    duration: v.duration,
                    waveform: v.waveform,
                    delivered: true,
                    onTogglePlay: () {},
                  ),
                const TypingIndicator(),
              ],
            ),
          ),
        ),
        PlayDemo(
          label: 'שורת כתיבה',
          padded: false,
          child: ComposerBar(
            onSend: (text) => setState(() => _sent.add(text)),
            onAttach: () {},
            voice: _mic,
            onVoice: (clip) => setState(() => _voices.add(clip)),
          ),
        ),
        PlayDemo(
          label: 'הודעה קולית: לקוח, בוט, נשלחת, עוד לא מוכנה',
          child: Container(
            color: c.bgCanvas,
            padding: const EdgeInsets.all(Space.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                VoiceNoteBubble(
                  sender: MessageSender.client,
                  time: '09:12',
                  duration: const Duration(minutes: 1, seconds: 4),
                  waveform: _demoWave.reversed.toList(),
                  onTogglePlay: () {},
                ),
                VoiceNoteBubble(
                  sender: MessageSender.bot,
                  senderLabel: 'הבוט',
                  time: '09:13',
                  duration: const Duration(seconds: 8),
                  waveform: _demoWave,
                  onTogglePlay: () {},
                ),
                VoiceNoteBubble(
                  sender: MessageSender.staff,
                  senderLabel: 'רועי',
                  time: '09:14',
                  duration: const Duration(seconds: 12),
                  waveform: _demoWave,
                  pending: true,
                ),
                const VoiceNoteBubble(
                  sender: MessageSender.client,
                  time: '09:15',
                  duration: null,
                  waveform: [],
                  loading: true,
                  onTogglePlay: null,
                ),
              ],
            ),
          ),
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

final List<int> _demoWave = [
  for (var i = 0; i < voiceWaveformBars; i++) (40 + 45 * math.sin(i * 0.55) * math.cos(i * 0.17)).abs().round().clamp(6, 100),
];

/// A microphone that hears a wave: the playground records without a real one.
class _FakeVoiceCapture implements VoiceCapture {
  final StreamController<double> _levels = StreamController.broadcast();
  Timer? _timer;
  var _t = 0;

  @override
  Stream<double> get levels => _levels.stream;

  @override
  Future<bool> start() async {
    _timer = Timer.periodic(const Duration(milliseconds: 80), (_) {
      _t++;
      _levels.add((0.5 + 0.45 * math.sin(_t * 0.4) * math.cos(_t * 0.13)).clamp(0.0, 1.0));
    });
    return true;
  }

  @override
  Future<RecordedAudio?> stop() async {
    _timer?.cancel();
    return const RecordedAudio(bytes: [0], mimeType: 'audio/mp4', filename: 'voice.m4a');
  }

  @override
  Future<void> cancel() async => _timer?.cancel();
}

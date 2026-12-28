import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../../ui/ui.dart';
import '../play_widgets.dart';
import 'bubble_states_demo.dart';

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
  final List<String> _tray = ['גב-סקיצה.jpg', 'הצעת-מחיר.pdf', 'רפרנס-2.jpg'];

  void _view(int index) => showImageViewer(
    context,
    images: const [
      ViewerImage(url: _rose, downloadUrl: _rose, caption: 'משהו כזה, רק עדין יותר', label: 'דנה כהן'),
      ViewerImage(url: _shape, downloadUrl: _shape, label: 'דנה כהן'),
    ],
    initialIndex: index,
    onDownload: (_) => AppToast.show(context, 'התמונה נשמרה'),
  );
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
                  status: DeliveryStatus.read,
                ),
                const MessageBubble(text: 'קטן, על פרק היד', sender: MessageSender.client, time: '14:32'),
                const MessageBubble(text: 'משהו כזה', was: (AppIcons.image, 'תמונה'), sender: MessageSender.client, time: '14:32'),
                const MessageBubble(text: 'אני לוקח את זה מכאן, מחר בשעה 14:00 מתאים?', sender: MessageSender.staff, time: '14:35', status: DeliveryStatus.read),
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
                    status: DeliveryStatus.read,
                    onTogglePlay: () {},
                  ),
                const TypingIndicator(),
              ],
            ),
          ),
        ),
        const PlayDemo(label: 'הבועה בכל מצב: מגיעה, נשלחת, נקראת, נכשלת', padded: false, child: BubbleStatesDemo(picture: _rose)),
        PlayDemo(
          label: 'שאלה שהועברה לצוות, והתשובה',
          child: Container(
            color: c.bgCanvas,
            padding: const EdgeInsets.all(Space.md),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 4,
              children: [
                MessageBubble(text: 'ויש חניה ליד הסטודיו?', sender: MessageSender.client, time: '14:40'),
                MessageNote(text: 'השאלה הועברה לצוות', side: MessageSender.client),
                MessageBubble(
                  text: 'את זה אני בודק עם הצוות ונחזור אלייך כאן. בינתיים, יש לך העדפה לשעה ביום?',
                  sender: MessageSender.bot,
                  time: '14:40',
                  status: DeliveryStatus.read,
                ),
                SizedBox(height: 8),
                MessageNote(text: 'תשובה לשאלה: יש חניה ליד הסטודיו?', side: MessageSender.staff, icon: AppIcons.checkCircle),
                MessageBubble(
                  text: 'לגבי החניה: יש חניון ציבורי ממש מול הסטודיו, הכניסה מרחוב הרצל.',
                  sender: MessageSender.staff,
                  senderLabel: 'רועי',
                  time: '15:02',
                  status: DeliveryStatus.read,
                ),
              ],
            ),
          ),
        ),
        const PlayDemo(
          label: 'ציטוט של הלקוח (בגיליון תשובה)',
          child: QuotedText(
            label: 'נועה שאל/ה:',
            text: 'ויש חניה ליד הסטודיו?',
            meta: 'נשאל לפני 20 דקות · בקשה: קעקוע אצל רואי, איסוף פרטים',
          ),
        ),
        PlayDemo(
          label: 'תמונות וקבצים בשיחה',
          child: Container(
            color: c.bgCanvas,
            padding: const EdgeInsets.all(Space.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                MediaImageBubble(
                  url: _rose,
                  pixelWidth: 160,
                  pixelHeight: 120,
                  caption: 'משהו כזה, רק עדין יותר',
                  sender: MessageSender.client,
                  time: '14:31',
                  onTap: () => _view(0),
                ),
                MediaImageBubble(
                  url: _shape,
                  pixelWidth: 120,
                  pixelHeight: 160,
                  sender: MessageSender.client,
                  time: '14:31',
                  onTap: () => _view(1),
                ),
                const MediaFileBubble(
                  name: 'הצעת-מחיר-דנה.pdf',
                  mime: 'application/pdf',
                  bytes: 182400,
                  sender: MessageSender.staff,
                  time: '14:40',
                  status: DeliveryStatus.read,
                ),
                const MediaFileBubble(
                  name: 'סקיצה-סופית.png',
                  mime: 'image/png',
                  bytes: 2400000,
                  sender: MessageSender.staff,
                  time: 'עכשיו',
                  status: DeliveryStatus.sending,
                  progress: 0.45,
                ),
              ],
            ),
          ),
        ),
        PlayDemo(
          label: 'קבצים שמחכים לשליחה',
          padded: false,
          child: Column(
            children: [
              AttachmentTray(
                children: [
                  for (final name in _tray)
                    AttachmentTile(
                      name: name,
                      mime: name.endsWith('.pdf') ? 'application/pdf' : 'image/jpeg',
                      bytes: name.endsWith('.pdf') ? null : UriData.parse(_rose).contentAsBytes(),
                      size: 820000,
                      onRemove: () => setState(() => _tray.remove(name)),
                    ),
                ],
              ),
              ComposerBar(onSend: (_) {}, onAttach: () {}, hasAttachments: _tray.isNotEmpty),
            ],
          ),
        ),
        PlayDemo(
          label: 'תמונות השראה בכרטיס הערכה',
          child: ImageStrip(urls: const [_rose, _shape], onOpen: _view),
        ),
        PlayDemo(
          label: 'קובץ ברשימה (אסמכתאות בפרויקט)',
          child: Column(
            children: [
              FileRow(
                title: 'מקדמה · ₪300',
                subtitle: 'נשלחה לפני 5 ימים',
                url: _shape,
                mime: 'image/jpeg',
                onTap: () => _view(1),
              ),
              FileRow(
                title: 'תשלום · ₪1,200',
                subtitle: 'נשלחה היום',
                mime: 'application/pdf',
                trailing: const StatusBadge(label: 'ממתין לאימות', tone: StatusTone.warning),
                onTap: () {},
              ),
            ],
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
                  status: DeliveryStatus.sending,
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

// Two small sample pictures, so the demos draw without a network.
const _rose =
    'data:image/jpeg;base64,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';
const _shape =
    'data:image/jpeg;base64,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';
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

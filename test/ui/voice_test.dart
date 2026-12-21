import 'dart:async';

import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import '../support/finders.dart';

class _Mic implements VoiceCapture {
  _Mic({this.allowed = true});
  final bool allowed;
  final StreamController<double> _levels = StreamController.broadcast();
  int starts = 0;
  int stops = 0;
  int cancels = 0;

  void hear(double level) => _levels.add(level);

  @override
  Stream<double> get levels => _levels.stream;

  @override
  Future<bool> start() async {
    starts++;
    return allowed;
  }

  @override
  Future<RecordedAudio?> stop() async {
    stops++;
    return const RecordedAudio(bytes: [1, 2, 3], mimeType: 'audio/mp4', filename: 'voice.m4a');
  }

  @override
  Future<void> cancel() async => cancels++;
}

Widget _app(Widget child) => MaterialApp(
  theme: AppTheme.light,
  home: Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(body: Align(alignment: Alignment.bottomCenter, child: child)),
  ),
);

void main() {
  group('waveformFromLevels', () {
    test('scales the loudest moment to 100 and keeps the bar count', () {
      final w = waveformFromLevels([0.1, 0.5, 0.25, 0.5], bars: 4);
      expect(w, [20, 100, 50, 100]);
      expect(waveformFromLevels(const [], bars: 5), [0, 0, 0, 0, 0]);
      expect(waveformFromLevels(const [0.2], bars: 3), hasLength(3));
    });
  });

  test('formatVoiceDuration', () {
    expect(formatVoiceDuration(const Duration(seconds: 7)), '0:07');
    expect(formatVoiceDuration(const Duration(minutes: 12, seconds: 40)), '12:40');
  });

  group('VoiceRecordController', () {
    late _Mic mic;
    late List<VoiceClip> clips;
    late List<String> messages;
    late VoiceRecordController v;

    setUp(() {
      mic = _Mic();
      clips = [];
      messages = [];
      v = VoiceRecordController(capture: mic, onClip: clips.add, onMessage: messages.add);
    });
    tearDown(() => v.dispose());

    Future<void> hold(Duration d) async {
      v.press(const Offset(100, 500));
      await Future<void>.delayed(Duration.zero);
      mic.hear(0.4);
      mic.hear(0.8);
      await Future<void>.delayed(d);
    }

    test('hold and release sends the recording with its waveform', () async {
      await hold(const Duration(milliseconds: 750));
      v.release();
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(clips, hasLength(1));
      expect(clips.single.audio.filename, 'voice.m4a');
      expect(clips.single.duration.inMilliseconds, greaterThanOrEqualTo(700));
      expect(clips.single.waveform, hasLength(voiceWaveformBars));
      expect(clips.single.waveform.reduce((a, b) => a > b ? a : b), 100);
      expect(v.phase, VoiceRecordPhase.idle);
    });

    test('a tap is not a recording: it is thrown away and the hint is shown', () async {
      await hold(const Duration(milliseconds: 50));
      v.release();
      await Future<void>.delayed(Duration.zero);
      expect(clips, isEmpty);
      expect(mic.cancels, 1);
      expect(messages.single, contains('החזיקו'));
    });

    test('sliding toward the reading side (right in Hebrew) cancels', () async {
      await hold(const Duration(milliseconds: 10));
      v.move(const Offset(160, 505), rtl: true);
      expect(v.slide, greaterThan(0.5));
      v.move(const Offset(230, 505), rtl: true);
      await Future<void>.delayed(Duration.zero);
      expect(v.phase, VoiceRecordPhase.idle);
      expect(mic.cancels, 1);
      expect(clips, isEmpty);
    });

    test('sliding up locks: letting go keeps recording until send', () async {
      await hold(const Duration(milliseconds: 10));
      v.move(const Offset(100, 420), rtl: true);
      expect(v.phase, VoiceRecordPhase.locked);
      v.release();
      expect(v.phase, VoiceRecordPhase.locked);
      await Future<void>.delayed(const Duration(milliseconds: 750));
      await v.send();
      expect(clips, hasLength(1));
    });

    test('without the microphone it says so and records nothing', () async {
      v.dispose();
      mic = _Mic(allowed: false);
      v = VoiceRecordController(capture: mic, onClip: clips.add, onMessage: messages.add);
      v.press(Offset.zero);
      await Future<void>.delayed(Duration.zero);
      expect(v.phase, VoiceRecordPhase.idle);
      expect(messages.single, contains('מיקרופון'));
    });
  });

  testWidgets('an empty composer offers the mic, text turns it into send', (tester) async {
    await tester.pumpWidget(_app(ComposerBar(onSend: (_) {}, voice: _Mic(), onVoice: (_) {})));
    expect(find.byGlyph(AppIcons.mic), findsOneWidget);
    expect(find.byGlyph(AppIcons.send), findsNothing);
    await tester.enterText(find.byType(TextField), 'היי');
    await tester.pump();
    expect(find.byGlyph(AppIcons.mic), findsNothing);
    expect(find.byGlyph(AppIcons.send), findsOneWidget);
  });

  testWidgets('holding the mic shows the recording strip and the lock', (tester) async {
    await tester.pumpWidget(_app(ComposerBar(onSend: (_) {}, voice: _Mic(), onVoice: (_) {})));
    final gesture = await tester.startGesture(tester.getCenter(find.byGlyph(AppIcons.mic)));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('החליקו לביטול'), findsOneWidget);
    expect(find.byGlyph(AppIcons.lock), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await gesture.cancel();
    await tester.pump(const Duration(milliseconds: 200));
  });

  testWidgets('a voice note bubble shows its length and plays', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(
        VoiceNoteBubble(
          sender: MessageSender.client,
          time: '14:30',
          duration: const Duration(seconds: 23),
          waveform: List.filled(voiceWaveformBars, 50),
          onTogglePlay: () => taps++,
        ),
      ),
    );
    expect(find.text('0:23'), findsOneWidget);
    await tester.tap(find.byGlyph(AppIcons.play));
    expect(taps, 1);
  });
}

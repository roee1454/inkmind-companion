import 'dart:async';

import 'package:cross_file/cross_file.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../../ui/ui.dart';
import 'browser_capture_io.dart' if (dart.library.js_interop) 'browser_capture_web.dart';

/// The phone's microphone through the `record` plugin. Records AAC where the platform can, else Opus; the server turns
/// either into a WhatsApp voice note. The browser uses its own capture (browser_capture_web.dart).
class RecordVoiceCapture implements VoiceCapture {
  final AudioRecorder _recorder = AudioRecorder();
  final StreamController<double> _levels = StreamController.broadcast();
  StreamSubscription<Amplitude>? _amplitude;
  AudioEncoder _encoder = AudioEncoder.aacLc;

  @override
  Stream<double> get levels => _levels.stream;

  @override
  Future<bool> start() async {
    if (!await _recorder.hasPermission()) return false;
    _encoder = await _recorder.isEncoderSupported(AudioEncoder.aacLc) ? AudioEncoder.aacLc : AudioEncoder.opus;
    final stamp = DateTime.now().millisecondsSinceEpoch;
    // The browser keeps the recording in memory and ignores the path.
    final path = kIsWeb ? 'voice-$stamp' : '${(await getTemporaryDirectory()).path}/voice-$stamp.${_extension()}';
    await _recorder.start(
      RecordConfig(
        encoder: _encoder,
        bitRate: 64000,
        sampleRate: 44100,
        numChannels: 1,
        autoGain: true,
        echoCancel: true,
        noiseSuppress: true,
      ),
      path: path,
    );
    _amplitude = _recorder
        .onAmplitudeChanged(const Duration(milliseconds: 80))
        // dBFS, about -50 (a quiet room) to 0 (loud).
        .listen((a) => _levels.add(((a.current + 50) / 50).clamp(0.0, 1.0)));
    return true;
  }

  @override
  Future<RecordedAudio?> stop() async {
    await _amplitude?.cancel();
    final path = await _recorder.stop();
    if (path == null) return null;
    final bytes = await XFile(path).readAsBytes();
    return RecordedAudio(bytes: bytes, mimeType: _mime(), filename: 'voice.${_extension()}');
  }

  @override
  Future<void> cancel() async {
    await _amplitude?.cancel();
    await _recorder.cancel();
  }

  void dispose() {
    unawaited(_amplitude?.cancel());
    unawaited(_recorder.dispose());
    unawaited(_levels.close());
  }

  String _extension() => _encoder == AudioEncoder.aacLc ? 'm4a' : (kIsWeb ? 'webm' : 'ogg');
  String _mime() => _encoder == AudioEncoder.aacLc ? 'audio/mp4' : (kIsWeb ? 'audio/webm' : 'audio/ogg');
}

/// The microphone of the open conversation; released when it closes. In the browser the microphone itself stays open
/// between recordings, so Safari does not ask for it on every press.
final voiceCaptureProvider = Provider.autoDispose<VoiceCapture>((ref) {
  final browser = browserVoiceCapture();
  if (browser != null) {
    ref.onDispose(() => unawaited(browser.cancel()));
    return browser;
  }
  final capture = RecordVoiceCapture();
  ref.onDispose(capture.dispose);
  return capture;
});

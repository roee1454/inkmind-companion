import 'dart:async';
import 'dart:js_interop';
import 'dart:math' as math;

import 'package:web/web.dart' as web;

import '../../../ui/ui.dart';

/// The browser's microphone, opened once and kept. Safari, above all as an app on the Home Screen, asks for the
/// microphone on every `getUserMedia` call, and the `record` plugin makes two per recording (a permission check, then
/// the take), so it asked twice for each press. Here one stream serves every recording until the page is hidden or the
/// microphone sits unused for [_idle]; recordings are `MediaRecorder` takes on that stream.
VoiceCapture? browserVoiceCapture() => _BrowserVoiceCapture();

/// How long the microphone stays open after the last recording (the browser shows it as in use meanwhile).
const _idle = Duration(minutes: 10);

/// The stream outlives one conversation, so opening the next one asks nothing either.
class _Mic {
  static web.MediaStream? _stream;
  static Timer? _release;
  static bool _watching = false;

  static bool get _live =>
      _stream != null && _stream!.getAudioTracks().toDart.any((t) => t.readyState == 'live');

  static Future<web.MediaStream?> open() async {
    _release?.cancel();
    if (_live) return _stream;
    try {
      _stream = await web.window.navigator.mediaDevices
          .getUserMedia(
            web.MediaStreamConstraints(
              audio: web.MediaTrackConstraints(
                echoCancellation: true.toJS,
                noiseSuppression: true.toJS,
                autoGainControl: true.toJS,
                channelCount: 1.toJS,
              ),
            ),
          )
          .toDart;
    } on Object {
      _stream = null;
    }
    if (!_watching) {
      _watching = true;
      web.document.addEventListener(
        'visibilitychange',
        ((web.Event _) {
          if (web.document.visibilityState == 'hidden') close();
        }).toJS,
      );
    }
    return _stream;
  }

  /// Done with a recording: the microphone closes after [_idle] unless another one starts.
  static void idle() {
    _release?.cancel();
    _release = Timer(_idle, close);
  }

  static void close() {
    _release?.cancel();
    for (final t in _stream?.getTracks().toDart ?? const <web.MediaStreamTrack>[]) {
      t.stop();
    }
    _stream = null;
  }
}

class _BrowserVoiceCapture implements VoiceCapture {
  final StreamController<double> _levels = StreamController.broadcast();
  web.MediaRecorder? _recorder;
  final List<web.Blob> _chunks = [];
  Completer<void>? _stopped;
  web.AudioContext? _context;
  Timer? _meter;

  @override
  Stream<double> get levels => _levels.stream;

  @override
  Future<bool> start() async {
    final stream = await _Mic.open();
    if (stream == null) return false;
    final type = _types.firstWhere((t) => web.MediaRecorder.isTypeSupported(t), orElse: () => '');
    final recorder = type.isEmpty
        ? web.MediaRecorder(stream)
        : web.MediaRecorder(stream, web.MediaRecorderOptions(mimeType: type));
    _chunks.clear();
    final stopped = _stopped = Completer<void>();
    recorder.ondataavailable = ((web.BlobEvent e) {
      if (e.data.size > 0) _chunks.add(e.data);
    }).toJS;
    recorder.onstop = ((web.Event _) {
      if (!stopped.isCompleted) stopped.complete();
    }).toJS;
    recorder.start();
    _recorder = recorder;
    _listen(stream);
    return true;
  }

  /// Loudness from an analyser on the same stream, about twelve times a second.
  void _listen(web.MediaStream stream) {
    try {
      final context = _context ??= web.AudioContext();
      unawaited(context.resume().toDart);
      final analyser = context.createAnalyser()..fftSize = 1024;
      final source = context.createMediaStreamSource(stream)..connect(analyser);
      final samples = JSFloat32Array.withLength(1024);
      _meter = Timer.periodic(const Duration(milliseconds: 80), (_) {
        analyser.getFloatTimeDomainData(samples);
        var sum = 0.0;
        for (final s in samples.toDart) {
          sum += s * s;
        }
        final rms = math.sqrt(sum / 1024);
        final db = rms > 0 ? 20 * math.log(rms) / math.ln10 : -100.0;
        // dBFS, about -50 (a quiet room) to 0 (loud).
        _levels.add(((db + 50) / 50).clamp(0.0, 1.0));
      });
      _disconnect = () => source.disconnect();
    } on Object {
      // No levels is only a flat waveform; the recording itself goes on.
    }
  }

  void Function()? _disconnect;

  Future<void> _end() async {
    _meter?.cancel();
    _meter = null;
    _disconnect?.call();
    _disconnect = null;
    final recorder = _recorder;
    _recorder = null;
    if (recorder != null && recorder.state != 'inactive') {
      recorder.stop();
      await _stopped?.future.timeout(const Duration(seconds: 3), onTimeout: () {});
    }
    _Mic.idle();
  }

  @override
  Future<RecordedAudio?> stop() async {
    final type = _recorder?.mimeType ?? '';
    await _end();
    if (_chunks.isEmpty) return null;
    final mime = type.isNotEmpty ? type.split(';').first : _chunks.first.type.split(';').first;
    final blob = web.Blob(_chunks.toJS, web.BlobPropertyBag(type: mime));
    _chunks.clear();
    final bytes = (await blob.arrayBuffer().toDart).toDart.asUint8List();
    if (bytes.isEmpty) return null;
    return RecordedAudio(bytes: bytes, mimeType: mime, filename: 'voice.${_extension(mime)}');
  }

  @override
  Future<void> cancel() async {
    await _end();
    _chunks.clear();
  }
}

/// AAC first (Safari records it, and every phone plays it), then Opus.
const _types = ['audio/mp4', 'audio/webm;codecs=opus', 'audio/ogg;codecs=opus', 'audio/webm'];

String _extension(String mime) => switch (mime) {
  'audio/mp4' => 'm4a',
  'audio/ogg' => 'ogg',
  _ => 'webm',
};

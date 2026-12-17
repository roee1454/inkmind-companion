import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import 'microphone_permission.dart';

MicrophonePermissionService createMicrophonePermissionService() =>
    const _WebMicrophonePermission();

class _WebMicrophonePermission implements MicrophonePermissionService {
  const _WebMicrophonePermission();

  bool get _hasApi =>
      (web.window.navigator as JSObject).has('mediaDevices') &&
      web.window.isSecureContext;

  /// The Permissions API answers `granted` for a site whose microphone is set to Allow (in Safari: Website Settings).
  /// Some browsers (older Safari, a Home Screen app) cannot answer for the microphone; that reads as "not decided", since
  /// the only way to find out is to ask.
  @override
  Future<MicrophonePermission> status() async {
    if (!_hasApi) return MicrophonePermission.unsupported;
    try {
      final result = await web.window.navigator.permissions
          .query({'name': 'microphone'}.jsify() as JSObject)
          .toDart;
      return switch (result.state) {
        'granted' => MicrophonePermission.granted,
        'denied' => MicrophonePermission.blocked,
        _ => MicrophonePermission.undecided,
      };
    } on Object {
      return MicrophonePermission.undecided;
    }
  }

  @override
  Future<MicrophonePermission> request() async {
    if (!_hasApi) return MicrophonePermission.unsupported;
    // Called in the same turn as the tap (no `await` first), or iOS drops the request.
    final asked = web.window.navigator.mediaDevices
        .getUserMedia(web.MediaStreamConstraints(audio: true.toJS))
        .toDart;
    try {
      final stream = await asked;
      for (final track in stream.getTracks().toDart) {
        track.stop();
      }
      return MicrophonePermission.granted;
    } on Object catch (error) {
      final name = (error as JSObject)
          .getProperty<JSAny?>('name'.toJS)
          .dartify();
      return name == 'NotFoundError' || name == 'NotReadableError'
          ? MicrophonePermission.unsupported
          : MicrophonePermission.blocked;
    }
  }

  /// A page cannot open the browser's settings; the card explains where to find them.
  @override
  Future<bool> openSettings() async => false;
}

import 'package:permission_handler/permission_handler.dart';

import 'microphone_permission.dart';

MicrophonePermissionService createMicrophonePermissionService() =>
    const _NativeMicrophonePermission();

class _NativeMicrophonePermission implements MicrophonePermissionService {
  const _NativeMicrophonePermission();

  @override
  Future<MicrophonePermission> status() async =>
      _from(await Permission.microphone.status);

  @override
  Future<MicrophonePermission> request() async =>
      _from(await Permission.microphone.request());

  @override
  Future<bool> openSettings() => openAppSettings();

  /// permission_handler reports "never asked" as `denied`; only a refusal the system will not repeat is `permanentlyDenied`.
  MicrophonePermission _from(PermissionStatus s) => switch (s) {
    PermissionStatus.granted ||
    PermissionStatus.provisional ||
    PermissionStatus.limited => MicrophonePermission.granted,
    PermissionStatus.denied => MicrophonePermission.undecided,
    PermissionStatus.permanentlyDenied => MicrophonePermission.blocked,
    PermissionStatus.restricted => MicrophonePermission.unsupported,
  };
}

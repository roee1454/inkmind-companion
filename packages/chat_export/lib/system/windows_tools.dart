import 'dart:ffi';
import 'dart:io';

import 'system_tools.dart';

class WindowsTools extends SystemTools {
  const WindowsTools(super.run);

  static const _service = 'Apple Mobile Device Service';

  @override
  Future<PhoneSupport> phoneSupport() async {
    if (!await run.succeeds('sc.exe', ['query', _service])) return PhoneSupport.missing;
    // `sc` says that it worked also for a service that stopped.
    final running = await run.succeeds('powershell.exe', [
      '-NoProfile', '-Command', "if ((Get-Service '$_service').Status -ne 'Running') { exit 1 }", //
    ]);
    return running ? PhoneSupport.working : PhoneSupport.stopped;
  }

  /// Apple's own package, through Windows' package manager. Windows asks the person to allow it.
  @override
  Future<bool> fixPhoneSupport() async {
    if (await phoneSupport() == PhoneSupport.stopped) {
      await run.succeeds('powershell.exe', [
        '-NoProfile', '-Command', "Start-Process sc.exe -ArgumentList 'start \"$_service\"' -Verb RunAs -WindowStyle Hidden -Wait", //
      ]);
      return await phoneSupport() == PhoneSupport.working;
    }
    await run.succeeds('winget.exe', [
      'install', '--exact', '--id', 'Apple.AppleMobileDeviceSupport', '--source', 'winget', //
      '--accept-package-agreements', '--accept-source-agreements', '--disable-interactivity',
    ]);
    // Its service may take a moment more to start, and the watch sees it when it does.
    return await phoneSupport() != PhoneSupport.missing;
  }

  /// The "Apple Devices" app in Microsoft's store brings the same service.
  @override
  Future<void> Function()? get openPhoneSupportPage =>
      () => run.succeeds('explorer.exe', ['ms-windows-store://pdp/?ProductId=9NP83LWLPZ9K']);

  @override
  Future<void> show(File file) => run.succeeds('explorer.exe', ['/select,', file.path]);

  @override
  Future<void Function()> stayAwake() async {
    const untilToldOtherwise = 0x80000000, systemStaysOn = 0x00000001;
    final setState = DynamicLibrary.open('kernel32.dll')
        .lookupFunction<Uint32 Function(Uint32), int Function(int)>('SetThreadExecutionState');
    setState(untilToldOtherwise | systemStaysOn);
    return () => setState(untilToldOtherwise);
  }
}

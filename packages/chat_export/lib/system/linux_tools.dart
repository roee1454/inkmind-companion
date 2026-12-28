import 'dart:io';

import 'system_tools.dart';

class LinuxTools extends SystemTools {
  const LinuxTools(super.run);

  static const _places = ['/usr/bin/usbmuxd', '/usr/sbin/usbmuxd', '/usr/local/sbin/usbmuxd'];

  /// How each family of systems installs a package, by the program it does it with.
  static const _installers = {
    'pacman': ['-S', '--needed', '--noconfirm', 'usbmuxd'],
    'apt-get': ['install', '-y', 'usbmuxd'],
    'dnf': ['install', '-y', 'usbmuxd'],
    'zypper': ['--non-interactive', 'install', 'usbmuxd'],
  };

  /// usbmuxd is started by the system when an iPhone is plugged in and ends when it is pulled out, so one that is installed
  /// and does not run is only waiting.
  @override
  Future<PhoneSupport> phoneSupport() async {
    for (final place in _places) {
      if (await run.exists(place)) return PhoneSupport.working;
    }
    return PhoneSupport.missing;
  }

  /// pkexec shows the system's own window that asks for the password.
  @override
  Future<bool> fixPhoneSupport() async {
    for (final MapEntry(key: installer, value: arguments) in _installers.entries) {
      if (await run.exists('/usr/bin/$installer')) return run.succeeds('pkexec', ['/usr/bin/$installer', ...arguments]);
    }
    return false;
  }

  @override
  Future<void> show(File file) async {
    final shown = await run.succeeds('gdbus', [
      'call', '--session', '--dest', 'org.freedesktop.FileManager1', '--object-path', '/org/freedesktop/FileManager1', //
      '--method', 'org.freedesktop.FileManager1.ShowItems', "['${file.uri}']", '',
    ]);
    // A file manager that cannot point at the file still opens its folder.
    if (!shown) await run.succeeds('xdg-open', [file.parent.path]);
  }

  @override
  Future<void Function()> stayAwake() async {
    final awake = await run.start('systemd-inhibit', [
      '--what=idle:sleep', '--who=Chat Export', '--why=Copying chats from an iPhone', 'tail', '--pid=$pid', '-f', '/dev/null', //
    ]);
    return () => awake?.stop();
  }
}

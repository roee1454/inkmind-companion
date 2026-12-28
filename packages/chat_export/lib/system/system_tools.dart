import 'dart:io';

import 'commands.dart';
import 'linux_tools.dart';
import 'mac_tools.dart';
import 'windows_tools.dart';

/// What lets the computer talk to an iPhone: Apple's service on Windows, usbmuxd on Linux. A Mac has it built in.
enum PhoneSupport {
  /// It is there, and may only be waiting for a phone.
  working,
  stopped,
  missing,
}

/// The computer's own tools, each system by its own programs.
abstract class SystemTools {
  const SystemTools(this.run);

  factory SystemTools.ofThisComputer([Commands run = const Commands()]) => switch (Platform.operatingSystem) {
    'macos' => MacTools(run),
    'windows' => WindowsTools(run),
    _ => LinuxTools(run),
  };

  final Commands run;

  Future<PhoneSupport> phoneSupport();

  /// Installs what is missing, or starts what stopped. The system itself asks the person for a password or a yes. True when
  /// it worked.
  Future<bool> fixPhoneSupport();

  /// Opens the place to get it from by hand, for when [fixPhoneSupport] could not. Null when there is none.
  Future<void> Function()? get openPhoneSupportPage => null;

  /// Shows the file in the computer's file manager.
  Future<void> show(File file);

  /// Keeps the computer from falling asleep until the answer is called: an iPhone's backup breaks off when it does.
  Future<void Function()> stayAwake();

  /// Opens the settings page that lets this program see other programs' files. Null when the system has no such lock.
  Future<void> Function()? get openFileAccess => null;
}

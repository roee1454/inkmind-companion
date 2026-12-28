import 'dart:io';

import 'system_tools.dart';

class MacTools extends SystemTools {
  const MacTools(super.run);

  @override
  Future<PhoneSupport> phoneSupport() async => PhoneSupport.working;

  @override
  Future<bool> fixPhoneSupport() async => true;

  @override
  Future<void> show(File file) => run.succeeds('open', ['-R', file.path]);

  @override
  Future<void Function()> stayAwake() async {
    // -w ends it with the app, also when the app ends badly.
    final awake = await run.start('caffeinate', ['-i', '-m', '-s', '-w', '$pid']);
    return () => awake?.stop();
  }

  @override
  Future<void> Function()? get openFileAccess =>
      () => run.succeeds('open', ['x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles']);
}

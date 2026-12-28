import 'dart:io';

import 'package:chat_export/system/linux_tools.dart';
import 'package:chat_export/system/mac_tools.dart';
import 'package:chat_export/system/system_tools.dart';
import 'package:chat_export/system/windows_tools.dart';
import 'package:flutter_test/flutter_test.dart';

import 'stand_ins.dart';

void main() {
  group('Linux', () {
    test('usbmuxd that is installed is only waiting for a phone', () async {
      expect(await LinuxTools(HandCommands(files: {'/usr/sbin/usbmuxd'})).phoneSupport(), PhoneSupport.working);
      expect(await LinuxTools(HandCommands()).phoneSupport(), PhoneSupport.missing);
    });

    for (final (installer, line) in [
      ('pacman', 'pkexec /usr/bin/pacman -S --needed --noconfirm usbmuxd'),
      ('apt-get', 'pkexec /usr/bin/apt-get install -y usbmuxd'),
      ('dnf', 'pkexec /usr/bin/dnf install -y usbmuxd'),
      ('zypper', 'pkexec /usr/bin/zypper --non-interactive install usbmuxd'),
    ]) {
      test('installs it with $installer', () async {
        final run = HandCommands(files: {'/usr/bin/$installer'});
        expect(await LinuxTools(run).fixPhoneSupport(), isTrue);
        expect(run.ran, [line]);
      });
    }

    test('says that it did not work when the password was not given, or there is no installer it knows', () async {
      expect(await LinuxTools(HandCommands(files: {'/usr/bin/pacman'}, fails: {'pkexec'})).fixPhoneSupport(), isFalse);
      expect(await LinuxTools(HandCommands()).fixPhoneSupport(), isFalse);
    });

    test('opens the folder when the file manager cannot point at the file', () async {
      final run = HandCommands(fails: {'gdbus'});
      await LinuxTools(run).show(File('/home/dana/Downloads/chats.json'));
      expect(run.ran.last, 'xdg-open /home/dana/Downloads');
    });

    test('is awake only while asked to be', () async {
      final run = HandCommands();
      final sleep = await LinuxTools(run).stayAwake();
      expect(run.running, 1);
      expect(run.ran.single, startsWith('systemd-inhibit --what=idle:sleep'));
      sleep();
      expect(run.running, 0);
    });
  });

  group('Mac', () {
    test('has what it needs, and shows, wakes and opens its settings by its own tools', () async {
      final run = HandCommands();
      final mac = MacTools(run);
      expect(await mac.phoneSupport(), PhoneSupport.working);
      await mac.show(File('/Users/dana/Downloads/chats.json'));
      (await mac.stayAwake())();
      await mac.openFileAccess!();
      expect(run.ran, [
        'open -R /Users/dana/Downloads/chats.json',
        'caffeinate -i -m -s -w $pid',
        'open x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles',
      ]);
      expect(run.running, 0);
    });
  });

  group('Windows', () {
    test('tells a service that is not there from one that stopped', () async {
      expect(await WindowsTools(HandCommands(fails: {'sc.exe query'})).phoneSupport(), PhoneSupport.missing);
      expect(await WindowsTools(HandCommands(fails: {'powershell.exe'})).phoneSupport(), PhoneSupport.stopped);
      expect(await WindowsTools(HandCommands()).phoneSupport(), PhoneSupport.working);
    });

    test("installs Apple's package when it is missing", () async {
      final run = HandCommands(fails: {'sc.exe query'});
      expect(await WindowsTools(run).fixPhoneSupport(), isFalse, reason: 'it is still not there');
      expect(run.ran, contains(startsWith('winget.exe install --exact --id Apple.AppleMobileDeviceSupport')));
    });

    test('starts it when it stopped, and installs nothing', () async {
      final run = HandCommands(fails: {'powershell.exe -NoProfile -Command if'});
      await WindowsTools(run).fixPhoneSupport();
      expect(run.ran, contains(contains('-Verb RunAs')));
      expect(run.ran, isNot(contains(startsWith('winget'))));
    });

    test('shows the file in its folder', () async {
      final run = HandCommands();
      await WindowsTools(run).show(File(r'C:\Users\Dana\Downloads\chats.json'));
      expect(run.ran.single, r'explorer.exe /select, C:\Users\Dana\Downloads\chats.json');
    });
  });
}

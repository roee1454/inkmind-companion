import 'package:flutter/foundation.dart' show TargetPlatform;

/// The desktop program that saves the phone's chats to a file (`packages/chat_export`). Its addresses stay the same from
/// one version to the next.
const _releases = 'https://github.com/roee1454/inkmind-companion/releases';

/// The page with the program for every kind of computer.
const exportProgramPage = '$_releases/tag/chat-export-latest';

/// The program for the computer the app runs on, in a browser or not; null on a phone, where there is nothing to do with it.
Uri? exportProgramFor(TargetPlatform platform) {
  final file = switch (platform) {
    TargetPlatform.windows => 'chat-export-windows.exe',
    TargetPlatform.macOS => 'chat-export-mac.dmg',
    TargetPlatform.linux => 'chat-export-linux.tar.gz',
    _ => null,
  };
  return file == null ? null : Uri.parse('$_releases/download/chat-export-latest/$file');
}

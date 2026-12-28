import 'package:flutter/foundation.dart' show TargetPlatform;

/// The desktop program that saves the phone's chats to a file (`packages/chat_export`). Its addresses stay the same from
/// one version to the next.
const _releases = 'https://github.com/roee1454/inkmind-companion/releases';

/// The page with every version of the program.
const exportProgramPage = '$_releases/tag/chat-export-latest';

/// The program for the computer the app runs on, in a browser or not; null where it does not run: on a phone, and on a Mac,
/// for which there is no version yet.
Uri? exportProgramFor(TargetPlatform platform) {
  final file = switch (platform) {
    TargetPlatform.windows => 'chat-export-windows.exe',
    TargetPlatform.linux => 'chat-export-linux.tar.gz',
    _ => null,
  };
  return file == null ? null : Uri.parse('$_releases/download/chat-export-latest/$file');
}

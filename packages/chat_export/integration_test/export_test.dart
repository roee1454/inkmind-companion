import 'dart:convert';
import 'dart:io';

import 'package:chat_export/app.dart';
import 'package:chat_export/export/engine.dart';
import 'package:chat_export/export/export_session.dart';
import 'package:chat_export/export/export_step.dart';
import 'package:chat_export/export/folders.dart';
import 'package:chat_export/system/system_tools.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inkmind_ui/ui/ui.dart';

import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

/// The whole way on a real computer: this app, the packed engine (CHAT_EXPORT_ENGINE) and the made-up iPhone that
/// USBMUXD_SOCKET_ADDRESS leads to. The workflow runs it on Windows, a Mac and Linux.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('from the cable to the file', (tester) async {
    final home = await Directory.systemTemp.createTemp('chat-export');
    final folders = Folders(Directory('${home.path}/own'), downloads: Directory('${home.path}/Downloads'));
    await folders.clean();
    final session = ExportSession(
      engine: EngineProcess.beside(File(Platform.resolvedExecutable)),
      tools: SystemTools.ofThisComputer(),
      folders: folders,
    );
    Future<void> until<T extends ExportStep>() async {
      for (var i = 0; i < 600 && session.step is! T; i++) {
        if (session.step case ProblemStep(:final problem, :final detail)) fail('$problem: $detail');
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(session.step, isA<T>());
      await tester.pump(const Duration(seconds: 1));
    }

    await tester.pumpWidget(ChatExportApp(session: session));
    session.lookForPhone();
    await until<ReadyStep>();
    await tester.tap(find.widgetWithText(AppButton, 'להעתיק את השיחות'));
    await until<DoneStep>();

    final file = (session.step as DoneStep).file!;
    final chats = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    expect(chats['format'], 'past-chats');
    expect(chats['chats'], hasLength((session.step as DoneStep).summary.chats));
    expect(Directory(folders.work).listSync(), isEmpty, reason: 'nothing of the phone stays behind');

    await session.close();
    await tester.pumpWidget(const SizedBox());
    await home.delete(recursive: true);
  });
}

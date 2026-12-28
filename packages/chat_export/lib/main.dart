import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'export/engine.dart';
import 'export/export_session.dart';
import 'export/folders.dart';
import 'system/system_tools.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final folders = await Folders.ofThisComputer();
  await folders.clean();
  final session = ExportSession(
    engine: EngineProcess.beside(File(Platform.resolvedExecutable)),
    tools: SystemTools.ofThisComputer(),
    folders: folders,
  );
  runApp(ChatExportApp(session: session));
  await session.lookForPhone();
}

import 'dart:async';
import 'dart:io';

import 'package:chat_export/export/engine.dart';
import 'package:chat_export/export/engine_events.dart';
import 'package:chat_export/export/export_session.dart';
import 'package:chat_export/export/export_step.dart';
import 'package:chat_export/export/folders.dart';
import 'package:chat_export/system/commands.dart';
import 'package:chat_export/system/system_tools.dart';

/// An engine whose events the test sends.
class HandEngine implements Engine {
  final List<HandRun> runs = [];

  HandRun get last => runs.last;

  @override
  Future<EngineRun> start(String command, Map<String, Object?> request) async {
    runs.add(HandRun(command, request));
    return last;
  }
}

class HandRun implements EngineRun {
  HandRun(this.command, this.request);

  final String command;
  final Map<String, Object?> request;
  bool stopped = false;
  final _events = StreamController<EngineEvent>();

  @override
  Stream<EngineEvent> get events => _events.stream;

  void say(Map<String, dynamic> line) => _events.add(EngineEvent.fromJson(line)!);

  @override
  Future<void> stop() async {
    if (stopped) return;
    stopped = true;
    if (command == 'export') _events.add(const ExportCancelled());
  }
}

/// A computer that writes down what it was asked to run.
class HandCommands implements Commands {
  HandCommands({this.files = const {}, this.fails = const {}});

  final Set<String> files;

  /// The programs that do not work here, by their first words.
  final Set<String> fails;
  final List<String> ran = [];
  int running = 0;

  @override
  Future<bool> succeeds(String program, List<String> arguments) async {
    final line = [program, ...arguments].join(' ');
    ran.add(line);
    return !fails.any(line.startsWith);
  }

  @override
  Future<Running?> start(String program, List<String> arguments) async {
    ran.add([program, ...arguments].join(' '));
    running++;
    return Running(() => running--);
  }

  @override
  Future<bool> exists(String file) async => files.contains(file);
}

/// A computer where everything is as it should be.
class HandTools extends SystemTools {
  HandTools([this.support = PhoneSupport.working]) : super(HandCommands());

  PhoneSupport support;
  final List<String> shown = [];
  int awake = 0;

  @override
  Future<PhoneSupport> phoneSupport() async => support;

  @override
  Future<bool> fixPhoneSupport() async => support == PhoneSupport.working;

  @override
  Future<void> show(File file) async => shown.add(file.path);

  @override
  Future<void Function()> stayAwake() async {
    awake++;
    return () => awake--;
  }
}

ExportSession sessionWith(Engine engine, {SystemTools? tools, Folders? folders}) => ExportSession(
  engine: engine,
  tools: tools ?? HandTools(),
  folders: folders ?? Folders(Directory('/nowhere')),
  now: () => DateTime(2026, 12, 28, 18),
);

const phoneReady = {
  'event': 'device',
  'state': 'ready',
  'udid': '00008110-MADEUP',
  'name': 'iPhone של דנה',
  'version': '19.2',
  'encrypted': false,
  'apps': ['whatsapp_business'],
};

/// A session that stands at one step.
class StillSession extends ExportSession {
  StillSession(this._still, {SystemTools? tools})
    : super(engine: HandEngine(), tools: tools ?? HandTools(), folders: Folders(Directory('/nowhere')));

  final ExportStep _still;

  @override
  ExportStep get step => _still;
}

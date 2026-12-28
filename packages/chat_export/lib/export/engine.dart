import 'dart:async';
import 'dart:convert';
import 'dart:ffi' show Abi;
import 'dart:io';

import 'engine_events.dart';
import 'problem.dart';

/// The program that talks to the iPhone and reads WhatsApp's databases (see engine/): a process of its own beside the app,
/// which gets one line of JSON and answers in lines of JSON until it is done.
abstract interface class Engine {
  Future<EngineRun> start(String command, Map<String, Object?> request);
}

abstract interface class EngineRun {
  /// Ends with the process. An export always ends in [ExportDone], [ExportFailed] or [ExportCancelled].
  Stream<EngineEvent> get events;

  /// Asks the engine to stop and to clean up after itself, and ends when it has.
  Future<void> stop();
}

class EngineProcess implements Engine {
  const EngineProcess(this.program);

  /// The engine that is packed with the app. CHAT_EXPORT_ENGINE names another one while the app is being worked on.
  factory EngineProcess.beside(File app) {
    final named = Platform.environment['CHAT_EXPORT_ENGINE'];
    if (named != null && named.isNotEmpty) return EngineProcess(named);
    // A Mac app is for both kinds of Mac, and an engine only for the one it was packed on, so it carries two.
    final folder = Platform.isMacOS
        ? app.parent.parent.uri.resolve('Resources/engine/${Abi.current() == Abi.macosArm64 ? 'arm64' : 'x86_64'}/')
        : app.parent.uri.resolve('engine/');
    return EngineProcess(File.fromUri(folder.resolve(Platform.isWindows ? 'chat-export-engine.exe' : 'chat-export-engine')).path);
  }

  final String program;

  @override
  Future<EngineRun> start(String command, Map<String, Object?> request) async {
    final Process process;
    try {
      process = await Process.start(program, [command]);
    } on ProcessException catch (error) {
      return _NoRun(ExportFailed(ExportProblem.unexpected, '$error'));
    }
    return _ProcessRun(process, request);
  }
}

class _ProcessRun implements EngineRun {
  _ProcessRun(this._process, Map<String, Object?> request) {
    // A process that is gone closes its end, and the write fails here and not where it was asked for.
    _process.stdin.done.ignore();
    _send(request);
    _process.stderr.transform(const Utf8Decoder(allowMalformed: true)).listen((words) {
      _complaints = '$_complaints$words';
      if (_complaints.length > _kept) _complaints = _complaints.substring(_complaints.length - _kept);
    });
  }

  final Process _process;
  String _complaints = '';

  /// How much of what the engine says on its error stream is worth keeping.
  static const _kept = 4000;

  /// A copy may take a moment to let go of the phone.
  static const _patience = Duration(seconds: 8);

  @override
  late final Stream<EngineEvent> events = _read().asBroadcastStream();

  Stream<EngineEvent> _read() async* {
    var ended = false;
    await for (final line in _process.stdout.transform(utf8.decoder).transform(const LineSplitter())) {
      final event = _event(line);
      if (event == null) continue;
      ended = event is ExportDone || event is ExportFailed || event is ExportCancelled || event is BackupsFound;
      yield event;
    }
    final code = await _process.exitCode;
    if (!ended) yield ExportFailed(ExportProblem.unexpected, 'The engine ended with $code. $_complaints'.trim());
  }

  /// Null for what is not the engine's own words: a library of its may print something.
  static EngineEvent? _event(String line) {
    try {
      return EngineEvent.fromJson(jsonDecode(line) as Map<String, dynamic>);
    } on FormatException {
      return null;
    }
  }

  void _send(Map<String, Object?> line) => _process.stdin.writeln(jsonEncode(line));

  Future<void>? _stopping;

  @override
  Future<void> stop() => _stopping ??= _stop();

  Future<void> _stop() async {
    _send(const {'command': 'cancel'});
    await _process.exitCode.timeout(
      _patience,
      onTimeout: () {
        _process.kill(ProcessSignal.sigkill);
        return _process.exitCode;
      },
    );
  }
}

/// The engine could not even start.
class _NoRun implements EngineRun {
  const _NoRun(this._why);

  final ExportFailed _why;

  @override
  Stream<EngineEvent> get events => Stream.value(_why);

  @override
  Future<void> stop() async {}
}

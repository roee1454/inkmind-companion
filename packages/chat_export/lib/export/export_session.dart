import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../system/system_tools.dart';
import 'engine.dart';
import 'engine_events.dart';
import 'export_step.dart';
import 'folders.dart';
import 'problem.dart';
import 'remaining_time.dart';

/// One export from the first look for an iPhone to the file. It starts the engine, turns what it says into the [step] the
/// person sees, and uses the computer's own tools on the way.
class ExportSession extends ChangeNotifier {
  ExportSession({required this.engine, required this.tools, required this.folders, this.now = DateTime.now});

  final Engine engine;
  final SystemTools tools;
  final Folders folders;
  final DateTime Function() now;

  ExportStep get step => _step;
  ExportStep _step = const PhoneStep(null);

  /// The engine does one thing at a time: a new run begins once the one before it let go of the phone.
  EngineRun? _run;
  int _turn = 0;
  bool _closed = false;

  void Function()? _letSleep;
  final _copying = Stopwatch();

  void _show(ExportStep step) {
    if (_closed) return;
    _step = step;
    notifyListeners();
  }

  Future<void> _start(String command, Map<String, Object?> request, void Function(EngineEvent) onEvent) async {
    final turn = ++_turn;
    await _run?.stop();
    if (turn != _turn || _closed) return;
    final run = await engine.start(command, request);
    if (turn != _turn || _closed) return run.stop();
    _run = run;
    run.events.listen((event) {
      if (turn == _turn) onEvent(event);
    });
  }

  // ---- The iPhone

  Future<void> lookForPhone() {
    _show(const PhoneStep(null));
    return _watch();
  }

  Future<void> _watch() => _start('watch', {'state': folders.state}, _onWatch);

  Future<void> _onWatch(EngineEvent event) async {
    if (event is ExportFailed) return _show(ProblemStep(event.problem, detail: event.detail));
    if (event is! DeviceChanged) return;
    final phone = event.phone;
    if (phone != null) return _show(_ready(phone));
    // A phone that is on the screen already is only being looked at again.
    if (event.state == DeviceState.reading && _step is ReadyStep) return;
    var state = event.state;
    var support = PhoneSupport.working;
    if (state == DeviceState.noDriver) {
      final turn = _turn;
      support = await tools.phoneSupport();
      if (turn != _turn) return;
      // On Linux nothing answers until a phone is plugged in.
      if (support == PhoneSupport.working) state = DeviceState.none;
    }
    _show(PhoneStep(state, name: event.name, support: support));
  }

  ExportStep _ready(ChatSource source) {
    if (source.apps.isEmpty) return ProblemStep(ExportProblem.whatsappMissing, source: source);
    final before = _step;
    if (before is ReadyStep && before.source.name == source.name && source.apps.contains(before.app)) {
      return ReadyStep(source, app: before.app, wrongPassword: before.wrongPassword);
    }
    return ReadyStep(source, app: source.apps.first);
  }

  Future<void> fixPhoneSupport() async {
    final step = _step;
    if (step is! PhoneStep || step.fixing) return;
    _show(PhoneStep(DeviceState.noDriver, support: step.support, fixing: true));
    final fixed = await tools.fixPhoneSupport();
    // The watch may have seen the phone meanwhile.
    if (_step case PhoneStep(fixing: true)) {
      if (fixed) return lookForPhone();
      _show(PhoneStep(DeviceState.noDriver, support: step.support, fixFailed: true));
    }
  }

  // ---- A backup that is already here

  Future<void> lookForBackups() {
    _show(const BackupsStep(null));
    return _start('backups', const {}, (event) {
      if (event is BackupsFound) _show(BackupsStep(event.backups, closed: event.closed));
      if (event is ExportFailed) _show(ProblemStep(event.problem, detail: event.detail));
    });
  }

  Future<void> lookInFolder(String folder) {
    final before = _step is BackupsStep ? _step as BackupsStep : const BackupsStep([]);
    _show(const BackupsStep(null));
    return _start('backups', {'folder': folder}, (event) {
      if (event is ExportFailed) _show(ProblemStep(event.problem, detail: event.detail));
      if (event is! BackupsFound) return;
      switch (event.backups) {
        case []:
          _show(BackupsStep(before.backups ?? const [], closed: before.closed, nothingThere: true));
        case [final only]:
          choose(only);
        case final several:
          _show(BackupsStep(several));
      }
    });
  }

  void choose(BackupSource backup) => _show(_ready(backup));

  // ---- The copy

  void chooseApp(WhatsApp app) {
    if (_step case final ReadyStep ready) _show(ready.withApp(app));
  }

  Future<void> copy({String password = ''}) async {
    final ready = _step;
    if (ready is! ReadyStep) return;
    final ReadyStep(:source, :app) = ready;
    _copying
      ..stop()
      ..reset();
    _show(CopyStep(source, stage: source is PhoneSource ? ExportStage.connecting : ExportStage.reading));
    _letSleep ??= await tools.stayAwake();
    await _start('export', {
      'app': app.id,
      'work': folders.work,
      'state': folders.state,
      'output': folders.output,
      if (password.isNotEmpty) 'password': password,
      ...switch (source) {
        PhoneSource(:final udid) => {'udid': udid},
        BackupSource(:final path) => {'backup': path},
      },
    }, (event) => _onCopy(event, source, app));
  }

  Future<void> _onCopy(EngineEvent event, ChatSource source, WhatsApp app) async {
    final copy = _step;
    if (copy is! CopyStep) return;
    switch (event) {
      // It did not let go when it was asked to, and was ended.
      case ExportFailed() when copy.stopping:
        await _stopped(source, app);
      case StageStarted(:final stage):
        _show(copy.copyWith(stage: stage, passcode: false));
      case Progressed(:final percent):
        // From here and not from the start: until its passcode is typed the iPhone sends nothing.
        _copying.start();
        // The iPhone counts again when it finds more to send; a bar that goes back says nothing true.
        final most = percent > copy.percent ? percent : copy.percent;
        _show(
          copy.copyWith(
            percent: most,
            left: remainingTime(percent: most, elapsed: _copying.elapsed),
          ),
        );
      case PasscodeAsked(:final waiting):
        _copying
          ..stop()
          ..reset();
        _show(copy.copyWith(passcode: waiting));
      case ExportDone(:final summary):
        _wake();
        final file = await folders.keep(now());
        _show(DoneStep(summary, file: file, fromPhone: source is PhoneSource));
      case ExportFailed(problem: ExportProblem.wrongPassword || ExportProblem.passwordNeeded):
        _wake();
        _show(ReadyStep(_withPassword(source), app: app, wrongPassword: event.problem == ExportProblem.wrongPassword));
        if (source is PhoneSource) await _watch();
      case ExportFailed(:final problem, :final detail):
        _wake();
        _show(ProblemStep(problem, detail: detail, source: source));
      case ExportCancelled():
        await _stopped(source, app);
      case DeviceChanged() || BackupsFound():
        break;
    }
  }

  Future<void> _stopped(ChatSource source, WhatsApp app) async {
    _wake();
    if (source is PhoneSource) return lookForPhone();
    _show(ReadyStep(source, app: app));
  }

  /// The phone said that its backups have no password, and turned out to have one.
  static ChatSource _withPassword(ChatSource source) => switch (source) {
    PhoneSource() => PhoneSource(udid: source.udid, name: source.name, encrypted: true, apps: source.apps),
    BackupSource() => BackupSource(path: source.path, date: source.date, name: source.name, encrypted: true, apps: source.apps),
  };

  void _wake() {
    _letSleep?.call();
    _letSleep = null;
  }

  /// First asks: a copy that stops starts over the next time.
  void askToStop() {
    if (_step case final CopyStep copy) _show(copy.copyWith(asksToStop: true));
  }

  void goOn() {
    if (_step case final CopyStep copy) _show(copy.copyWith(asksToStop: false));
  }

  Future<void> stop() async {
    if (_step case final CopyStep copy) _show(copy.copyWith(asksToStop: false, stopping: true));
    await _run?.stop();
  }

  // ---- The file

  Future<void> showFile() async {
    if (_step case DoneStep(:final file?)) await tools.show(file);
  }

  /// Puts the file where the person picked.
  Future<void> saveTo(String path) async {
    final done = _step;
    if (done is! DoneStep) return;
    try {
      final waiting = done.file == null ? File(folders.output) : done.file!;
      final saved = await waiting.copy(path);
      if (done.file == null) await waiting.delete();
      _show(DoneStep(done.summary, file: saved, fromPhone: done.fromPhone));
    } on FileSystemException {
      _show(DoneStep(done.summary, file: done.file, fromPhone: done.fromPhone, saveFailed: true));
    }
  }

  /// Ends what is running, with the app.
  Future<void> close() async {
    _closed = true;
    _wake();
    await _run?.stop();
    await folders.close();
  }
}

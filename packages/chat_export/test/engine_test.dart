@TestOn('!windows')
library;

import 'dart:io';

import 'package:chat_export/export/engine.dart';
import 'package:chat_export/export/engine_events.dart';
import 'package:chat_export/export/problem.dart';
import 'package:flutter_test/flutter_test.dart';

/// The real process around made-up engines, each a few lines of shell. The engine itself is tested in engine/tests.
void main() {
  late Directory folder;

  setUp(() async => folder = await Directory.systemTemp.createTemp('engine-test'));
  tearDown(() => folder.delete(recursive: true));

  Future<EngineRun> run(String script) async {
    final file = File('${folder.path}/engine');
    await file.writeAsString('#!/bin/sh\n$script\n');
    await Process.run('chmod', ['+x', file.path]);
    return EngineProcess(file.path).start('export', {'app': 'whatsapp'});
  }

  test('gets its request, and its lines come back as events', () async {
    final engine = await run(r'''
read request
echo "$request" > "$(dirname "$0")/request"
echo '{"event": "stage", "stage": "copying"}'
echo 'a library that talks'
echo '{"event": "something new"}'
echo '{"event": "done", "chats": 2, "messages": 5}'
''');
    final events = await engine.events.toList();
    expect(events, [isA<StageStarted>(), isA<ExportDone>()]);
    expect(await File('${folder.path}/request').readAsString(), '{"app":"whatsapp"}\n');
  });

  test('an engine that breaks ends in a problem with its last words', () async {
    final engine = await run('echo "it broke" >&2; exit 3');
    final failed = await engine.events.single as ExportFailed;
    expect(failed.problem, ExportProblem.unexpected);
    expect(failed.detail, allOf(contains('3'), contains('it broke')));
  });

  test('stops when asked, also twice and right at the start', () async {
    final engine = await run(r'''
read request
read request
echo '{"event": "cancelled"}'
''');
    final events = engine.events.toList();
    await Future.wait([engine.stop(), engine.stop()]);
    expect(await events, [isA<ExportCancelled>()]);
    await engine.stop();
  });

  test('an engine that is not there says so', () async {
    final engine = await const EngineProcess('/no/such/engine').start('watch', {});
    expect(await engine.events.single, isA<ExportFailed>());
    await engine.stop();
  });
}

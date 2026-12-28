import 'dart:io';

import 'package:chat_export/export/engine_events.dart';
import 'package:chat_export/export/export_session.dart';
import 'package:chat_export/export/export_step.dart';
import 'package:chat_export/export/folders.dart';
import 'package:chat_export/export/problem.dart';
import 'package:chat_export/system/system_tools.dart';
import 'package:flutter_test/flutter_test.dart';

import 'stand_ins.dart';

void main() {
  late HandEngine engine;
  late HandTools tools;
  late Directory home;
  late ExportSession session;

  setUp(() async {
    engine = HandEngine();
    tools = HandTools();
    home = await Directory.systemTemp.createTemp('chat-export-test');
    session = sessionWith(
      engine,
      tools: tools,
      folders: Folders(Directory('${home.path}/own'), downloads: Directory('${home.path}/Downloads')),
    );
    await session.folders.clean();
  });

  tearDown(() async {
    await session.close();
    await home.delete(recursive: true);
  });

  Future<void> say(Map<String, dynamic> line) async {
    engine.last.say(line);
    await pumpEventQueue();
  }

  Future<void> atReady([Map<String, dynamic> phone = phoneReady]) async {
    await session.lookForPhone();
    await say(phone);
  }

  Future<void> copying() async {
    await atReady();
    await session.copy();
    await say({'event': 'stage', 'stage': 'connecting'});
    await say({'event': 'stage', 'stage': 'copying'});
  }

  Map<String, dynamic> device(String state) => {'event': 'device', 'state': state};

  const done = {
    'event': 'done',
    'file': '-',
    'chats': 3,
    'messages': 40,
    'named': 2,
    'since': '2024-01-05T10:00:00Z',
    'until': '2026-12-01T10:00:00Z',
    'groups': 1,
    'no_number': 0,
  };

  test('an iPhone is asked for, found, copied and saved', () async {
    await session.lookForPhone();
    expect(engine.last.command, 'watch');
    await say(device('none'));
    expect((session.step as PhoneStep).state, DeviceState.none);
    await say({...device('trust'), 'name': 'iPhone של דנה'});
    expect((session.step as PhoneStep).name, 'iPhone של דנה');
    await say(phoneReady);
    expect((session.step as ReadyStep).app, WhatsApp.business);

    final watch = engine.last;
    await session.copy();
    expect(watch.stopped, isTrue, reason: 'one program at a time talks to the phone');
    expect(engine.last.command, 'export');
    expect(engine.last.request, containsPair('udid', phoneReady['udid']));
    expect(engine.last.request, isNot(contains('password')));
    expect(tools.awake, 1);

    await say({'event': 'stage', 'stage': 'connecting'});
    await say({'event': 'stage', 'stage': 'copying'});
    await say({'event': 'passcode', 'waiting': true});
    expect((session.step as CopyStep).passcode, isTrue);
    await say({'event': 'passcode', 'waiting': false});
    expect((session.step as CopyStep).passcode, isFalse);
    await say({'event': 'progress', 'percent': 40});
    await say({'event': 'progress', 'percent': 12.5});
    expect((session.step as CopyStep).percent, 40, reason: 'the bar does not go back');

    await File(session.folders.output).writeAsString('{}');
    await say(done);
    await pumpEventQueue();
    final step = session.step as DoneStep;
    expect(step.summary.chats, 3);
    expect(step.file!.path, endsWith('Downloads/whatsapp-chats-2026-12-28.json'));
    expect(File(session.folders.output).existsSync(), isFalse, reason: 'the chats stay in one place only');
    expect(tools.awake, 0);

    await session.showFile();
    expect(tools.shown.single, step.file!.path);
  });

  test('a second export does not write over the first', () async {
    for (final name in ['whatsapp-chats-2026-12-28.json', 'whatsapp-chats-2026-12-28 (2).json']) {
      await File(session.folders.output).writeAsString(name);
      final kept = await session.folders.keep(DateTime(2026, 12, 28));
      expect(kept!.path, endsWith('Downloads/$name'));
      expect(await kept.readAsString(), name);
    }
  });

  test('a file that has no place in the downloads folder waits for the person to pick one', () async {
    await File('${home.path}/Downloads').writeAsString('not a folder');
    await copying();
    await File(session.folders.output).writeAsString('{}');
    await say(done);
    await pumpEventQueue();
    expect((session.step as DoneStep).file, isNull);

    await session.saveTo('${home.path}/no such folder/chats.json');
    expect((session.step as DoneStep).saveFailed, isTrue);
    await session.saveTo('${home.path}/chats.json');
    expect((session.step as DoneStep).file!.path, '${home.path}/chats.json');
    expect(File(session.folders.output).existsSync(), isFalse);
  });

  test('a wrong password comes back to the field, and the phone stays on the screen while it is looked at again', () async {
    await atReady({...phoneReady, 'encrypted': true});
    await session.copy(password: 'guess');
    expect(engine.last.request['password'], 'guess');
    await say({'event': 'error', 'problem': 'wrong_password'});
    expect(engine.last.command, 'watch');
    await say(device('reading'));
    await say({...phoneReady, 'encrypted': true});
    final step = session.step as ReadyStep;
    expect(step.wrongPassword, isTrue);
    expect(step.source.encrypted, isTrue);
    expect(tools.awake, 0);
  });

  test('stopping is asked about first', () async {
    await copying();
    session.askToStop();
    expect((session.step as CopyStep).asksToStop, isTrue);
    expect(engine.last.stopped, isFalse);
    session.goOn();
    expect((session.step as CopyStep).asksToStop, isFalse);

    session.askToStop();
    final copy = engine.last;
    await session.stop();
    await pumpEventQueue();
    expect(copy.stopped, isTrue);
    expect(session.step, isA<PhoneStep>());
    expect(engine.last.command, 'watch');
    expect(tools.awake, 0);
  });

  test('a problem in the middle says which, and lets the computer sleep', () async {
    await copying();
    await say({'event': 'error', 'problem': 'unplugged', 'detail': 'gone'});
    final step = session.step as ProblemStep;
    expect(step.problem, ExportProblem.unplugged);
    expect(step.source, isA<PhoneSource>());
    expect(tools.awake, 0);
  });

  test('an iPhone that is pulled out before the start is asked for again', () async {
    await atReady();
    await say(device('none'));
    expect((session.step as PhoneStep).state, DeviceState.none);
  });

  test('an iPhone without WhatsApp cannot start', () async {
    await atReady({...phoneReady, 'apps': <String>[]});
    expect((session.step as ProblemStep).problem, ExportProblem.whatsappMissing);
  });

  test('both WhatsApps: Business is offered first, and the choice is what is copied', () async {
    await atReady({
      ...phoneReady,
      'apps': ['whatsapp', 'whatsapp_business'],
    });
    expect((session.step as ReadyStep).app, WhatsApp.business);
    session.chooseApp(WhatsApp.personal);
    await session.copy();
    expect(engine.last.request['app'], 'whatsapp');
  });

  group('without what talks to iPhones', () {
    test('a computer that only waits for a phone asks for the phone', () async {
      await session.lookForPhone();
      await say(device('no_driver'));
      expect((session.step as PhoneStep).state, DeviceState.none);
    });

    test('what is missing is installed, and the look begins again', () async {
      tools.support = PhoneSupport.missing;
      await session.lookForPhone();
      await say(device('no_driver'));
      expect((session.step as PhoneStep).support, PhoneSupport.missing);
      await session.fixPhoneSupport();
      expect((session.step as PhoneStep).fixFailed, isTrue);

      tools.support = PhoneSupport.working;
      final before = engine.runs.length;
      await session.fixPhoneSupport();
      expect(engine.runs.length, before + 1);
    });
  });

  group('a backup on the computer', () {
    final backup = {
      'path': '/b',
      'device': 'iPhone',
      'date': '2026-12-03T08:00:00Z',
      'encrypted': false,
      'apps': ['whatsapp'],
    };

    test('is chosen, read and saved without a phone', () async {
      await session.lookForBackups();
      await say({
        'event': 'backups',
        'backups': [backup],
        'closed': false,
      });
      session.choose((session.step as BackupsStep).backups!.single);
      await session.copy();
      expect(engine.last.request['backup'], '/b');
      expect(engine.last.request, isNot(contains('udid')));
      await say({'event': 'cancelled'});
      expect(session.step, isA<ReadyStep>());
    });

    test('an encrypted one asks which WhatsApp, because it does not tell', () async {
      await session.lookForBackups();
      await say({
        'event': 'backups',
        'backups': [
          {...backup, 'encrypted': true, 'apps': <String>[]},
        ],
        'closed': false,
      });
      expect((session.step as BackupsStep).backups!.single.apps, WhatsApp.values);
    });

    test('a folder without one says so and keeps the list', () async {
      await session.lookForBackups();
      await say({
        'event': 'backups',
        'backups': [backup],
        'closed': false,
      });
      await session.lookInFolder('/empty');
      expect(engine.last.request, {'folder': '/empty'});
      await say({'event': 'backups', 'backups': <Object>[], 'closed': false});
      final step = session.step as BackupsStep;
      expect(step.nothingThere, isTrue);
      expect(step.backups, hasLength(1));
    });
  });

  test('what a run that was cut off left behind is gone at the next start', () async {
    final own = Directory('${home.path}/own');
    final left = File('${own.path}/work/export-old/ChatStorage.sqlite');
    await left.create(recursive: true);
    await session.folders.close();
    await Folders(own).clean();
    expect(left.existsSync(), isFalse);
  });
}

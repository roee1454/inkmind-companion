import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:companion/app/app_router.dart';
import 'package:companion/core/api/api_providers.dart';
import 'package:companion/core/api/session_tokens.dart';
import 'package:companion/core/live/live_stream.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../features/projects/projects_support.dart' show mockApiClient, settleProjects, warmUp;
import '../support/fakes.dart';
import '../support/test_app.dart' show TestApp;

/// A stream the test speaks on.
class _Live extends LiveStream {
  _Live() : super(baseUrl: 'http://unused', session: const NoSession(), enabled: false);

  /// What the offline server adds to the rows of its list.
  static const _quiet = {'archivedAt': null, 'markedUnread': false, 'pinnedBy': <String>[], 'mutedBy': <String>[], 'customerBlacklisted': false, 'openParkedQuestions': 0, 'pastChatId': null};

  final _said = StreamController<LiveFrame>.broadcast();

  @override
  Stream<LiveFrame> get frames => _said.stream;

  void message(String chat, String id, String body, {String sender = 'customer', String? status}) => _said.add(
    LiveChanges([
      LiveChange(
        entity: 'message',
        id: id,
        deleted: false,
        conversationId: chat,
        data: {
          'id': id,
          'direction': sender == 'customer' ? 'inbound' : 'outbound',
          'senderType': sender,
          'type': 'text',
          'body': body,
          'status': status,
          'timestamp': DateTime.now().toUtc().toIso8601String(),
          'seen': true,
          'whatsappMessageId': 'wamid.$id',
          for (final empty in const [
            'senderStaffId', 'senderStaffName', 'mediaUrl', 'mediaDownloadUrl', 'mediaMime', 'mediaName', 'mediaBytes', 'mediaWidth', 'mediaHeight', //
            'audio', 'replyToWamid', 'errorDetail', 'mediaCategory', 'appointmentId', 'clientId', 'answersParkedQuestion', 'quoted', 'customerReaction', 'studioReaction',
          ])
            empty: null,
        },
      ),
    ]),
  );

  /// The bot of [chat] stopped typing.
  void typed(String chat) {
    final now = DateTime.now().add(const Duration(hours: 1)).toUtc().toIso8601String();
    final list = File('assets/mock/conversations/list.json').readAsStringSync().replaceAll(RegExp('"@now[^"]*"'), '"$now"');
    final row = (jsonDecode(list) as List).cast<Map<String, dynamic>>().firstWhere((c) => c['id'] == chat);
    _said.add(LiveChanges([LiveChange(entity: 'conversation', id: chat, deleted: false, data: {..._quiet, ...row, 'botTurnPhase': null})]));
  }
}

/// How messages come into an open conversation, in the whole app over the offline server.
void main() {
  late TestApp app;
  late _Live live;

  Future<void> open(WidgetTester tester, String path) async {
    // Every glyph of the test font is a full em wide, about twice a real letter.
    tester.platformDispatcher.textScaleFactorTestValue = 0.55;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    const recorder = MethodChannel('com.llfbandit.record/messages');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(recorder, (_) async => null);
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(recorder, null));
    await warmUp(tester);
    live = _Live();
    app = TestApp(
      store: MemoryTokenStore(token: 'r'),
      live: live,
      overrides: [apiClientProvider.overrideWithValue(mockApiClient())],
    );
    await app.pump(tester, size: const Size(390, 700));
    app.container.read(routerProvider).go(path);
    await settleProjects(tester);
  }

  Future<void> run(WidgetTester tester, int ms) async {
    for (var i = 0; i < ms / 16; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  double room(WidgetTester tester, String text) => tester.getSize(find.ancestor(of: find.text(text), matching: find.byType(MessageRoom))).height;

  testWidgets('a message comes in; the ones that were there when it opened did not', (tester) async {
    await open(tester, '/chats/c1');
    expect(tester.widgetList<MessageRoom>(find.byType(MessageRoom)).every((r) => r.arrival == null), isTrue);
    live.message('c1', 'n1', 'עוד משהו קטן');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));
    final early = room(tester, 'עוד משהו קטן');
    await run(tester, 2500);
    expect(early, lessThan(room(tester, 'עוד משהו קטן')));
  });

  testWidgets("a send stays the same bubble when the server's copy takes its place", (tester) async {
    await open(tester, '/chats/c1');
    await tester.enterText(find.byType(EditableText), 'קבענו');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.bySemanticsLabel('שליחה'));
    await tester.pump();
    // It has no height yet, which counts as off the stage.
    final sent = find.ancestor(of: find.text('קבענו', skipOffstage: false), matching: find.byType(BubbleFill, skipOffstage: false));
    BubbleFill bubble() => tester.widget(sent);
    State state() => tester.state(sent);
    expect(bubble().status, DeliveryStatus.sending);
    final first = state();
    await settleProjects(tester);
    expect(bubble().status, DeliveryStatus.sent);
    expect(state(), same(first));
  });

  testWidgets('the typing bubble makes place for the message it became', (tester) async {
    await open(tester, '/chats/c3');
    expect(find.byType(TypingIndicator), findsOneWidget);
    live.message('c3', 'n2', 'יש מקום ביום רביעי', sender: 'ai_bot', status: 'sent');
    await tester.pump();
    await tester.pump();
    expect(find.byType(TypingIndicator), findsNothing);
    expect(find.text('יש מקום ביום רביעי'), findsOneWidget);
    // The server says the typing is over a moment later, and nothing is left of it.
    live.typed('c3');
    await run(tester, 2500);
    expect(find.byType(TypingIndicator), findsNothing);
  });

  testWidgets('further up nothing moves, and the button counts what waits', (tester) async {
    await open(tester, '/chats/c1');
    for (var i = 0; i < 12; i++) {
      live.message('c1', 'w$i', 'שורה $i');
    }
    await run(tester, 2500);
    await tester.drag(find.byType(ListView).last, const Offset(0, 220));
    await run(tester, 600);
    final read = find.text('שורה 5');
    final at = tester.getTopLeft(read);
    live.message('c1', 'q1', 'היי, את שם?');
    await tester.pump();
    await tester.pump();
    expect(tester.getTopLeft(read), at, reason: 'in the very frame it came');
    expect(find.text('הודעה חדשה'), findsOneWidget);
    live.message('c1', 'q2', 'אז מה אומרים?');
    await run(tester, 1500);
    expect(tester.getTopLeft(read), at);
    expect(find.text('2 הודעות חדשות'), findsOneWidget);
    await tester.tap(find.text('2 הודעות חדשות'));
    await run(tester, 1200);
    expect(find.text('2 הודעות חדשות'), findsNothing);
    expect(find.text('אז מה אומרים?'), findsOneWidget);
  });
}

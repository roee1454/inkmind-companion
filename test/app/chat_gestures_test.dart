import 'package:companion/app/app_router.dart';
import 'package:companion/core/api/api_providers.dart';
import 'package:companion/core/auth/session_controller.dart';
import 'package:companion/features/chats/data/chats_repository.dart';
import 'package:companion/features/chats/state/chats_state.dart';
import 'package:companion/features/chats/widgets/inbox_row.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/projects/projects_support.dart' show mockApiClient, settleProjects, warmUp;
import '../support/fakes.dart';
import '../support/test_app.dart' show TestApp;

/// The gestures of the inbox and of a conversation, in the whole app over the offline server, on a phone.
void main() {
  late TestApp app;

  Future<GoRouter> open(WidgetTester tester, String path, {Size size = const Size(390, 844)}) async {
    // Every glyph of the test font is a full em wide, about twice a real letter.
    tester.platformDispatcher.textScaleFactorTestValue = 0.55;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    // A conversation prepares the voice recorder, which has no platform here.
    const recorder = MethodChannel('com.llfbandit.record/messages');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(recorder, (_) async => null);
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(recorder, null));
    await warmUp(tester);
    final api = mockApiClient();
    final me = await tester.runAsync(() async => (await ChatsRepository(api.api).list()).firstWhere((c) => c.pinnedBy.isNotEmpty).pinnedBy.single);
    app = TestApp(
      store: MemoryTokenStore(token: 'r'),
      overrides: [apiClientProvider.overrideWithValue(api), myStaffIdProvider.overrideWithValue(me)],
    );
    await app.pump(tester, size: size);
    final router = app.container.read(routerProvider)..go(path);
    await settleProjects(tester);
    return router;
  }

  /// The springs move by a frame at a time, however long a pump is.
  Future<void> rest(WidgetTester tester) async {
    for (var i = 0; i < 50; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await settleProjects(tester);
  }

  Finder row(String name) => find.ancestor(of: find.text(name), matching: find.byType(InboxRow));

  Future<void> pull(WidgetTester tester, Finder f, double dx) async {
    final at = tester.getRect(f);
    final finger = await tester.startGesture(Offset(dx < 0 ? at.right - 30 : at.left + 30, at.center.dy));
    for (var i = 0; i < 16; i++) {
      await finger.moveBy(Offset(dx / 16, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pump(const Duration(milliseconds: 100));
    await finger.up();
    await rest(tester);
  }

  Future<void> hold(WidgetTester tester, Finder f) async {
    final finger = await tester.startGesture(tester.getCenter(f));
    await tester.pump(AppLift.hold + const Duration(milliseconds: 20));
    await finger.up();
    await settleProjects(tester);
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.tap(f);
    await rest(tester);
  }

  bool unread(String id) => app.container.read(chatListProvider).value!.chats.firstWhere((c) => c.id == id).unread;

  /// Lets a toast leave, so that no timer of it is left behind.
  Future<void> quiet(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 6));
    await settleProjects(tester);
  }

  testWidgets('a full pull to the left reads a conversation, and the next one marks it unread again', (tester) async {
    await open(tester, '/chats');
    expect(unread('c1'), isTrue);
    await pull(tester, row('דנה לוי'), -280);
    expect(unread('c1'), isFalse);
    await pull(tester, row('דנה לוי'), -280);
    expect(unread('c1'), isTrue);
  });

  testWidgets('a full pull to the right puts it away, and "undo" brings it back', (tester) async {
    await open(tester, '/chats');
    await pull(tester, row('דנה לוי'), 290);
    expect(row('דנה לוי'), findsNothing);
    expect(find.text('השיחה הועברה לארכיון'), findsOneWidget);
    await tap(tester, find.text('ביטול'));
    expect(row('דנה לוי'), findsOneWidget);
    await pull(tester, row('דנה לוי'), 290);
    await quiet(tester);
    await tester.tap(find.text('ארכיון'), warnIfMissed: false);
    await rest(tester);
    expect(row('דנה לוי'), findsOneWidget);
    await pull(tester, row('דנה לוי'), 290);
    expect(row('דנה לוי'), findsNothing, reason: 'out of the archive');
    await quiet(tester);
  });

  testWidgets('the pin beside the row takes it to the top', (tester) async {
    await open(tester, '/chats');
    double top(String name) => tester.getTopLeft(row(name)).dy;
    expect(top('יוסי כהן'), greaterThan(top('דנה לוי')));
    await pull(tester, row('יוסי כהן'), -150);
    await tap(tester, find.text('הצמדה'));
    expect(top('יוסי כהן'), lessThan(top('דנה לוי')));
  });

  testWidgets('handed to staff from the list, without the conversation being open', (tester) async {
    await open(tester, '/chats');
    await pull(tester, row('נועה בן־דוד'), 150);
    await tap(tester, find.text('לצוות'));
    expect(find.text('השיחה אצלכם'), findsOneWidget);
    expect(app.container.read(chatListProvider).value!.chats.firstWhere((c) => c.id == 'c3').botActive, isFalse);
    await quiet(tester);
  });

  testWidgets('held, a row offers all of it; blocking is only there', (tester) async {
    await open(tester, '/chats');
    await pull(tester, row('דנה לוי'), -150);
    expect(find.text('חסימת הלקוח'), findsNothing);
    // The first tap elsewhere only closes it.
    await tester.tapAt(const Offset(200, 600));
    await rest(tester);
    await hold(tester, row('יוסי כהן'));
    for (final label in ['פתיחת השיחה', 'סימון כנקרא', 'הצמדה למעלה', 'השתקה', 'העברה לארכיון', 'חסימת הלקוח']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tap(tester, find.text('השתקה'));
    expect(find.text('לא תקבלו התראות על הודעות בשיחה הזאת'), findsOneWidget);
    await quiet(tester);
  });

  testWidgets('a message is pulled to be answered, and the answer goes out with its quote', (tester) async {
    await open(tester, '/chats/c1');
    const asked = 'ציפור קטנה על פרק כף היד';
    await pull(tester, find.text(asked), -130);
    expect(find.text('תשובה לדנה לוי'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'איזה גודל?');
    await tester.pump();
    await tap(tester, find.bySemanticsLabel('שליחה'));
    expect(find.text('תשובה לדנה לוי'), findsNothing);
    final bubble = find.ancestor(of: find.text('איזה גודל?'), matching: find.byType(MessageBubble));
    expect(find.descendant(of: bubble, matching: find.text(asked)), findsOneWidget);
  });

  testWidgets('while the bot answers, pulling a message offers to take the conversation first', (tester) async {
    await open(tester, '/chats/c3');
    await pull(tester, find.text('ויש חניה ליד הסטודיו?').first, -130);
    expect(find.text('הבוט מנהל את השיחה. קחו אותה כדי לענות.'), findsOneWidget);
    await tap(tester, find.descendant(of: find.byType(ToastCard), matching: find.text('קחו את השיחה')));
    expect(find.text('תשובה לנועה בן־דוד'), findsOneWidget);
    await quiet(tester);
  });

  testWidgets('an emoji from the held message lands on it', (tester) async {
    await open(tester, '/chats/c1');
    const asked = 'ציפור קטנה על פרק כף היד';
    await hold(tester, find.text(asked));
    await tap(tester, find.text('🔥'));
    expect(find.descendant(of: find.byType(ReactionPill), matching: find.text('🔥')), findsOneWidget);
  });

  testWidgets('once the window closed a message can only be copied', (tester) async {
    await open(tester, '/chats/c9');
    await hold(tester, find.text('התור נקבע ליום שני ב-11:00'));
    expect(find.text('העתקת הטקסט'), findsOneWidget);
    expect(find.text('תשובה'), findsNothing);
    expect(find.text('👍'), findsNothing);
  });

  testWidgets('on a computer nothing is pulled: the right mouse button and the buttons of the row do it', (tester) async {
    await open(tester, '/chats', size: const Size(1440, 900));
    expect(find.byType(AppPullRow), findsNothing);
    expect(find.descendant(of: row('דנה לוי'), matching: find.byType(AppContextMenu)), findsOneWidget);
  });
}

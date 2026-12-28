import 'dart:typed_data';

import 'package:companion/app/app_router.dart';
import 'package:companion/core/api/api_providers.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/chats/modals/chat_modals.dart' show SendTemplateSheet;
import 'package:companion/features/past_chats/data/import_batches.dart';
import 'package:companion/features/past_chats/data/past_chats_repository.dart';
import 'package:companion/features/past_chats/logic/file_pick.dart';
import 'package:companion/features/past_chats/widgets/past_chat_row.dart';
import 'package:companion/features/settings/settings_paths.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/foundation.dart' show debugDefaultTargetPlatformOverride;
import 'package:flutter/services.dart' show MethodChannel, SystemChannels;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/past_chats/past_chats_support.dart';
import '../features/projects/projects_support.dart' show mockApiClient, settleProjects, warmUp;
import '../support/fakes.dart';
import '../support/finders.dart';
import '../support/test_app.dart' show TestApp;

/// Takes one call and then loses the network, until [works].
class _Flaky extends PastChatsRepository {
  _Flaky(super.api);
  var works = false;
  final asked = <ImportBatch>[];

  @override
  Future<int> bring(ImportBatch batch) async {
    if (asked.isNotEmpty && !works) throw AppError.network;
    asked.add(batch);
    return super.bring(batch);
  }
}

/// The studio's WhatsApp history in the whole app over the offline server: brought in, read and resumed.
void main() {
  late TestApp app;

  Future<GoRouter> open(WidgetTester tester, String path, {Size size = const Size(390, 844), Uint8List? file, List<Override> overrides = const []}) async {
    // Every glyph of the test font is a full em wide, about twice a real letter.
    tester.platformDispatcher.textScaleFactorTestValue = 0.55;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    // A conversation prepares the voice recorder, which has no platform here.
    const recorder = MethodChannel('com.llfbandit.record/messages');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(recorder, (_) async => null);
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(recorder, null));
    await warmUp(tester);
    app = TestApp(
      store: MemoryTokenStore(token: 'r'),
      overrides: [
        apiClientProvider.overrideWithValue(mockApiClient()),
        pastFilePickerProvider.overrideWithValue((_) async => file),
        ...overrides,
      ],
    );
    await app.pump(tester, size: size);
    final router = app.container.read(routerProvider)..go(path);
    await settleProjects(tester);
    return router;
  }

  /// Another isolate reads the file, so what comes next is waited for and not counted.
  Future<void> until(WidgetTester tester, Finder f) async {
    for (var i = 0; i < 40 && f.evaluate().isEmpty; i++) {
      await settleProjects(tester);
    }
    expect(f, findsWidgets);
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
    await settleProjects(tester);
  }

  Finder inRow(String name, Finder f) => find.descendant(of: find.ancestor(of: find.text(name), matching: find.byType(AppListRow)), matching: f);
  bool ticked(WidgetTester tester, String name) => tester.widget<AppCheckbox>(inRow(name, find.byType(AppCheckbox))).value;

  final people = [
    fileChat('+972500000201', name: 'גל', [said(dayAgo(400), 'כמה עולה קעקוע?'), said(dayAgo(10), 'תודה, היה מעולה')]),
    fileChat('+972500000202', name: 'אבא', [said(dayAgo(20), 'מתי מגיעים?')]),
    fileChat('+972500000203', name: 'עדי', [said(dayAgo(300), 'רוצה לקבוע תור לקעקוע')]),
  ];

  testWidgets('from the file to the history: how far back, which chats, and only those come', (tester) async {
    final router = await open(tester, SettingsPaths.pastChats, file: pastFileBytes(people, noNumber: 1));
    await tap(tester, button('בחירת קובץ נוסף'));
    await until(tester, find.text('כמה אחורה להביא?'));
    expect(find.text('חצי השנה האחרונה'), findsOneWidget);
    expect(find.text('שיחה אחת לא נכנסה לקובץ, כי וואטסאפ מסתיר את המספר שלה.'), findsOneWidget);

    await tap(tester, button('המשך לבחירת השיחות'));
    expect(ticked(tester, 'גל'), isTrue, reason: 'the talk about a tattoo is older than the range, and still tells');
    expect(ticked(tester, 'אבא'), isFalse);
    expect(find.text('עדי'), findsNothing, reason: 'nothing of it is in the range');
    expect(find.text('שיחה אחת לא מסומנת ולא תעלה'), findsOneWidget);

    // Back is the step before, and what was chosen stays.
    await tap(tester, find.text('אבא'));
    expect(button('הבאת 2 שיחות'), findsOneWidget);
    await tap(tester, find.byGlyph(AppIcons.back));
    await tap(tester, find.text('כל מה שבקובץ'));
    await tap(tester, button('המשך לבחירת השיחות'));
    expect(ticked(tester, 'אבא'), isTrue);
    await tap(tester, inRow('אבא', button('הצצה')));
    expect(find.text('מתי מגיעים?'), findsOneWidget);
    await tap(tester, button('לא להביא את השיחה'));
    expect(ticked(tester, 'אבא'), isFalse);

    await tap(tester, button('הבאת 2 שיחות'));
    await until(tester, find.text('2 שיחות כאן'));
    await tap(tester, button('פתיחת ההיסטוריה'));
    expect(topLocation(router).path, '/chats/history');
    expect(find.widgetWithText(PastChatRow, 'גל'), findsOneWidget);
    expect(find.text('אבא'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the program that makes the file: a computer downloads its own, a phone and a Mac copy where it is', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String?;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    for (final (platform, size) in [(TargetPlatform.iOS, const Size(390, 844)), (TargetPlatform.macOS, const Size(1440, 900))]) {
      copied = null;
      debugDefaultTargetPlatformOverride = platform;
      await open(tester, SettingsPaths.pastChats, size: size);
      expect(button('הורדת התוכנה'), findsNothing);
      await tap(tester, button('העתקת הקישור לתוכנה'));
      debugDefaultTargetPlatformOverride = null;
      expect(copied, endsWith('/releases/tag/chat-export-latest'));
      expect(app.opener.opened, isEmpty);
      await tester.pump(const Duration(seconds: 6));
    }

    for (final (platform, file) in [(TargetPlatform.windows, 'chat-export-windows.exe'), (TargetPlatform.linux, 'chat-export-linux.tar.gz')]) {
      debugDefaultTargetPlatformOverride = platform;
      await open(tester, SettingsPaths.pastChats, size: const Size(1440, 900));
      await tap(tester, button('הורדת התוכנה'));
      debugDefaultTargetPlatformOverride = null;
      expect(app.opener.opened.single.pathSegments.last, file);
    }
  });

  testWidgets('a file that is something else says so, and the button is still there', (tester) async {
    await open(tester, SettingsPaths.pastChats, file: Uint8List.fromList([1, 2, 3]));
    await tap(tester, button('בחירת קובץ נוסף'));
    await until(tester, find.byType(AppBanner));
    expect(button('בחירת קובץ נוסף'), findsOneWidget);
    expect(find.text('כמה אחורה להביא?'), findsNothing);
  });

  testWidgets('a call that failed is tried again from where it stopped', (tester) async {
    final flaky = _Flaky(mockApiClient().api);
    // Too many for one call.
    final many = [for (var i = 0; i < 250; i++) fileChat('+9725000${10000 + i}', name: 'לקוח $i', [said(dayAgo(5), 'קעקוע')])];
    await open(tester, SettingsPaths.pastChats, file: pastFileBytes(many), overrides: [pastChatsRepositoryProvider.overrideWithValue(flaky)]);
    await tap(tester, button('בחירת קובץ נוסף'));
    await until(tester, find.text('כמה אחורה להביא?'));
    await tap(tester, button('המשך לבחירת השיחות'));
    await tap(tester, button('הבאת 250 שיחות'));
    await until(tester, find.text('ההעברה נעצרה באמצע'));
    expect(find.text('40 מתוך 250 כבר כאן.'), findsOneWidget);
    flaky.works = true;
    await tap(tester, button('המשך מאיפה שעצר'));
    await until(tester, find.text('250 שיחות כאן'));
    expect(flaky.asked.map((b) => b.chats.length), [40, 40, 40, 40, 40, 40, 10], reason: 'nothing is sent twice');
  });

  testWidgets('the history is found from the archive and from the search of the inbox', (tester) async {
    final router = await open(tester, '/chats');
    // The words of a tab are drawn beside what takes the touch.
    await tester.tap(find.text('ארכיון'), warnIfMissed: false);
    await settleProjects(tester);
    await tap(tester, find.widgetWithText(AppListRow, 'היסטוריה'));
    expect(topLocation(router).path, '/chats/history');
    expect(find.widgetWithText(PastChatRow, '~Maya'), findsOneWidget);
    expect(find.text('אורן פז'), findsNothing, reason: 'he writes here already');

    router.go('/chats');
    await settleProjects(tester);
    await tester.tap(find.text('הכל'), warnIfMissed: false);
    await settleProjects(tester);
    await openTopBarSearch(tester);
    await tester.enterText(find.byType(EditableText).last, 'שרוול');
    await tester.pump(const Duration(milliseconds: 500));
    await settleProjects(tester);
    await tap(tester, find.widgetWithText(PastChatRow, 'יוסי שרוול'));
    expect(topLocation(router).path, '/chats/history/p3');
  });

  testWidgets('resumed with a template it leaves the history for the inbox, with the past above', (tester) async {
    final router = await open(tester, '/chats/history/p2');
    expect(find.text('עוד לא, אחזור אליך'), findsOneWidget);
    await tap(tester, button('חידוש השיחה'));
    expect(tester.widget<AppButton>(button('שליחה וחידוש השיחה')).onPressed, isNull, reason: 'which template is up to staff');
    await tap(tester, find.descendant(of: find.byType(SendTemplateSheet), matching: find.textContaining('תזכורת')).first);
    expect(find.text('תצוגה מקדימה').hitTestable(), findsOneWidget, reason: 'the list is long, and what is left to fill is under it');
    for (final field in find.descendant(of: find.byType(SendTemplateSheet), matching: find.byType(EditableText)).evaluate().toList()) {
      if ((field.widget as EditableText).controller.text.isEmpty) await tester.enterText(find.byWidget(field.widget), 'מילה');
    }
    await tester.pump();
    await tap(tester, button('שליחה וחידוש השיחה'));
    await until(tester, find.text('עד כאן מוואטסאפ, מכאן ב־INKMIND'));
    expect(topLocation(router).path, startsWith('/chats/'));
    expect(topLocation(router).path, isNot(contains('history')));
    expect(find.text('עוד לא, אחזור אליך'), findsOneWidget);
    router.go('/chats/history');
    await settleProjects(tester);
    expect(find.text('~Maya'), findsNothing);
    expect(find.text('דנה קעקוע גב 2'), findsOneWidget);
  });

  testWidgets('a chat can be deleted from the history', (tester) async {
    final router = await open(tester, '/chats/history');
    await tap(tester, find.text('~Maya'));
    await tap(tester, find.bySemanticsLabel('עוד פעולות'));
    await tap(tester, find.text('מחיקה מההיסטוריה'));
    await tap(tester, button('מחיקת השיחה'));
    expect(topLocation(router).path, '/chats/history');
    expect(find.text('~Maya'), findsNothing);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('on a computer the chat opens beside the list', (tester) async {
    final router = await open(tester, '/chats/history', size: const Size(1440, 900));
    expect(find.text('בחרו שיחה'), findsOneWidget);
    await tap(tester, find.widgetWithText(PastChatRow, 'דנה קעקוע גב 2'));
    expect(topLocation(router).path, '/chats/history/p1');
    expect(find.text('היה מושלם, תודה!'), findsOneWidget);
    expect(find.byType(PastChatRow), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('on a computer the import has its button in sight at every step', (tester) async {
    await open(tester, SettingsPaths.pastChats, size: const Size(1280, 720), file: pastFileBytes(people));
    void inSight(String label) => expect(tester.getRect(button(label)).bottom, lessThanOrEqualTo(720));
    inSight('בחירת קובץ נוסף');
    await tap(tester, button('בחירת קובץ נוסף'));
    await until(tester, find.text('כמה אחורה להביא?'));
    inSight('המשך לבחירת השיחות');
    await tap(tester, button('המשך לבחירת השיחות'));
    inSight('הבאת שיחה אחת');
    expect(tester.takeException(), isNull);
  });
}

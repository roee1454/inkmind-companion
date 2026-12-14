import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/chats/data/chat_models.dart';
import 'package:companion/features/chats/state/bot_draft_state.dart';
import 'package:companion/features/chats/widgets/bot_draft_bar.dart';
import 'package:companion/features/settings/data/customer_bot_models.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/finders.dart';

final _draft = BotDraft(turnId: 't1', text: 'היי! יש לנו מקום ביום שני ב-10:00. מתאים?', createdAt: DateTime(2026, 12, 14, 10));

/// Stands in for the draft of one conversation: holds it, records what staff did and answers like the server.
class FakeDraft extends BotDraftController {
  FakeDraft(super.chatId);

  static BotDraft? current;
  static final calls = <String>[];
  static AppError? failWith;

  @override
  Future<BotDraft?> build() async => current;

  @override
  Future<String?> send(BotDraft draft, {String? text}) async {
    calls.add('send ${draft.turnId} ${text ?? '(as written)'}');
    final error = failWith;
    if (error != null) {
      failWith = null;
      current = null;
      state = const AsyncData(null);
      return error.message;
    }
    current = null;
    state = const AsyncData(null);
    return null;
  }

  @override
  Future<String?> discard(BotDraft draft) async {
    calls.add('discard ${draft.turnId}');
    current = null;
    state = const AsyncData(null);
    return null;
  }
}

/// A conversation's page with only the bar above a stand-in for the composer.
class _Page extends ConsumerWidget {
  const _Page();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(botDraftProvider('c1')).value;
    return Scaffold(
      body: Column(
        children: [
          const Expanded(child: SizedBox()),
          if (draft != null) BotDraftBar(key: ValueKey(draft.turnId), chatId: 'c1', draft: draft, notify: (m, tone) => AppToast.show(context, m, tone: tone)),
          const Text('composer'),
        ],
      ),
    );
  }
}

Future<void> pumpPage(WidgetTester tester, {BotDraft? draft, bool noDraft = false}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  FakeDraft.current = noDraft ? null : (draft ?? _draft);
  FakeDraft.calls.clear();
  FakeDraft.failWith = null;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [botDraftProvider('c1').overrideWith(() => FakeDraft('c1'))],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('he'),
        supportedLocales: const [Locale('he')],
        localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
        home: const _Page(),
      ),
    ),
  );
  await settle(tester);
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('the draft shows above the composer, marked as not sent', (tester) async {
    await pumpPage(tester);
    expect(find.text('טיוטה מהבוט · לא נשלחה ללקוח'), findsOneWidget);
    expect(find.text(_draft.text), findsOneWidget);
    expect(button('שליחה'), findsOneWidget);
    expect(button('עריכה'), findsOneWidget);
    expect(button('מחיקה'), findsOneWidget);
  });

  testWidgets('without a draft there is no bar', (tester) async {
    await pumpPage(tester, draft: null, noDraft: true);
    expect(find.text('טיוטה מהבוט · לא נשלחה ללקוח'), findsNothing);
  });

  testWidgets('send sends it as written, and the bar goes away', (tester) async {
    await pumpPage(tester);
    await tester.tap(button('שליחה'));
    await settle(tester);
    expect(FakeDraft.calls, ['send t1 (as written)']);
    expect(find.text('ההודעה נשלחה'), findsOneWidget);
    expect(find.text(_draft.text), findsNothing);
  });

  testWidgets('edit opens the text, and what is sent is the edited text', (tester) async {
    await pumpPage(tester);
    await tester.tap(button('עריכה'));
    await settle(tester);
    final field = find.descendant(of: find.byType(AppTextArea), matching: find.byType(EditableText));
    expect(tester.widget<EditableText>(field).controller.text, _draft.text);
    await tester.enterText(field, 'יש לנו מקום ביום שלישי ב-12:00');
    await tester.pump();
    await tester.tap(button('שליחה ללקוח'));
    await settle(tester);
    expect(FakeDraft.calls, ['send t1 יש לנו מקום ביום שלישי ב-12:00']);
  });

  testWidgets('an edit emptied out cannot be sent', (tester) async {
    await pumpPage(tester);
    await tester.tap(button('עריכה'));
    await settle(tester);
    await tester.enterText(find.descendant(of: find.byType(AppTextArea), matching: find.byType(EditableText)), '   ');
    await tester.pump();
    expect(tester.widget<AppButton>(button('שליחה ללקוח')).onPressed, isNull);
  });

  testWidgets('delete drops the draft without sending', (tester) async {
    await pumpPage(tester);
    await tester.tap(button('מחיקה'));
    await settle(tester);
    expect(FakeDraft.calls, ['discard t1']);
    expect(find.text('הטיוטה נמחקה'), findsOneWidget);
    expect(find.text(_draft.text), findsNothing);
  });

  testWidgets('a draft somebody else sent first says so', (tester) async {
    await pumpPage(tester);
    FakeDraft.failWith = const AppError(code: 'bot_draft_not_pending', message: 'הטיוטה כבר נשלחה או נמחקה.', status: 409);
    await tester.tap(button('שליחה'));
    await settle(tester);
    expect(find.text('הטיוטה כבר נשלחה או נמחקה.'), findsOneWidget);
    expect(find.text(_draft.text), findsNothing);
  });

  test('the level of a conversation is the studio\'s words', () {
    expect({for (final l in BotLevel.values) l.wire}, {'off', 'supervised', 'free'});
  });
}

import 'package:companion/app/app_router.dart';
import 'package:companion/core/api/api_providers.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/chats/data/chat_models.dart';
import 'package:companion/features/chats/data/chats_repository.dart';
import 'package:companion/features/chats/state/bot_draft_state.dart';
import 'package:companion/features/chats/widgets/bot_draft_bar.dart';
import 'package:companion/features/chats/widgets/customer_rail.dart';
import 'package:companion/features/chats/widgets/thread_waiting.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/projects/projects_support.dart' show mockApiClient, settleProjects, warmUp;
import '../support/fakes.dart';
import '../support/test_app.dart' show TestApp;

class _Draft extends BotDraftController {
  _Draft(super.chatId);

  @override
  Future<BotDraft?> build() async => BotDraft(turnId: 't1', text: 'נוח לך ביום ראשון ב-11:00?', createdAt: DateTime(2026, 12, 14, 10));
}

/// The list does not load until [works].
class _Repo extends ChatsRepository {
  _Repo(super.api);
  static bool works = false;

  @override
  Future<List<ChatSummary>> list() async => works ? super.list() : throw AppError.network;
}

/// The conversations on a computer, in the whole app over the offline server.
void main() {
  Future<GoRouter> open(WidgetTester tester, String path, {Size size = const Size(1440, 900), List<Override> overrides = const []}) async {
    // Every glyph of the test font is a full em wide, about twice a real letter.
    tester.platformDispatcher.textScaleFactorTestValue = 0.55;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    // A conversation prepares the voice recorder, which has no platform here.
    const recorder = MethodChannel('com.llfbandit.record/messages');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(recorder, (_) async => null);
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(recorder, null));
    await warmUp(tester);
    final app = TestApp(
      store: MemoryTokenStore(token: 'r'),
      overrides: [apiClientProvider.overrideWithValue(mockApiClient()), ...overrides],
    );
    await app.pump(tester, size: size);
    final router = app.container.read(routerProvider)..go(path);
    await settleProjects(tester);
    return router;
  }

  AppButtonStyle styleOf(WidgetTester tester, String label) => tester.widget<AppButton>(find.widgetWithText(AppButton, label)).style;
  double widthOf(WidgetTester tester, Finder f) => tester.getSize(f).width;

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.tap(f);
    await settleProjects(tester);
  }

  final glance = find.byType(CustomerGlance);
  final rail = find.byType(CustomerRail);

  testWidgets('what waits stands in one list, and only the first has the filled button', (tester) async {
    await open(tester, '/chats/c4');
    expect(find.byType(WaitingList), findsOneWidget);
    expect(find.descendant(of: find.byType(WaitingList), matching: find.text('מה צריך להביא לתור?')), findsOneWidget);
    expect(styleOf(tester, 'לענות'), AppButtonStyle.primary);
    expect(styleOf(tester, 'לקרוא את ההצהרה'), AppButtonStyle.secondary);
    expect(styleOf(tester, 'קחו את השיחה'), AppButtonStyle.secondary);
  });

  testWidgets('once something is written, sending it leads', (tester) async {
    await open(tester, '/chats/c1');
    expect(styleOf(tester, 'לשלוח הערכה'), AppButtonStyle.primary);
    final field = find.descendant(of: find.byType(ComposerBar), matching: find.byType(TextField));
    await tester.enterText(field, 'שלום');
    await tester.pump();
    expect(styleOf(tester, 'לשלוח הערכה'), AppButtonStyle.secondary);
    await tester.enterText(field, '');
    await tester.pump();
    expect(styleOf(tester, 'לשלוח הערכה'), AppButtonStyle.primary);
  });

  testWidgets('after 24 hours the template takes the place of the composer', (tester) async {
    await open(tester, '/chats/c9');
    expect(find.byType(ComposerBar), findsNothing);
    expect(styleOf(tester, 'שליחת תבנית מאושרת'), AppButtonStyle.primary);
    expect(styleOf(tester, 'לענות'), AppButtonStyle.secondary);
    await tap(tester, find.text('שליחת תבנית מאושרת'));
    expect(find.byType(AppPickRow), findsWidgets);
  });

  testWidgets('the projects open beside the conversation and stay for the next customer', (tester) async {
    final router = await open(tester, '/chats/c1');
    expect(rail, findsNothing);
    await tap(tester, glance);
    expect(rail, findsOneWidget);
    expect(glance, findsNothing);
    expect(widthOf(tester, rail), lessThan(310));
    router.go('/chats/c5');
    await settleProjects(tester);
    expect(rail, findsOneWidget);
    await tap(tester, find.descendant(of: rail, matching: find.byType(AppIconButton)));
    expect(rail, findsNothing);
    expect(glance, findsOneWidget);
  });

  testWidgets('in a narrow window they cover the conversation, keep what was written, and close with the customer', (tester) async {
    final router = await open(tester, '/chats/c1', size: const Size(1100, 800));
    await tester.enterText(find.descendant(of: find.byType(ComposerBar), matching: find.byType(TextField)), 'טיוטה שלי');
    await tap(tester, glance);
    expect(widthOf(tester, rail), greaterThan(350));
    await tap(tester, find.descendant(of: rail, matching: find.byType(AppIconButton)));
    expect(find.text('טיוטה שלי'), findsOneWidget);
    await tap(tester, glance);
    router.go('/chats/c5');
    await settleProjects(tester);
    expect(rail, findsNothing);
  });

  testWidgets('a large window always shows them', (tester) async {
    await open(tester, '/chats/c1', size: const Size(1920, 1000));
    expect(rail, findsOneWidget);
    expect(glance, findsNothing);
    expect(find.descendant(of: rail, matching: find.byType(AppIconButton)), findsNothing);
  });

  testWidgets('"more" is a menu under its button, not a dialog', (tester) async {
    await open(tester, '/chats/c1');
    await tap(tester, find.bySemanticsLabel('עוד פעולות'));
    expect(find.byType(Dialog), findsNothing);
    expect(find.widgetWithText(AppMenuItem, 'חסימת הלקוח'), findsOneWidget);
    await tap(tester, find.widgetWithText(AppMenuItem, 'רמת הבוט בשיחה'));
    expect(find.widgetWithText(AppPickRow, 'הבוט מכין טיוטה והצוות שולח'), findsOneWidget);
  });

  testWidgets('the conversation goes back to the bot from the line of who answers', (tester) async {
    await open(tester, '/chats/c1');
    await tap(tester, find.text('החזרה לבוט'));
    expect(find.text('החזרת השיחה לבוט'), findsOneWidget);
  });

  testWidgets('a draft of the bot stands among the messages and leads', (tester) async {
    await open(tester, '/chats/c4', overrides: [botDraftProvider.overrideWith2(_Draft.new)]);
    expect(find.descendant(of: find.byType(ListView), matching: find.byType(BotDraftBar)), findsOneWidget);
    expect(styleOf(tester, 'שליחה'), AppButtonStyle.primary);
    expect(styleOf(tester, 'לענות'), AppButtonStyle.secondary);
  });

  testWidgets('a list that does not load is said at once on both cards, and either one tries again', (tester) async {
    _Repo.works = false;
    await open(
      tester,
      '/chats/c1',
      overrides: [chatsRepositoryProvider.overrideWith((ref) => _Repo(ref.watch(apiClientProvider).api))],
    );
    expect(find.text('לא הצלחנו לפתוח את השיחה'), findsOneWidget);
    _Repo.works = true;
    final card = find.ancestor(of: find.text('לא הצלחנו לפתוח את השיחה'), matching: find.byType(AppEmptyState));
    await tap(tester, find.descendant(of: card, matching: find.text('ניסיון חוזר')));
    expect(card, findsNothing);
    expect(find.byType(ComposerBar), findsOneWidget);
  });

  for (final size in const [Size(1024, 700), Size(1280, 700), Size(1360, 700), Size(1920, 1000)]) {
    testWidgets('every conversation fits ${size.width.toInt()} wide', (tester) async {
      final router = await open(tester, '/chats', size: size);
      for (var i = 1; i <= 12; i++) {
        router.go('/chats/c$i');
        await settleProjects(tester);
        expect(tester.takeException(), isNull, reason: 'c$i');
        if (i == 1 && size.width >= 1350 && size.width < 1700) await tap(tester, glance);
      }
    });
  }
}

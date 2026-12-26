import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/bot_cards/data/bot_card_models.dart';
import 'package:companion/features/bot_cards/data/bot_cards_repository.dart';
import 'package:companion/features/bot_cards/logic/bot_card_format.dart';
import 'package:companion/features/bot_cards/logic/decisions.dart';
import 'package:companion/features/bot_cards/screens/decisions_screen.dart';
import 'package:companion/features/bot_cards/widgets/decision_pane.dart';
import 'package:companion/features/bot_cards/widgets/decision_row.dart';
import 'package:companion/features/chats/data/chat_models.dart';
import 'package:companion/features/chats/state/chats_state.dart';
import 'package:companion/features/bot_cards/widgets/thread_bot_cards.dart';
import 'package:companion/features/parked_questions/data/parked_question_models.dart';
import 'package:companion/features/parked_questions/data/parked_questions_repository.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/finders.dart';

/// An in-memory server for the cards: records every decision and takes the card off, as the real one does.
class FakeBotCardsRepository implements BotCardsRepository {
  FakeBotCardsRepository(this.cards);

  final List<BotCard> cards;
  final calls = <String>[];

  /// The next decision fails with this.
  AppError? failWith;

  @override
  Future<List<BotCard>> list() async => [...cards];

  @override
  Future<void> decide(BotCard card, Map<String, Object?> decision) async {
    calls.add('${card.id} $decision');
    final error = failWith;
    if (error != null) {
      failWith = null;
      cards.removeWhere((c) => c.id == card.id);
      throw error;
    }
    cards.removeWhere((c) => c.id == card.id);
  }

  @override
  Future<void> estimate(BotCard card, {required int priceMin, required int priceMax, required int durationMinutes, required int sessions, required int deposit}) => decide(card, {
    'action': 'estimate',
    'estimate': {'priceMin': priceMin, 'priceMax': priceMax, 'durationMinutes': durationMinutes, 'sessions': sessions, 'deposit': deposit},
  });

  @override
  Future<void> proposeSlot(BotCard card, DateTime start) => decide(card, {'action': 'propose_slot', 'start': start.toUtc().toIso8601String()});

  @override
  Future<void> reject(BotCard card, BotRejectReason reason, {String? text}) => decide(card, {
    'action': 'reject',
    'reason': reason.wire,
    if (text != null && text.trim().isNotEmpty) 'text': text.trim(),
  });

  @override
  Future<void> simple(BotCard card, BotCardAction action) => decide(card, {'action': action.wire});
}

final _since = DateTime.now().subtract(const Duration(hours: 3));

BotCard estimateCard() => BotCard(
  kind: BotCardKind.estimate,
  entityId: 'r1',
  customerId: 'u1',
  customerName: 'נועה לוי',
  since: _since,
  actions: const [BotCardAction.estimate, BotCardAction.needsConsultation, BotCardAction.decline],
  appointmentKind: 'session',
  details: const BotCardDetails(description: 'פרח לוטוס עדין', placement: 'שורש כף היד', size: 6, references: ['a', 'b']),
);

BotCard approvalCard({CardEstimate? estimate}) => BotCard(
  estimate: estimate,
  kind: BotCardKind.approval,
  entityId: 'r2',
  customerId: 'u2',
  customerName: 'דן כהן',
  since: _since,
  actions: const [BotCardAction.approve, BotCardAction.proposeSlot, BotCardAction.reject],
  appointmentKind: 'consultation',
  artistName: 'מאיה',
  start: DateTime.now().add(const Duration(days: 7)),
);

BotCard proofCard() => BotCard(
  kind: BotCardKind.proof,
  entityId: 'd1',
  customerId: 'u3',
  customerName: 'שירה בר',
  since: _since,
  actions: const [BotCardAction.verify, BotCardAction.reject, BotCardAction.unrelated],
  amount: 300,
);

BotCard healthCard() => BotCard(
  kind: BotCardKind.healthForm,
  entityId: 'h1',
  customerId: 'u4',
  customerName: 'יובל מזרחי',
  since: _since,
  actions: const [BotCardAction.approve, BotCardAction.reject, BotCardAction.willTalk],
  flagged: true,
  healthAnswers: const [
    HealthAnswer(question: 'האם אתה סובל מאחת מהבעיות הרפואיות הבאות?', answer: 'סוכרת, אסתמה', alert: true),
    HealthAnswer(question: 'האם את בהריון או מניקה?', answer: 'לא', alert: false),
  ],
);

BotCard settlementCard() => BotCard(
  kind: BotCardKind.settlement,
  entityId: 'd2',
  customerId: 'u5',
  conversationId: 'c5',
  customerName: 'אורי שחר',
  since: _since,
  actions: const [BotCardAction.refund, BotCardAction.forfeit, BotCardAction.credit],
  appointmentKind: 'session',
  start: DateTime.now().subtract(const Duration(days: 1)),
  amount: 400,
);

BotCard arrivalCard() => BotCard(
  kind: BotCardKind.arrival,
  entityId: 'a6',
  customerId: 'u6',
  conversationId: 'c6',
  customerName: 'גל ברק',
  since: _since,
  actions: const [BotCardAction.arrived, BotCardAction.noShow],
  appointmentKind: 'session',
  artistName: 'דור',
  start: DateTime.now().subtract(const Duration(minutes: 35)),
);

ParkedQuestion question({DateTime? windowExpiresAt}) => ParkedQuestion(
  id: 'pq1',
  conversationId: 'c9',
  customerId: 'u9',
  customerName: 'רון אביב',
  topic: ParkedTopic.parking,
  question: 'יש חניה ליד הסטודיו?',
  state: ParkedState.open,
  createdAt: _since,
  lastAskedAt: _since,
  windowExpiresAt: windowExpiresAt ?? DateTime.now().add(const Duration(hours: 5)),
);

class FakeQuestions implements ParkedQuestionsRepository {
  FakeQuestions([this.questions = const []]);

  List<ParkedQuestion> questions;
  final calls = <String>[];

  /// The next call fails with this.
  AppError? failWith;

  @override
  Future<List<ParkedQuestion>> list({String? conversationId, bool all = false}) async => questions;

  void _answer(String call) {
    calls.add(call);
    final error = failWith;
    if (error != null) {
      failWith = null;
      throw error;
    }
    questions = const [];
  }

  @override
  Future<ChatMessage> answer(String id, String text, {required String clientId, String? faqQuestion}) async {
    _answer('answer $id $text');
    return ChatMessage(id: 'm1', sender: MessageSender.staff, body: text, timestamp: DateTime.now());
  }

  @override
  Future<void> resolve(String id, ParkedResolution how) async => _answer('resolve $id ${how.wire}');
}

/// The inbox's conversations, fixed: the decisions page reads handovers and drafts from them.
class FakeChatList extends ChatListController {
  FakeChatList(this.chats);
  final List<ChatSummary> chats;

  @override
  Future<ChatListState> build() async => ChatListState(chats: chats);

  @override
  Future<void> refresh() async {}
}

ChatSummary chat(String id, {bool handover = false, bool draft = false, String? reason}) => ChatSummary(
  id: id,
  customerId: 'cu-$id',
  customerName: 'לקוח $id',
  customerPhone: '050-000000$id',
  status: handover ? ChatStatus.escalated : ChatStatus.botActive,
  control: handover ? ChatControl.staff : ChatControl.bot,
  lastMessagePreview: 'הודעה אחרונה',
  unreadCount: 0,
  staffCallReason: reason,
  lastMessageAt: DateTime.now().subtract(const Duration(minutes: 20)),
  draftWaiting: draft,
);

class _BrokenQuestions extends FakeQuestions {
  @override
  Future<List<ParkedQuestion>> list({String? conversationId, bool all = false}) async => throw AppError.network;
}

Future<void> pumpCards(
  WidgetTester tester,
  FakeBotCardsRepository repo, {
  List<ChatSummary> chats = const [],
  String at = '/chats/decisions',
  Size size = const Size(390, 1400),
  ParkedQuestionsRepository? questions,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [botCardsRepositoryProvider.overrideWithValue(repo), chatListProvider.overrideWith(() => FakeChatList(chats)), if (questions != null) parkedQuestionsRepositoryProvider.overrideWithValue(questions)],
  );
  addTearDown(container.dispose);
  final router = GoRouter(
    initialLocation: at,
    routes: [
      GoRoute(path: '/chats/decisions', builder: (_, _) => const DecisionsScreen()),
      GoRoute(
        path: '/thread/:id',
        builder: (_, s) => Scaffold(
          body: Column(
            children: [
              const Spacer(),
              ThreadBotCards(conversationId: s.pathParameters['id']!, customerId: 'none'),
            ],
          ),
        ),
      ),
      GoRoute(path: '/chats/:id', builder: (_, s) => Text('chat ${s.pathParameters['id']}')),
      GoRoute(path: '/customers/:id', builder: (_, s) => Text('customer ${s.pathParameters['id']}')),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light,
        locale: const Locale('he'),
        supportedLocales: const [Locale('he')],
        localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
      ),
    ),
  );
  await settleCards(tester);
}

Future<void> settleCards(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  group('the words', () {
    test('how long a card has waited', () {
      final now = DateTime(2026, 12, 14, 12);
      expect(botCardSince(now, now), 'הרגע');
      expect(botCardSince(now.subtract(const Duration(minutes: 5)), now), 'לפני 5 דקות');
      expect(botCardSince(now.subtract(const Duration(hours: 1)), now), 'לפני שעה');
      expect(botCardSince(now.subtract(const Duration(hours: 5)), now), 'לפני 5 שעות');
      expect(botCardSince(now.subtract(const Duration(days: 2)), now), 'לפני יומיים');
    });

    test('a size is centimetres or one of the three words', () {
      expect(botSizeLabel(6), '6 ס״מ');
      expect(botSizeLabel(6.5), '6.5 ס״מ');
      expect(botSizeLabel('large'), 'גדול');
      expect(botSizeLabel(null), isEmpty);
    });

    test('an action the app does not know is left out of a card', () {
      expect(BotCardAction.fromWire('will_talk'), BotCardAction.willTalk);
      expect(BotCardAction.fromWire('something_new'), isNull);
    });
  });

  group('the list', () {
    testWidgets('a row per card: who, what is asked, the facts, the primary action and one quiet one', (tester) async {
      await pumpCards(tester, FakeBotCardsRepository([estimateCard(), approvalCard(), proofCard(), healthCard()]));
      expect(find.text('נועה לוי'), findsOneWidget);
      expect(find.text('פרח לוטוס עדין · שורש כף היד · 6 ס״מ · 2 תמונות'), findsOneWidget);
      expect(button('לשלוח הערכה'), findsOneWidget);
      expect(button('צריך ייעוץ קודם'), findsOneWidget);
      // Turning something down lives in the card, never one tap away on the list.
      expect(button('לא לקחת את העבודה'), findsNothing);
      expect(button('לדחות את המועד'), findsNothing);
      expect(button('להציע מועד אחר'), findsOneWidget);
      expect(find.textContaining('עם מאיה'), findsOneWidget);
      expect(find.textContaining('₪300'), findsOneWidget);
      expect(button('לאשר תשלום'), findsOneWidget);
      // A health form is read before it is approved: its row only opens the card.
      expect(button('לקרוא את ההצהרה'), findsOneWidget);
      expect(button('לאשר את ההצהרה'), findsNothing);
      expect(find.text('יש תשובה שדורשת תשומת לב'), findsOneWidget);
    });

    testWidgets('a health form card shows what the customer answered before the approve button', (tester) async {
      await pumpCards(tester, FakeBotCardsRepository([healthCard()]));
      await tester.tap(button('לקרוא את ההצהרה'));
      await settleCards(tester);
      expect(find.text('מה הלקוח ענה'), findsOneWidget);
      expect(find.text('האם אתה סובל מאחת מהבעיות הרפואיות הבאות?'), findsOneWidget);
      expect(find.text('סוכרת, אסתמה'), findsOneWidget);
      expect(find.descendant(of: find.byType(ElasticSheetWrapper), matching: button('לאשר את ההצהרה')), findsOneWidget);
    });

    testWidgets('the card opens whole, with every action and the way to the conversation', (tester) async {
      await pumpCards(tester, FakeBotCardsRepository([settlementCard()]));
      await tester.tap(find.text('אורי שחר'));
      await settleCards(tester);
      Finder inSheet(String label) => find.descendant(of: find.byType(ElasticSheetWrapper), matching: button(label));
      expect(inSheet('זיכוי לתור הבא'), findsOneWidget);
      expect(inSheet('להחזיר את המקדמה'), findsOneWidget);
      expect(inSheet('המקדמה לא מוחזרת'), findsOneWidget);
      await tester.tap(button('לשיחה עם אורי שחר'));
      await settleCards(tester);
      expect(find.text('chat c5'), findsOneWidget);
    });

    testWidgets('a handover and a draft are decisions too, and open their conversation', (tester) async {
      await pumpCards(tester, FakeBotCardsRepository([estimateCard()]), chats: [chat('7', draft: true), chat('8', handover: true, reason: 'complaint')]);
      // The customer who waits for a human comes first.
      expect(tester.getTopLeft(find.text('לקוח 8')).dy, lessThan(tester.getTopLeft(find.text('נועה לוי')).dy));
      expect(find.text('תלונה'), findsOneWidget);
      expect(button('לבדוק את הטיוטה'), findsOneWidget);
      await tester.tap(button('לשיחה'));
      await settleCards(tester);
      expect(find.text('chat 8'), findsOneWidget);
    });

    testWidgets('a chip per type narrows the list, with its count', (tester) async {
      await pumpCards(tester, FakeBotCardsRepository([estimateCard(), approvalCard(), proofCard()]), chats: [chat('8', handover: true)]);
      expect(find.text('הכל 4'), findsOneWidget);
      expect(find.text('הצהרה 1'), findsNothing);
      await tester.ensureVisible(find.text('תשלום 1'));
      await tester.tap(find.text('תשלום 1'));
      await settleCards(tester);
      expect(find.text('שירה בר'), findsOneWidget);
      expect(find.text('נועה לוי'), findsNothing);
      expect(find.text('לקוח 8'), findsNothing);
      await tester.ensureVisible(find.text('הכל 4'));
      await tester.tap(find.text('הכל 4'));
      await settleCards(tester);
      expect(find.text('נועה לוי'), findsOneWidget);
    });

    testWidgets('says so when nothing waits', (tester) async {
      await pumpCards(tester, FakeBotCardsRepository([]));
      expect(find.text('אין החלטות פתוחות'), findsOneWidget);
    });

    testWidgets('on a computer a long list is in pages of whole cards that fit the window, under the type filter', (tester) async {
      final waiting = [for (var i = 10; i < 30; i++) chat('$i', handover: true)];
      await pumpCards(tester, FakeBotCardsRepository([estimateCard()]), chats: waiting, size: const Size(1440, 800));
      expectPageFits(tester);
      List<Rect> cards() => [for (final e in find.byType(DecisionLine).hitTestable().evaluate()) tester.getRect(find.byWidget(e.widget))];
      final pager = tester.getRect(find.byType(AppPager));
      final first = cards();
      expect(first, isNotEmpty);
      for (final card in first) {
        expect(card.bottom, lessThanOrEqualTo(pager.top + 0.5), reason: 'a card is never cut by the pager');
      }
      expect(find.text('הכל 21'), findsOneWidget);
      Finder inList(String text) => find.descendant(of: find.byType(DecisionLine), matching: find.text(text));
      expect(inList('לקוח 10'), findsOneWidget);

      await nextPage(tester);
      await settleCards(tester);
      expectPageFits(tester);
      expect(inList('לקוח 10'), findsNothing);
      expect(find.text('הכל 21'), findsOneWidget, reason: 'the filter stays over every page');
      expect(pagerOf(tester).page, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a phone keeps one scrolling list', (tester) async {
      await pumpCards(tester, FakeBotCardsRepository([estimateCard()]), chats: [for (var i = 10; i < 30; i++) chat('$i', handover: true)]);
      expect(find.byType(PagedList), findsNothing);
      expect(find.byType(AppPager), findsNothing);
    });
  });

  group('on a computer', () {
    const window = Size(1440, 900);
    Finder pane(Finder what) => find.descendant(of: find.byType(DecisionPane), matching: what);
    Finder line(String name) => find.descendant(of: find.byType(DecisionLine), matching: find.text(name));
    Future<void> desk(WidgetTester tester, FakeBotCardsRepository repo, {List<ChatSummary> chats = const [], FakeQuestions? questions, Size size = window}) =>
        pumpCards(tester, repo, chats: chats, questions: questions ?? FakeQuestions(), size: size);
    Future<void> press(WidgetTester tester, Finder what) async {
      await tester.tap(what);
      await settleCards(tester);
    }

    testWidgets('the first decision is open beside the list, with every fact and every answer', (tester) async {
      await desk(tester, FakeBotCardsRepository([estimateCard(), settlementCard()]));
      expect(find.byType(DecisionLine), findsNWidgets(2));
      expect(pane(find.text('פרח לוטוס עדין')), findsOneWidget);
      expect(pane(button('שליחת ההערכה')), findsOneWidget);
      expect(pane(button('צריך ייעוץ קודם')), findsOneWidget);
      expect(pane(button('לא לקחת את העבודה')), findsOneWidget);
      await press(tester, line('אורי שחר'));
      expect(pane(find.text('₪400')), findsOneWidget);
      expect(pane(button('המקדמה לא מוחזרת')), findsOneWidget);
      expect(find.byType(DecisionRow), findsNothing);
    });

    testWidgets('an estimate goes out from the page, and the next decision opens', (tester) async {
      final repo = FakeBotCardsRepository([estimateCard(), approvalCard(), proofCard()]);
      await desk(tester, repo);
      expect(tester.widget<AppButton>(button('שליחת ההערכה')).onPressed, isNull);
      final fields = pane(find.descendant(of: find.byType(AppTextField), matching: find.byType(EditableText)));
      await tester.enterText(fields.at(0), '800');
      await tester.enterText(fields.at(1), '1200');
      await tester.pump();
      expect(tester.widget<AppButton>(button('שליחת ההערכה')).onPressed, isNull, reason: 'no length and no deposit were chosen');
      await press(tester, pane(find.text('בחרו משך')));
      await press(tester, find.text('שעה וחצי'));
      expect(tester.widget<AppButton>(button('שליחת ההערכה')).onPressed, isNull);
      await press(tester, pane(find.text('₪200')));
      await press(tester, button('שליחת ההערכה'));
      expect(repo.calls, ['estimate/r1 {action: estimate, estimate: {priceMin: 800, priceMax: 1200, durationMinutes: 90, sessions: 1, deposit: 200}}']);
      expect(find.text('ההערכה נשלחה ללקוח'), findsOneWidget);
      expect(line('נועה לוי'), findsNothing);
      expect(pane(find.text('דן כהן')), findsOneWidget);
    });

    testWidgets('an answer the customer hears about asks in place; Escape and "ביטול" go back', (tester) async {
      final repo = FakeBotCardsRepository([proofCard()]);
      await desk(tester, repo);
      await press(tester, button('לאשר תשלום'));
      expect(pane(find.text('התשלום יאושר והלקוח יקבל הודעה שהתור נקבע.')), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settleCards(tester);
      expect(button('אישור'), findsNothing);
      await press(tester, button('התשלום לא תקין'));
      await press(tester, button('ביטול'));
      expect(repo.calls, isEmpty);
      await press(tester, button('לאשר תשלום'));
      await press(tester, button('אישור'));
      expect(repo.calls, ['proof/d1 {action: verify}']);
      expect(find.text('אין החלטות פתוחות'), findsOneWidget);
      expect(find.byType(DecisionPane), findsNothing);
    });

    testWidgets('an approval says how long the job is, its price and its deposit', (tester) async {
      await desk(tester, FakeBotCardsRepository([approvalCard(estimate: const CardEstimate(durationMinutes: 240, priceMin: 1600, priceMax: 1900, deposit: 200))]));
      expect(pane(find.text('4 שעות')), findsOneWidget);
      expect(pane(find.text('₪1,600 עד ₪1,900')), findsOneWidget);
      expect(pane(find.text('₪200')), findsOneWidget);
    });

    testWidgets('a slot is turned down with a reason, in place', (tester) async {
      final repo = FakeBotCardsRepository([approvalCard()]);
      await desk(tester, repo);
      await press(tester, button('לדחות את המועד'));
      await press(tester, find.text('סיבה אחרת (אכתוב ללקוח)'));
      expect(tester.widget<AppButton>(button('שליחה ללקוח')).onPressed, isNull);
      await press(tester, find.text('המועד כבר שמור'));
      await press(tester, button('שליחה ללקוח'));
      expect(repo.calls, ['approval/r2 {action: reject, reason: slot_reserved}']);
    });

    testWidgets('an answer that failed stays with what was written, and somebody else\'s answer takes the card off', (tester) async {
      final repo = FakeBotCardsRepository([approvalCard(), proofCard()])..failWith = const AppError(code: 'bot_card_not_open', message: 'הכרטיס כבר טופל.', status: 409);
      await desk(tester, repo);
      await press(tester, button('להציע מועד אחר'));
      await press(tester, button('שליחת ההצעה'));
      expect(find.text('הכרטיס כבר טופל.'), findsOneWidget);
      expect(line('דן כהן'), findsNothing);
      expect(pane(find.text('שירה בר')), findsOneWidget);
    });

    testWidgets('a question is answered or closed beside the list', (tester) async {
      final questions = FakeQuestions([question()])..failWith = AppError.network;
      await desk(tester, FakeBotCardsRepository([proofCard()]), questions: questions);
      await tester.enterText(pane(find.byType(EditableText)).first, 'לגבי החניה: יש חניון מול הסטודיו');
      await tester.pump();
      await press(tester, button('לשלוח ללקוח'));
      expect(find.text('אין חיבור. התשובה נשמרה כאן, אפשר לנסות שוב.'), findsOneWidget);
      await press(tester, button('לשלוח ללקוח'));
      expect(questions.calls.last, 'answer pq1 לגבי החניה: יש חניון מול הסטודיו');
      expect(find.text('התשובה נשלחה'), findsOneWidget);
      expect(pane(find.text('שירה בר')), findsOneWidget);
    });

    testWidgets('a question is closed without an answer, and says so', (tester) async {
      final questions = FakeQuestions([question(windowExpiresAt: DateTime.now().subtract(const Duration(hours: 1)))]);
      await desk(tester, FakeBotCardsRepository([]), questions: questions);
      expect(button('שליחת תבנית'), findsOneWidget);
      await press(tester, button('לא צריך תשובה'));
      expect(questions.calls, ['resolve pq1 not_needed']);
      expect(find.text('השאלה נסגרה'), findsOneWidget);
    });

    testWidgets('a call says why the bot called and leads to the conversation', (tester) async {
      await desk(tester, FakeBotCardsRepository([]), chats: [chat('8', handover: true, reason: 'complaint')]);
      expect(pane(find.text('תלונה')), findsOneWidget);
      expect(pane(find.text('הודעה אחרונה')), findsOneWidget);
      await press(tester, button('לשיחה'));
      expect(find.text('chat 8'), findsOneWidget);
    });

    testWidgets('the type is a dropdown, and an emptied type leads back to the rest', (tester) async {
      final repo = FakeBotCardsRepository([estimateCard(), proofCard()]);
      await desk(tester, repo);
      await press(tester, find.text('הכל 2'));
      await press(tester, find.text('תשלום 1'));
      expect(find.byType(DecisionLine), findsOneWidget);
      expect(pane(find.text('שירה בר')), findsOneWidget);
      await press(tester, button('לאשר תשלום'));
      await press(tester, button('אישור'));
      expect(find.text('אין החלטות מהסוג הזה'), findsOneWidget);
      await press(tester, button('הצגת הכל'));
      expect(pane(find.text('נועה לוי')), findsOneWidget);
    });

    testWidgets('says when a part of the list did not load, instead of leaving it out in silence', (tester) async {
      final questions = _BrokenQuestions();
      await desk(tester, FakeBotCardsRepository([proofCard()]), questions: questions);
      expect(find.text('חלק מההחלטות לא נטענו.'), findsOneWidget);
      expect(line('שירה בר'), findsOneWidget);
    });

    for (final size in const [Size(1024, 700), Size(1920, 1080)]) {
      testWidgets('holds every kind at ${size.width.round()} wide', (tester) async {
        final cards = [estimateCard(), approvalCard(), proofCard(), healthCard(), settlementCard(), arrivalCard()];
        await desk(tester, FakeBotCardsRepository(cards), questions: FakeQuestions([question()]), size: size);
        for (final name in ['רון אביב', 'נועה לוי', 'דן כהן', 'שירה בר', 'יובל מזרחי', 'אורי שחר', 'גל ברק']) {
          await press(tester, line(name));
          expect(pane(find.text(name)), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      });
    }
  });

  group('the decisions (pure)', () {
    test('a handover first, then the rest oldest first; a closed conversation is left out', () {
      final now = DateTime.now();
      final closed = ChatSummary(
        id: 'x', customerId: 'cx', customerName: 'x', customerPhone: '', status: ChatStatus.closed,
        lastMessagePreview: '', unreadCount: 0, draftWaiting: true,
      );
      final list = decisionsOf(cards: [estimateCard(), proofCard()], chats: [chat('1', draft: true), chat('2', handover: true), closed], now: now);
      expect(list.first.type, DecisionType.call);
      expect(list.map((d) => d.type), containsAll([DecisionType.draft, DecisionType.estimate, DecisionType.proof]));
      expect(list, hasLength(4));
    });
  });

  group('a deposit to settle', () {
    testWidgets('shows the deposit and its three choices, and crediting asks first', (tester) async {
      final repo = FakeBotCardsRepository([settlementCard()]);
      await pumpCards(tester, repo);
      expect(find.textContaining('התור לא התקיים · מקדמה ₪400'), findsOneWidget);
      await tester.tap(button('זיכוי לתור הבא'));
      await settleCards(tester);
      expect(find.textContaining('זיכוי לתור הבא של הלקוח'), findsOneWidget);
      await tester.tap(button('אישור'));
      await settleCards(tester);
      expect(repo.calls, ['settlement/d2 {action: credit}']);
    });
  });

  group('whether the customer came', () {
    testWidgets('both answers are on the row; "did not come" says what the bot does and asks first', (tester) async {
      final repo = FakeBotCardsRepository([arrivalCard()]);
      await pumpCards(tester, repo);
      expect(find.textContaining('הלקוח הגיע? · '), findsOneWidget);
      await tester.tap(button('לא הגיע'));
      await settleCards(tester);
      expect(find.textContaining('יציע לו מועד חדש'), findsOneWidget);
      await tester.tap(button('אישור'));
      await settleCards(tester);
      expect(repo.calls, ['arrival/a6 {action: no_show}']);
    });

    testWidgets('"came" is one tap', (tester) async {
      final repo = FakeBotCardsRepository([arrivalCard()]);
      await pumpCards(tester, repo);
      await tester.tap(button('הגיע'));
      await settleCards(tester);
      expect(repo.calls, ['arrival/a6 {action: arrived}']);
    });
  });

  group('for someone else (B-28)', () {
    testWidgets('a card the customer opened for someone else says whom it is for', (tester) async {
      final card = BotCard(
        kind: BotCardKind.estimate,
        entityId: 'r9',
        customerId: 'u9',
        customerName: 'דנה',
        participant: 'הבן שלי',
        since: _since,
        actions: const [BotCardAction.estimate],
      );
      await pumpCards(tester, FakeBotCardsRepository([card]));
      expect(find.text('דנה · בשביל הבן שלי'), findsOneWidget);
    });
  });

  group('in the conversation (B-27)', () {
    test('a conversation shows its own cards, and a card without a conversation by its customer', () {
      final cards = [estimateCard(), settlementCard()];
      expect(ThreadBotCards.of(cards, conversationId: 'c5', customerId: 'u5').map((c) => c.id), ['settlement/d2']);
      expect(ThreadBotCards.of(cards, conversationId: 'cX', customerId: 'u1').map((c) => c.id), ['estimate/r1']);
      expect(ThreadBotCards.of(cards, conversationId: 'cX', customerId: 'u9'), isEmpty);
    });
  });

  group('the strip above the composer', () {
    testWidgets('one line per card with the primary action; the arrow opens the whole card, without the way to the chat', (tester) async {
      final other = BotCard(
        kind: BotCardKind.proof,
        entityId: 'd9',
        customerId: 'u5',
        conversationId: 'c5',
        customerName: 'אורי שחר',
        since: _since,
        actions: const [BotCardAction.verify, BotCardAction.reject, BotCardAction.unrelated],
        amount: 250,
      );
      await pumpCards(tester, FakeBotCardsRepository([settlementCard(), other]), at: '/thread/c5');
      expect(find.text('2 החלטות מחכות'), findsOneWidget);
      expect(find.text('התור לא התקיים, מה עושים במקדמה?'), findsOneWidget);
      expect(button('זיכוי לתור הבא'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('2 מתוך 2'));
      await settleCards(tester);
      expect(find.text('שלח/ה אישור תשלום'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('כל הפרטים והאפשרויות'));
      await settleCards(tester);
      expect(button('לא קשור לתשלום'), findsOneWidget);
      expect(find.textContaining('לשיחה עם'), findsNothing);
    });
  });

  group('deciding', () {
    testWidgets('an estimate needs a range, a length and a deposit of its own, then goes out, and the card leaves', (tester) async {
      final repo = FakeBotCardsRepository([estimateCard()]);
      await pumpCards(tester, repo);
      await tester.tap(button('לשלוח הערכה'));
      await settleCards(tester);
      expect(tester.widget<AppButton>(button('שליחת ההערכה')).onPressed, isNull);
      final fields = find.descendant(of: find.byType(AppTextField), matching: find.byType(EditableText));
      await tester.enterText(fields.at(0), '800');
      await tester.enterText(fields.at(1), '1200');
      await tester.pump();
      expect(tester.widgetList<AppChip>(find.byType(AppChip)).where((c) => c.selected).map((c) => c.label), ['הכל 1', '1'], reason: 'besides the filter of the list, only the number of sessions starts chosen');
      bool open() => tester.widget<AppButton>(button('שליחת ההערכה')).onPressed != null;
      Future<void> pick(String label) async {
        await tester.ensureVisible(find.text(label).last);
        await tester.tap(find.text(label).last);
        await tester.pump();
      }

      await pick('3 שעות');
      await pick('2');
      expect(open(), isFalse, reason: 'the deposit was not chosen');
      await pick('סכום אחר');
      expect(open(), isFalse);
      final amount = find.descendant(of: find.byType(AppTextField), matching: find.byType(EditableText)).at(2);
      await tester.enterText(amount, '1500');
      await tester.pump();
      expect(find.text('המקדמה גבוהה מהמחיר'), findsOneWidget);
      expect(open(), isFalse);
      await tester.enterText(amount, '350');
      await tester.pump();
      expect(open(), isTrue);
      await pick('בלי מקדמה');
      await tester.tap(button('שליחת ההערכה'));
      await settleCards(tester);
      expect(repo.calls, ['estimate/r1 {action: estimate, estimate: {priceMin: 800, priceMax: 1200, durationMinutes: 180, sessions: 2, deposit: 0}}']);
      expect(find.text('נועה לוי'), findsNothing);
      expect(find.text('אין החלטות פתוחות'), findsOneWidget);
    });

    testWidgets('a maximum below the minimum cannot be sent', (tester) async {
      await pumpCards(tester, FakeBotCardsRepository([estimateCard()]));
      await tester.tap(button('לשלוח הערכה'));
      await settleCards(tester);
      final fields = find.descendant(of: find.byType(AppTextField), matching: find.byType(EditableText));
      await tester.enterText(fields.at(0), '900');
      await tester.enterText(fields.at(1), '500');
      await tester.pump();
      expect(find.text('צריך להיות לפחות כמו המינימום'), findsOneWidget);
      expect(tester.widget<AppButton>(button('שליחת ההערכה')).onPressed, isNull);
    });

    testWidgets('approving asks first, because the customer is told', (tester) async {
      final repo = FakeBotCardsRepository([approvalCard()]);
      await pumpCards(tester, repo);
      await tester.tap(button('לאשר'));
      await settleCards(tester);
      expect(find.textContaining('המועד ישוריין והלקוח יקבל הודעה'), findsOneWidget);
      expect(repo.calls, isEmpty);
      await tester.tap(button('אישור'));
      await settleCards(tester);
      expect(repo.calls, ['approval/r2 {action: approve}']);
    });

    testWidgets('a slot turned down for "other" needs the words for the customer', (tester) async {
      final repo = FakeBotCardsRepository([approvalCard()]);
      await pumpCards(tester, repo);
      await tester.tap(find.text('דן כהן'));
      await settleCards(tester);
      await tester.tap(button('לדחות את המועד'));
      await settleCards(tester);
      await tester.tap(find.text('סיבה אחרת (אכתוב ללקוח)'));
      await tester.pump();
      expect(tester.widget<AppButton>(button('שליחה ללקוח')).onPressed, isNull);
      await tester.enterText(find.descendant(of: find.byType(AppTextArea), matching: find.byType(EditableText)), 'האמנית בחופשה');
      await tester.pump();
      await tester.tap(button('שליחה ללקוח'));
      await settleCards(tester);
      expect(repo.calls, ['approval/r2 {action: reject, reason: other, text: האמנית בחופשה}']);
    });

    testWidgets('a fixed reason goes out without text', (tester) async {
      final repo = FakeBotCardsRepository([approvalCard()]);
      await pumpCards(tester, repo);
      await tester.tap(find.text('דן כהן'));
      await settleCards(tester);
      await tester.tap(button('לדחות את המועד'));
      await settleCards(tester);
      await tester.tap(find.text('המועד כבר שמור'));
      await tester.pump();
      await tester.tap(button('שליחה ללקוח'));
      await settleCards(tester);
      expect(repo.calls, ['approval/r2 {action: reject, reason: slot_reserved}']);
    });

    testWidgets('another slot goes out as a UTC time in the future', (tester) async {
      final repo = FakeBotCardsRepository([approvalCard()]);
      await pumpCards(tester, repo);
      await tester.tap(button('להציע מועד אחר'));
      await settleCards(tester);
      await tester.tap(button('שליחת ההצעה'));
      await settleCards(tester);
      expect(repo.calls.single, matches(RegExp(r'^approval/r2 \{action: propose_slot, start: \d{4}-\d\d-\d\dT\d\d:\d\d:\d\d\.\d+Z\}$')));
    });

    testWidgets('a card somebody else decided first says so and leaves the list', (tester) async {
      final repo = FakeBotCardsRepository([proofCard()])..failWith = const AppError(code: 'bot_card_not_open', message: 'הכרטיס כבר טופל.', status: 409);
      await pumpCards(tester, repo);
      await tester.tap(button('לאשר תשלום'));
      await settleCards(tester);
      await tester.tap(button('אישור'));
      await settleCards(tester);
      expect(find.text('הכרטיס כבר טופל.'), findsOneWidget);
      expect(find.text('שירה בר'), findsNothing);
    });

    testWidgets('the customer at the top of the card opens the customer', (tester) async {
      await pumpCards(tester, FakeBotCardsRepository([estimateCard()]));
      await tester.tap(find.text('נועה לוי'));
      await settleCards(tester);
      await tester.tap(find.text('נועה לוי').last);
      await settleCards(tester);
      expect(find.text('customer u1'), findsOneWidget);
    });
  });
}

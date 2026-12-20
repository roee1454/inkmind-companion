import 'package:companion/core/api/api_client.dart';
import 'package:companion/core/api/mock/mock_api_adapter.dart';
import 'package:companion/core/api/session_tokens.dart';
import 'package:companion/core/config/app_config.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/bot_cards/logic/decisions.dart';
import 'package:companion/features/chats/data/chat_models.dart';
import 'package:companion/features/parked_questions/data/parked_question_models.dart';
import 'package:companion/features/parked_questions/data/parked_questions_repository.dart';
import 'package:companion/features/parked_questions/logic/parked_format.dart';
import 'package:companion/features/parked_questions/widgets/parked_questions_bar.dart';
import 'package:companion/features/settings/data/settings_models.dart';
import 'package:companion/features/settings/state/settings_state.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart' show MessageSender;
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/finders.dart';

final _now = DateTime.now();

ParkedQuestion _q({
  String id = 'pq-1',
  String conversationId = 'c3',
  ParkedTopic topic = ParkedTopic.parking,
  String question = 'יש חניה ליד הסטודיו?',
  ParkedState state = ParkedState.open,
  int askCount = 1,
  Duration age = const Duration(minutes: 20),
  ParkedRequest? request,
  DateTime? windowExpiresAt,
  bool english = false,
}) => ParkedQuestion(
  id: id,
  conversationId: conversationId,
  customerId: 'cust-$conversationId',
  customerName: 'נועה',
  topic: topic,
  question: question,
  customerWords: 'ויש חניה ליד הסטודיו?',
  state: state,
  askCount: askCount,
  createdAt: _now.subtract(age),
  lastAskedAt: _now.subtract(age),
  request: request,
  windowExpiresAt: windowExpiresAt ?? _now.add(const Duration(hours: 20)),
  english: english,
);

ChatSummary _chat(String id, {ChatStatus status = ChatStatus.botActive, ChatControl control = ChatControl.bot, bool draft = false}) => ChatSummary(
  id: id,
  customerId: 'cust-$id',
  customerName: 'לקוח $id',
  customerPhone: '050-000-0000',
  status: status,
  control: control,
  lastMessagePreview: '',
  unreadCount: 0,
  lastMessageAt: _now.subtract(const Duration(hours: 2)),
  draftWaiting: draft,
);

/// An in-memory server for the questions: records each answer and close, and answers like the real one.
class FakeParkedRepository implements ParkedQuestionsRepository {
  FakeParkedRepository(this.questions);

  final List<ParkedQuestion> questions;
  final calls = <String>[];
  AppError? failWith;

  @override
  Future<List<ParkedQuestion>> list({String? conversationId, bool all = false}) async => [
    for (final q in questions)
      if ((all || q.waiting) && (conversationId == null || q.conversationId == conversationId)) q,
  ];

  @override
  Future<ChatMessage> answer(String id, String text, {required String clientId, String? faqQuestion}) async {
    calls.add('answer $id "$text"${faqQuestion == null ? '' : ' faq "$faqQuestion"'}');
    final e = failWith;
    if (e != null) {
      failWith = null;
      throw e;
    }
    questions.removeWhere((q) => q.id == id);
    return ChatMessage(id: 'm-new', sender: MessageSender.staff, body: text, timestamp: DateTime.now(), clientId: clientId, answersParkedQuestion: id);
  }

  @override
  Future<void> resolve(String id, ParkedResolution how) async {
    calls.add('resolve $id ${how.wire}');
    questions.removeWhere((q) => q.id == id);
  }
}

class _NoFaq extends FaqSection {
  @override
  Future<List<FaqEntry>> load() async => const [
    FaqEntry(id: 'f1', question: 'מה שעות הפתיחה?', answer: 'א׳-ה׳ 10:00-20:00'),
    FaqEntry(id: 'f2', question: 'איפה חונים?', answer: 'יש חניון ציבורי מול הסטודיו.'),
  ];
}

Future<FakeParkedRepository> _pumpBar(WidgetTester tester, List<ParkedQuestion> questions) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repo = FakeParkedRepository(questions);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        parkedQuestionsRepositoryProvider.overrideWithValue(repo),
        faqProvider.overrideWith(_NoFaq.new),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('he'),
        supportedLocales: const [Locale('he')],
        localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
        home: const Scaffold(
          body: Column(children: [Expanded(child: SizedBox()), ParkedQuestionsBar(conversationId: 'c3')]),
        ),
      ),
    ),
  );
  await _settle(tester);
  return repo;
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  group('decisions', () {
    test('a handover comes first, then the questions, then the cards and drafts, each oldest first', () {
      final ds = decisionsOf(
        cards: const [],
        chats: [_chat('c1', status: ChatStatus.escalated, control: ChatControl.staff), _chat('c2', draft: true)],
        questions: [
          _q(id: 'new', age: const Duration(minutes: 5)),
          _q(id: 'old', age: const Duration(hours: 3)),
          _q(id: 'done', state: ParkedState.answered),
        ],
        now: _now,
      );
      expect([for (final d in ds) d.id], ['call/c1', 'question/old', 'question/new', 'draft/c2']);
      expect(ds[1].type, DecisionType.question);
      expect(ds[1].question, 'שאלה של לקוח מחכה');
    });

    test('the facts of a question name the booking it came up in', () {
      final d = Decision.parked(_q(request: const ParkedRequest(id: 'r', state: 'choosing_slot', kind: 'session', artistName: 'רואי')));
      expect(d.facts, 'יש חניה ליד הסטודיו? · בקשה: קעקוע אצל רואי, בחירת מועד');
      expect(Decision.parked(_q()).facts, 'יש חניה ליד הסטודיו?');
      expect(Decision.parked(_q(request: const ParkedRequest(id: 'r', state: 'cancelled'))).facts, 'יש חניה ליד הסטודיו? · הבקשה נסגרה');
    });
  });

  group('format', () {
    test('the answer starts with the topic', () {
      expect(answerPrefix(ParkedTopic.parking), 'לגבי החניה: ');
      expect(answerPrefix(ParkedTopic.other), 'לגבי השאלה ששאלת: ');
    });

    test('the strip says the bot carries on, or how often the customer asked', () {
      expect(questionSubtitle(_q(), _now), 'יש חניה ליד הסטודיו? · לפני 20 דקות · הבוט ממשיך בהזמנה');
      expect(questionSubtitle(_q(askCount: 3), _now), 'יש חניה ליד הסטודיו? · לפני 20 דקות · שאל/ה 3 פעמים');
    });

    test('FAQ answers that share a word with the question come first', () {
      final faq = ['מה שעות הפתיחה?', 'איפה החניה הכי קרובה?', 'כמה עולה קעקוע קטן?'];
      expect(rankFaq(faq, _q(), text: (s) => s).first, 'איפה החניה הכי קרובה?');
    });

    test('an unknown topic or state from a newer server still reads', () {
      final q = parkedQuestionFromJson({
        'id': 'x',
        'conversationId': 'c',
        'customerId': 'u',
        'customerName': null,
        'topic': 'tattoo_sizes',
        'question': 'q',
        'customerWords': null,
        'state': 'archived',
        'askCount': 2,
        'createdAt': '2026-12-20T10:00:00.000Z',
        'lastAskedAt': '2026-12-20T11:00:00.000Z',
        'request': null,
        'windowExpiresAt': null,
        'language': 'en',
        'answer': null,
        'messageId': 'm1',
      });
      expect(q.topic, ParkedTopic.other);
      expect(q.waiting, isFalse);
      expect(q.english, isTrue);
      expect(q.displayName, 'לקוח ללא שם');
      expect(q.windowOpen(DateTime.now()), isFalse);
    });
  });

  group('the strip in the conversation', () {
    testWidgets('one question: what was asked and "לענות", no count', (tester) async {
      await _pumpBar(tester, [_q()]);
      expect(find.text('שאלה מחכה לתשובה'), findsOneWidget);
      expect(find.textContaining('יש חניה ליד הסטודיו?'), findsOneWidget);
      expect(button('לענות'), findsOneWidget);
      expect(find.textContaining('שאלות מחכות'), findsNothing);
    });

    testWidgets('two questions show the count once', (tester) async {
      await _pumpBar(tester, [_q(), _q(id: 'pq-2', topic: ParkedTopic.whatToBring, question: 'מה להביא?')]);
      expect(find.text('2 שאלות מחכות'), findsOneWidget);
    });

    testWidgets('another conversation\'s question is not shown here', (tester) async {
      await _pumpBar(tester, [_q(conversationId: 'c9')]);
      expect(find.text('שאלה מחכה לתשובה'), findsNothing);
    });

    testWidgets('answering sends the text with the topic in front, not saved as FAQ unless chosen', (tester) async {
      final repo = await _pumpBar(tester, [_q()]);
      await tester.tap(button('לענות'));
      await _settle(tester);
      expect(find.text('תשובה ללקוח'), findsOneWidget);
      expect(find.text('ויש חניה ליד הסטודיו?'), findsOneWidget);
      final field = find.byType(TextField).first;
      expect(tester.widget<TextField>(field).controller!.text, 'לגבי החניה: ');
      await tester.enterText(field, 'לגבי החניה: יש חניון מול הסטודיו.');
      await tester.pump();
      await tester.tap(button('לשלוח ללקוח'));
      await _settle(tester);
      expect(repo.calls, ['answer pq-1 "לגבי החניה: יש חניון מול הסטודיו."']);
      expect(find.text('התשובה נשלחה'), findsOneWidget);
      expect(find.text('שאלה מחכה לתשובה'), findsNothing);
    });

    testWidgets('the prefix alone cannot be sent', (tester) async {
      final repo = await _pumpBar(tester, [_q()]);
      await tester.tap(button('לענות'));
      await _settle(tester);
      await tester.tap(button('לשלוח ללקוח'));
      await _settle(tester);
      expect(repo.calls, isEmpty);
    });

    testWidgets('saving as a frequent question is a choice, with the question editable', (tester) async {
      final repo = await _pumpBar(tester, [_q()]);
      await tester.tap(button('לענות'));
      await _settle(tester);
      expect(find.text('השאלה כפי שתופיע'), findsNothing);
      await tester.enterText(find.byType(TextField).first, 'לגבי החניה: חניון מול הסטודיו.');
      await tester.tap(find.text('לשמור כשאלה נפוצה, כדי שהבוט יענה לבד בפעם הבאה'));
      await _settle(tester);
      expect(find.text('השאלה כפי שתופיע'), findsOneWidget);
      await tester.tap(button('לשלוח ללקוח'));
      await _settle(tester);
      expect(repo.calls, ['answer pq-1 "לגבי החניה: חניון מול הסטודיו." faq "יש חניה ליד הסטודיו?"']);
    });

    testWidgets('after 24 hours the sheet offers a template instead of a free answer', (tester) async {
      await _pumpBar(tester, [_q(windowExpiresAt: _now.subtract(const Duration(hours: 6)))]);
      await tester.tap(button('לענות'));
      await _settle(tester);
      expect(find.textContaining('וואטסאפ מאפשר לשלוח רק תבנית'), findsOneWidget);
      expect(button('שליחת תבנית'), findsOneWidget);
      expect(button('לשלוח ללקוח'), findsNothing);
    });

    testWidgets('someone answered first: the sheet says so and keeps the text', (tester) async {
      final repo = await _pumpBar(tester, [_q()]);
      repo.failWith = const AppError(code: 'parked_question_not_open', message: 'כבר ענו על השאלה הזו', status: 409);
      await tester.tap(button('לענות'));
      await _settle(tester);
      await tester.enterText(find.byType(TextField).first, 'לגבי החניה: יש.');
      await tester.pump();
      await tester.tap(button('לשלוח ללקוח'));
      await _settle(tester);
      expect(find.text('מישהו כבר ענה על השאלה הזו.'), findsOneWidget);
      expect(find.text('לגבי החניה: יש.'), findsOneWidget);
    });

    testWidgets('no connection: the text stays for another try', (tester) async {
      final repo = await _pumpBar(tester, [_q()]);
      repo.failWith = AppError.network;
      await tester.tap(button('לענות'));
      await _settle(tester);
      await tester.enterText(find.byType(TextField).first, 'לגבי החניה: יש.');
      await tester.pump();
      await tester.tap(button('לשלוח ללקוח'));
      await _settle(tester);
      expect(find.text('אין חיבור. התשובה נשמרה כאן, אפשר לנסות שוב.'), findsOneWidget);
      await tester.tap(button('לשלוח ללקוח'));
      await _settle(tester);
      expect(repo.calls.length, 2);
      expect(find.text('התשובה נשלחה'), findsOneWidget);
    });

    testWidgets('the arrow closes a question without sending', (tester) async {
      final repo = await _pumpBar(tester, [_q()]);
      await tester.tap(find.bySemanticsLabel('כל הפרטים והאפשרויות'));
      await _settle(tester);
      await tester.tap(find.text('לא צריך תשובה'));
      await _settle(tester);
      expect(repo.calls, ['resolve pq-1 not_needed']);
      expect(find.text('שאלה מחכה לתשובה'), findsNothing);
    });
  });

  group('offline mode', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    ParkedQuestionsRepository repo() => ParkedQuestionsRepository(
      ApiClient(
        config: const AppConfig(apiBaseUrl: 'http://unused', useMockApi: true),
        session: const NoSession(),
        adapter: MockApiAdapter(latency: Duration.zero),
      ),
    );

    test('serves the seeded questions, answers one and refuses a second answer', () async {
      final r = repo();
      final open = await r.list();
      expect([for (final q in open) q.id], ['pq-1', 'pq-2', 'pq-3']);
      final sent = await r.answer('pq-1', 'לגבי החניה: יש חניון.', clientId: 'cid-1');
      expect(sent.answersParkedQuestion, 'pq-1');
      expect(sent.body, 'לגבי החניה: יש חניון.');
      expect([for (final q in await r.list()) q.id], ['pq-2', 'pq-3']);
      expect((await r.list(conversationId: 'c3', all: true)).single.state, ParkedState.answered);
      await expectLater(r.answer('pq-1', 'שוב', clientId: 'cid-2'), throwsA(isA<AppError>().having((e) => e.code, 'code', 'parked_question_not_open')));
    });

    test('after 24 hours the answer is refused, and closing it works', () async {
      final r = repo();
      await expectLater(r.answer('pq-3', 'אפשר', clientId: 'cid-3'), throwsA(isA<AppError>().having((e) => e.code, 'code', 'whatsapp_window_closed')));
      await r.resolve('pq-3', ParkedResolution.answeredInChat);
      expect([for (final q in await r.list()) q.id], ['pq-1', 'pq-2']);
    });
  });
}

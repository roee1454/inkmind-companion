import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/bot_cards/data/bot_card_models.dart';
import 'package:companion/features/bot_cards/data/bot_cards_repository.dart';
import 'package:companion/features/bot_cards/logic/bot_card_format.dart';
import 'package:companion/features/bot_cards/screens/bot_cards_screen.dart';
import 'package:companion/features/bot_cards/widgets/thread_bot_cards.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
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
  Future<void> estimate(BotCard card, {required int priceMin, required int priceMax, required int durationMinutes, required int sessions}) => decide(card, {
    'action': 'estimate',
    'estimate': {'priceMin': priceMin, 'priceMax': priceMax, 'durationMinutes': durationMinutes, 'sessions': sessions},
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

BotCard approvalCard() => BotCard(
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

Future<void> pumpCards(WidgetTester tester, FakeBotCardsRepository repo) async {
  tester.view.physicalSize = const Size(390, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(overrides: [botCardsRepositoryProvider.overrideWithValue(repo)]);
  addTearDown(container.dispose);
  final router = GoRouter(
    initialLocation: '/bot-cards',
    routes: [
      GoRoute(path: '/bot-cards', builder: (_, _) => const BotCardsScreen()),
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
    testWidgets('shows each card with the buttons the server offers for it', (tester) async {
      await pumpCards(tester, FakeBotCardsRepository([estimateCard(), approvalCard(), proofCard(), healthCard()]));
      expect(find.text('נועה לוי'), findsOneWidget);
      expect(find.text('הערכת מחיר'), findsOneWidget);
      expect(find.text('פרח לוטוס עדין'), findsOneWidget);
      expect(find.text('6 ס״מ'), findsOneWidget);
      expect(button('לשלוח הערכה'), findsOneWidget);
      expect(button('צריך ייעוץ קודם'), findsOneWidget);
      expect(button('לא לקחת את העבודה'), findsOneWidget);
      expect(button('להציע מועד אחר'), findsOneWidget);
      expect(find.textContaining('עם מאיה'), findsOneWidget);
      expect(find.textContaining('₪300'), findsOneWidget);
      expect(button('לאשר תשלום'), findsOneWidget);
      expect(button('אדבר איתו/ה'), findsOneWidget);
      expect(find.textContaining('בהצהרה יש תשובה שדורשת תשומת לב'), findsOneWidget);
    });

    testWidgets('says so when nothing waits', (tester) async {
      await pumpCards(tester, FakeBotCardsRepository([]));
      expect(find.text('אין כרטיסים פתוחים'), findsOneWidget);
    });
  });

  group('a deposit to settle', () {
    testWidgets('shows the deposit and its three choices, and crediting asks first', (tester) async {
      final repo = FakeBotCardsRepository([settlementCard()]);
      await pumpCards(tester, repo);
      expect(find.text('הסדרת מקדמה'), findsOneWidget);
      expect(find.textContaining('₪400'), findsOneWidget);
      expect(button('להחזיר את המקדמה'), findsOneWidget);
      expect(button('המקדמה לא מוחזרת'), findsOneWidget);
      await tester.tap(button('זיכוי לתור הבא'));
      await settleCards(tester);
      expect(find.textContaining('זיכוי לתור הבא של הלקוח'), findsOneWidget);
      await tester.tap(button('אישור'));
      await settleCards(tester);
      expect(repo.calls, ['settlement/d2 {action: credit}']);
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

  group('deciding', () {
    testWidgets('an estimate needs a range, then goes out with the minutes and sessions, and the card leaves', (tester) async {
      final repo = FakeBotCardsRepository([estimateCard()]);
      await pumpCards(tester, repo);
      await tester.tap(button('לשלוח הערכה'));
      await settleCards(tester);
      expect(tester.widget<AppButton>(button('שליחת ההערכה')).onPressed, isNull);
      final fields = find.descendant(of: find.byType(AppTextField), matching: find.byType(EditableText));
      await tester.enterText(fields.at(0), '800');
      await tester.enterText(fields.at(1), '1200');
      await tester.pump();
      await tester.tap(find.text('3 שעות'));
      await tester.tap(find.text('2').last);
      await tester.pump();
      await tester.tap(button('שליחת ההערכה'));
      await settleCards(tester);
      expect(repo.calls, ['estimate/r1 {action: estimate, estimate: {priceMin: 800, priceMax: 1200, durationMinutes: 180, sessions: 2}}']);
      expect(find.text('נועה לוי'), findsNothing);
      expect(find.text('אין כרטיסים פתוחים'), findsOneWidget);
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

    testWidgets('the customer name opens the customer', (tester) async {
      await pumpCards(tester, FakeBotCardsRepository([estimateCard()]));
      await tester.tap(find.text('נועה לוי'));
      await settleCards(tester);
      expect(find.text('customer u1'), findsOneWidget);
    });
  });
}

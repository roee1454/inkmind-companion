import 'package:flutter_test/flutter_test.dart';

import 'package:companion/core/api/api_client.dart';
import 'package:companion/core/api/mock/mock_api_adapter.dart';
import 'package:companion/core/api/session_tokens.dart';
import 'package:companion/core/config/app_config.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/customers/data/customer_models.dart';
import 'package:companion/features/customers/data/customers_repository.dart';
import 'package:companion/features/customers/logic/customer_format.dart';
import 'package:companion/features/customers/logic/health_answers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  CustomersRepository repo() => CustomersRepository(
    ApiClient(
      config: const AppConfig(apiBaseUrl: 'http://unused', useMockApi: true),
      session: const NoSession(),
      adapter: MockApiAdapter(latency: Duration.zero),
    ).api,
  );

  group('customers against the offline server', () {
    test('lists everyone, most recently touched first', () async {
      final page = await repo().list();
      expect(page.items.length, 14);
      expect(page.items.first.id, 'cust-1');
      expect(page.nextCursor, isNull);
      final dana = page.items.first;
      expect(dana.lifecycle, Lifecycle.client);
      expect(dana.healthSigned, isTrue);
      expect(page.items.where((c) => c.isVip).map((c) => c.id), ['cust-3', 'cust-9']);
    });

    test('searches by name and by phone in any format', () async {
      final r = repo();
      expect((await r.list(query: 'דנה')).items.map((c) => c.id), ['cust-1']);
      expect((await r.list(query: '+972501234567')).items.map((c) => c.id), ['cust-1']);
      expect((await r.list(query: '052-765')).items.map((c) => c.id), ['cust-2']);
      expect((await r.list(query: 'קקקק')).items, isEmpty);
    });

    test('pages with a cursor and sorts by name', () async {
      final r = repo();
      final first = await r.list(limit: 5);
      expect(first.items.length, 5);
      expect(first.nextCursor, '5');
      final second = await r.list(limit: 5, cursor: first.nextCursor);
      expect(second.items.length, 5);
      expect(second.items.map((c) => c.id).toSet().intersection(first.items.map((c) => c.id).toSet()), isEmpty);
      final byName = await r.list(sort: CustomerSort.name);
      expect(byName.items.last.hasName, isFalse, reason: 'a customer without a name sorts last');
    });

    test('adds a customer, and refuses a phone that already exists', () async {
      final r = repo();
      final added = await r.create(const CustomerDraft(phone: '055-111-2222', name: 'אור ישראלי', source: 'instagram', isVip: true));
      expect(added.displayName, 'אור ישראלי');
      expect(added.lifecycle, Lifecycle.lead);
      expect((await r.list()).items.first.id, added.id);

      await expectLater(
        r.create(const CustomerDraft(phone: '+972501234567')),
        throwsA(isA<AppError>().having((e) => e.code, 'code', 'phone_taken')),
      );
      await expectLater(
        r.create(const CustomerDraft(phone: '  ')),
        throwsA(isA<AppError>().having((e) => e.fields['phone'], 'phone message', isNotNull)),
      );
    });

    test('edits a customer: sent fields change, empty text clears', () async {
      final r = repo();
      final saved = await r.update('cust-1', const CustomerDraft(phone: '050-123-4567', name: 'דנה לוי-כהן', email: '', source: 'referral', isVip: true));
      expect(saved.name, 'דנה לוי-כהן');
      expect(saved.email, isNull);
      expect(saved.source, 'referral');
      expect(saved.isVip, isTrue);
      expect((await r.get('cust-1')).isVip, isTrue);
    });

    test('a customer that does not exist is customer_not_found', () async {
      await expectLater(repo().get('nope'), throwsA(isA<AppError>().having((e) => e.code, 'code', 'customer_not_found')));
    });

    test('the card shows projects, payments and the money totals', () async {
      final o = await repo().overview('cust-1');
      expect(o.projects.length, 2);
      expect(o.projects.first.stage, 'in_progress');
      expect(o.payments.length, 5, reason: 'the project finance views, since the server has no overview route');
      expect(o.totals.paid, 2250);
      expect(o.totals.due, 1100);
      expect(o.totals.awaitingVerification, 350);
      final none = await repo().overview('cust-99');
      expect(none.projects, isEmpty);
      expect(none.totals.paid, 0);
    });
  });

  group('the blacklist against the offline server', () {
    test('a customer carries the mark: what happened, the note, who marked and when', () async {
      final all = {for (final c in (await repo().list()).items) c.id: c};
      expect(all['cust-1']!.blacklisted, isFalse);
      final byStaff = all['cust-2']!.blacklist!;
      expect(byStaff.reason, BlacklistReason.noShow);
      expect(byStaff.note, 'לא הגיע לשני תורים בלי להודיע מראש');
      expect(byStaff.byBot, isFalse);
      expect(byStaff.staffName, 'רואי חיילי');
      expect(byStaff.since, isNotNull);
      final byBot = all['cust-8']!.blacklist!;
      expect(byBot.reason, BlacklistReason.abusive);
      expect(byBot.byBot, isTrue);
      expect(byBot.staffName, isNull);
    });

    test('the list of marked customers has only them, the newest mark first', () async {
      final r = repo();
      expect((await r.list(blacklisted: true)).items.map((c) => c.id), ['cust-8', 'cust-2']);
      expect((await r.blacklisted()).map((c) => c.id), ['cust-8', 'cust-2']);
    });

    test('marking puts a customer on the list, editing keeps who and when, clearing takes them off', () async {
      final r = repo();
      final marked = await r.blacklist('cust-1', reason: BlacklistReason.unpleasant, note: '  ');
      expect(marked.blacklist!.reason, BlacklistReason.unpleasant);
      expect(marked.blacklist!.note, isNull, reason: 'an empty note is no note');
      expect(marked.blacklist!.byBot, isFalse);
      expect((await r.blacklisted()).first.id, 'cust-1');

      final edited = await r.blacklist('cust-1', reason: BlacklistReason.abusive, note: 'קילל את המקעקע בטלפון');
      expect(edited.blacklist!.reason, BlacklistReason.abusive);
      expect(edited.blacklist!.note, 'קילל את המקעקע בטלפון');
      expect(edited.blacklist!.since, marked.blacklist!.since);

      final cleared = await r.unblacklist('cust-1');
      expect(cleared.blacklisted, isFalse);
      expect((await r.blacklisted()).map((c) => c.id), ['cust-8', 'cust-2']);
    });

    test('"another reason" needs the note, and a customer that does not exist is refused', () async {
      final r = repo();
      await expectLater(
        r.blacklist('cust-1', reason: BlacklistReason.other),
        throwsA(isA<AppError>().having((e) => e.code, 'code', 'blacklist_note_required')),
      );
      expect((await r.get('cust-1')).blacklisted, isFalse);
      await expectLater(r.blacklist('nope', reason: BlacklistReason.noShow), throwsA(isA<AppError>().having((e) => e.code, 'code', 'customer_not_found')));
      await expectLater(r.unblacklist('nope'), throwsA(isA<AppError>().having((e) => e.code, 'code', 'customer_not_found')));
    });

    test('a reason the app does not know yet reads as "another reason"', () {
      expect(BlacklistReason.fromWire('no_show'), BlacklistReason.noShow);
      expect(BlacklistReason.fromWire('something_new'), BlacklistReason.other);
    });
  });

  group('how a mark reads', () {
    CustomerBlacklist mark(BlacklistReason reason, {String? note, bool byBot = false, String? staff = 'דנה כהן', DateTime? since}) =>
        CustomerBlacklist(reason: reason, note: note, since: since ?? DateTime(2030, 3, 9, 14), byBot: byBot, staffName: staff);

    test('the headline is the reason, and the note is the detail under it', () {
      final m = mark(BlacklistReason.noShow, note: 'פעמיים ברצף');
      expect(m.headline, 'הברזה מתור');
      expect(m.detail, 'פעמיים ברצף');
      expect(mark(BlacklistReason.abusive).detail, isNull);
    });

    test('"another reason" is headed by what staff wrote, not by the words "another reason"', () {
      final m = mark(BlacklistReason.other, note: 'צילם את המקעקע בלי רשות');
      expect(m.headline, 'צילם את המקעקע בלי רשות');
      expect(m.detail, isNull, reason: 'the note is not said twice');
      expect(mark(BlacklistReason.other).headline, 'סיבה אחרת');
    });

    test('a notice cuts a long note short; the card shows all of it', () {
      final long = 'א' * 200;
      final m = mark(BlacklistReason.other, note: long);
      expect(m.brief, '${'א' * 80}…');
      expect(m.headline, long);
      expect(m.inOwnWords, isTrue);
      expect(mark(BlacklistReason.noShow, note: long).brief, 'הברזה מתור');
    });

    test('the by-line says when and who: a member by name, or the bot', () {
      expect(blacklistByLine(mark(BlacklistReason.noShow)), 'סומן ב־09.03.2030 על ידי דנה כהן');
      expect(blacklistByLine(mark(BlacklistReason.abusive, byBot: true, staff: null)), 'סומן ב־09.03.2030 על ידי הבוט');
    });
  });

  group('the health declaration', () {
    test('every question comes in the order of the form, without what is not a question', () {
      final answers = healthAnswersOf({
        'האם יש לך אלרגיות?': 'לטקס',
        'שם מלא': 'דנה לוי',
        'האם את/ה נוטל/ת תרופות?': 'לא',
        'form_url': 'https://example.com/form',
        'שאלה ריקה': ' ',
        '_order': ['שם מלא', 'האם את/ה נוטל/ת תרופות?', 'האם יש לך אלרגיות?'],
      });
      expect([for (final a in answers) a.question], ['שם מלא', 'האם את/ה נוטל/ת תרופות?', 'האם יש לך אלרגיות?']);
      expect([for (final a in answers) a.alert], [false, false, true], reason: 'only a medical question answered with something');
    });

    test('lists and yes or no read as words, and no answers at all is an empty list', () {
      final answers = healthAnswersOf({
        'בעיות רפואיות': ['אסטמה', 'סוכרת'],
        'הריון': false,
        'סמים': true,
      });
      expect([for (final a in answers) a.answer], ['אסטמה, סוכרת', 'לא', 'כן']);
      expect([for (final a in answers) a.alert], [true, false, true]);
      expect(healthAnswersOf(null), isEmpty);
    });

    test('the customer carries them from the server', () async {
      final dana = await repo().get('cust-1');
      expect(dana.healthAnswers, hasLength(11));
      expect(dana.healthAnswers.where((a) => a.alert), hasLength(1));
    });
  });

  group('how customers read', () {
    test('phones are shown the Israeli way', () {
      expect(phoneDisplay('+972501234567'), '050-123-4567');
      expect(phoneDisplay('0501234567'), '050-123-4567');
      expect(phoneDisplay('050-123-4567'), '050-123-4567');
      expect(phoneDisplay('12345'), '12345');
    });

    test('initials come from the first and last word, never from a phone number', () {
      expect(initialsOf('דנה לוי'), 'דל');
      expect(initialsOf('נועה בן־דוד'), 'נב');
      expect(initialsOf('רון'), 'ר');
      expect(initialsOf('050-777-8899'), '');
    });

    test('money and quotes', () {
      expect(shekels(1250), '1,250');
      expect(shekels(0), '0');
      expect(shekels(1234567), '1,234,567');
      expect(quoteText(1800, 2400), '₪1,800–2,400');
      expect(quoteText(600, 600), '₪600');
      expect(quoteText(null, null), isNull);
    });

    test('a project line says how far it got', () {
      CustomerProject p(String stage, {int done = 0, int? est, String? lost, DateTime? next}) =>
          CustomerProject(id: 'p', title: 't', stage: stage, sessionsDone: done, estimatedSessions: est, due: 0, credit: 0, lostReason: lost, nextAppointmentAt: next);
      expect(projectMeta(p('in_progress', done: 2, est: 4, next: DateTime(2030, 12, 14))), '2 מתוך 4 מפגשים · תור הבא 14.12');
      expect(projectMeta(p('lost', lost: 'price')), 'המחיר היה גבוה מדי');
      expect(projectMeta(p('quoted')), '');
    });
  });
}

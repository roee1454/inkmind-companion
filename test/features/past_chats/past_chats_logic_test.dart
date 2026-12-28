import 'dart:convert';

import 'package:companion/features/past_chats/data/import_batches.dart';
import 'package:companion/features/past_chats/data/past_chat_models.dart';
import 'package:companion/features/past_chats/data/past_chats_file.dart';
import 'package:companion/features/past_chats/logic/import_choice.dart';
import 'package:companion/features/past_chats/logic/past_words.dart';
import 'package:flutter_test/flutter_test.dart';

import 'past_chats_support.dart';

void main() {
  PastChatsFile read(List<Map<String, Object?>> chats, {int noNumber = 0}) => parsePastChatsFile(jsonEncode(pastFile(chats, noNumber: noNumber)));

  group('the file', () {
    test('gives each chat with its names, oldest message first, and the newest chat first', () {
      final file = read([
        fileChat('+972500000001', name: ' דנה ', [said('2026-03-02', 'שנייה'), said('2026-03-01', 'ראשונה')]),
        fileChat('+972500000002', profileName: 'maya', [said('2026-05-01', 'היי')]),
        fileChat('+4915550000003', [said('2025-01-15', '', kind: 'image')]),
      ], noNumber: 2);
      expect(file.chats.map((c) => c.title), ['~maya', 'דנה', '\u200E+4915550000003']);
      expect(file.chats[1].messages.map((m) => m.body), ['ראשונה', 'שנייה']);
      expect(file.chats.last.messages.single.line, 'תמונה');
      expect(file.hiddenNumbers, 2);
      expect(file.since, DateTime.utc(2025, 1, 15, 10));
    });

    test('leaves out what the server would refuse, and a kind it does not know is not lost', () {
      final file = read([
        fileChat('0500000001', [said('2026-03-02', 'בלי קידומת')]),
        fileChat('+972500000002', []),
        fileChat('+972500000003', [said('2026-03-02', '', kind: 'poll')]),
      ]);
      expect(file.chats.single.messages.single.kind, PastKind.other);
    });

    test('says in words why another file cannot be used', () {
      Matcher says(PastChatsFileError e) => throwsA(isA<PastChatsFileError>().having((x) => x.message, 'message', e.message));
      expect(() => parsePastChatsFile('{"format":"else"}'), says(PastChatsFileError.wrongFile));
      expect(() => parsePastChatsFile(jsonEncode({...pastFile([]), 'version': 2})), says(PastChatsFileError.newer));
      expect(() => read([]), says(PastChatsFileError.empty));
      // Anything that is not JSON at all goes the same way through the reader.
      expect(readPastChatsFile(utf8.encode('PK\u0003')), says(PastChatsFileError.wrongFile));
      expect(readPastChatsFile(utf8.encode('{"format":"past-chats","version":1,"chats":[{"phone":5}]}')), says(PastChatsFileError.wrongFile));
    });
  });

  group('what to bring', () {
    final now = DateTime(2026, 12, 28);
    final file = read([
      fileChat('+972500000001', name: 'דנה', [said('2026-01-05', 'רוצה קעקוע'), said('2026-12-20', 'תודה')]),
      fileChat('+972500000002', name: 'אמא', [said('2026-08-01', 'מתי אתה בא לאכול?')]),
      fileChat('+972500000003', name: 'יוסי', [said('2025-02-01', 'כמה עולה?'), said('2025-02-02', 'אפשר לקבוע תור?')]),
    ]);

    test('offers the ranges shorter than the file, with how many chats each brings, and starts at half a year', () {
      final ranges = rangesOf(file, now);
      expect(ranges.map((r) => (r.label, r.chats)), [
        ('3 החודשים האחרונים', 1),
        ('חצי השנה האחרונה', 2),
        ('השנה האחרונה', 2),
        ('כל מה שבקובץ', 3),
      ]);
      expect(usualRange(ranges).label, 'חצי השנה האחרונה');
      expect(rangeFrom(file, DateTime(2025, 2)).chats, 3);
      // A file of one month has nothing to cut.
      final short = read([fileChat('+972500000001', [said('2026-12-20', 'היי')])]);
      expect(usualRange(rangesOf(short, now)).from, isNull);
    });

    test('cuts each chat to the range, and still knows a customer by what was written before it', () {
      final chosen = candidatesOf(file, DateTime(2026, 6));
      expect(chosen.map((c) => (c.chat.name, c.likely)), [('דנה', true), ('אמא', false)]);
      expect(chosen.first.chat.messages.single.body, 'תודה');
      expect(candidatesOf(file, null), hasLength(3));
    });

    test('tells a customer by one word of the trade, or by two of any appointment, or one from a number nobody saved', () {
      bool likely(String words, {String? name = 'גיל'}) =>
          readsLikeCustomer(read([fileChat('+972500000001', name: name, [said('2026-01-01', words)])]).chats.single);
      expect(likely('ראיתי את הקעקוע של גיל'), isTrue);
      expect(likely('מתי נפגשים?', name: 'רוני סקיצה'), isTrue);
      expect(likely('יש לי תור לרופא'), isFalse);
      expect(likely('אפשר תור? כמה עולה?'), isTrue);
      expect(likely('יש לכם תור פנוי?', name: null), isTrue);
      expect(likely('שבת שלום', name: null), isFalse);
      expect(likely('התורן אמר לא', name: null), isFalse);
      expect(likely('קניתי ביטוח', name: null), isFalse);
    });
  });

  group('the parts it is sent in', () {
    FileMessage message(int i, {int length = 10}) =>
        FileMessage(id: 'm$i', fromStudio: false, kind: PastKind.text, body: 'א' * length, sentAt: DateTime.utc(2026).add(Duration(minutes: i)));
    FileChat chat(int i, int messages, {int length = 10}) =>
        FileChat(phone: '+97250${1000000 + i}', name: null, messages: [for (var m = 0; m < messages; m++) message(m, length: length)]);

    test('hold every message once, and stay under what the server takes', () {
      final chats = [chat(1, 4500), for (var i = 2; i < 100; i++) chat(i, 3), chat(100, 40, length: 60000)];
      final batches = importBatches(chats);
      final sent = [
        for (final b in batches)
          for (final c in b.chats)
            for (final m in c['messages']! as List) '${c['phone']} ${(m as Map)['key']}',
      ];
      expect(sent.length, 4500 + 98 * 3 + 40);
      expect(sent.toSet().length, sent.length);
      expect(batches.fold(0, (n, b) => n + b.finished), chats.length);
      for (final b in batches) {
        expect(utf8.encode(jsonEncode({'chats': b.chats})).length, lessThan(5 * 1024 * 1024));
        expect(b.chats.length, lessThanOrEqualTo(200));
        expect(b.chats.every((c) => (c['messages']! as List).length <= 2000), isTrue);
      }
    });

    test('are as the server reads them', () {
      final file = read([
        fileChat('+972500000001', profileName: 'dana', [said('2026-03-01', '', kind: 'audio')]),
      ]);
      expect(importBatches(file.chats).single.chats.single, {
        'phone': '+972500000001',
        'name': null,
        'profileName': 'dana',
        'messages': [
          {'key': 'k-2026-03-01-', 'fromStudio': false, 'kind': 'audio', 'body': null, 'sentAt': '2026-03-01T10:00:00.000Z'},
        ],
      });
    });
  });

  test('a row says when with the year once it is another one', () {
    final now = DateTime(2026, 12, 28, 12);
    expect(pastTime(DateTime(2026, 9, 12, 10), now), '12.9');
    expect(pastTime(DateTime(2025, 9, 12, 10), now), '12.9.25');
    expect(chatsCount(1), 'שיחה אחת');
    expect(chatsCount(1200), '1,200 שיחות');
  });
}

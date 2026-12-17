import 'package:companion/core/contacts/vcard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads the formatted name and the first phone, without separators', () {
    const card = 'BEGIN:VCARD\r\nVERSION:3.0\r\nN:כהן;דניאל;;;\r\nFN:דניאל כהן\r\nitem1.TEL;type=CELL;type=pref:050-123 4567\r\nTEL;type=HOME:03-1111111\r\nEND:VCARD\r\n';
    expect(parseVCard(card), (name: 'דניאל כהן', phone: '0501234567'));
  });

  test('builds the name from N when there is no FN, and joins folded lines', () {
    const card = 'BEGIN:VCARD\nN:Levi;Dana;;;\nTEL:+972\n 501234567\nEND:VCARD';
    expect(parseVCard(card), (name: 'Dana Levi', phone: '+972501234567'));
  });

  test('a card without a phone gives nothing', () {
    expect(parseVCard('BEGIN:VCARD\nFN:No Phone\nEND:VCARD'), isNull);
  });
}

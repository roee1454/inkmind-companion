import 'package:companion/features/chats/logic/client_id.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a client id is a UUIDv7 that starts with the time it was made', () {
    final at = DateTime.utc(2026, 12, 16, 14);
    final id = newClientId(now: at);
    expect(id, matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
    final ms = int.parse(id.replaceAll('-', '').substring(0, 12), radix: 16);
    expect(ms, at.millisecondsSinceEpoch);
    expect(newClientId(now: at), isNot(id));
  });
}

import 'package:flutter_test/flutter_test.dart';

import 'payments_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('payments against the offline server', () {
    test('the standard studio owes money on three projects, largest debt first', () async {
      final o = await mockPaymentsRepository().overview();
      expect([for (final d in o.debts) d.due], [2500, 1100, 300]);
      expect(o.debts.every((d) => d.due > 0), isTrue);
      expect(o.totalDue, 3900);
      expect(o.debts.first.displayName, isNotEmpty);
    });

    test('only open appointments with an asked-for, unreceived deposit wait for a deposit, soonest first', () async {
      final o = await mockPaymentsRepository().overview();
      expect(o.deposits.length, 2);
      expect(o.deposits.every((d) => d.amount > 0), isTrue);
      expect(o.deposits.every((d) => d.status == 'pending' || d.status == 'confirmed'), isTrue);
      final starts = [for (final d in o.deposits) d.start];
      expect([...starts]..sort(), starts);
      expect(o.deposits.map((d) => d.customerName).every((n) => n.isNotEmpty), isTrue);
    });

    test('the unpaid_deposits preset has eight debts and fourteen missing deposits', () async {
      final o = await mockPaymentsRepository(preset: 'unpaid_deposits').overview();
      expect(o.debts.length, 8);
      expect(o.deposits.length, 14);
      expect(o.debts.first.due, 2200);
      expect(o.deposits.any((d) => d.chatId != null), isTrue);
    });

    test('marking a deposit as received takes it out of the list', () async {
      final r = mockPaymentsRepository();
      final before = await r.overview();
      final target = before.deposits.first;
      await r.markDepositPaid(target.appointmentId, amount: target.amount + 50);
      final after = await r.overview();
      expect(after.deposits.length, before.deposits.length - 1);
      expect(after.deposits.any((d) => d.appointmentId == target.appointmentId), isFalse);
    });
  });
}

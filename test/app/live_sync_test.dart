import 'dart:async';

import 'package:companion/app/live_sync.dart';
import 'package:companion/core/api/session_tokens.dart';
import 'package:companion/core/live/live_events.dart';
import 'package:companion/features/customers/data/customer_models.dart';
import 'package:companion/features/customers/data/customers_repository.dart';
import 'package:companion/features/customers/state/customers_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _CountingCustomers implements CustomersRepository {
  int lists = 0;

  @override
  Future<CustomerPage> list({String? query, CustomerSort sort = CustomerSort.recent, String? cursor, int limit = 50}) async {
    lists++;
    return const CustomerPage(items: []);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

void main() {
  test('a table change reloads the screens that show it, and only those', () async {
    final lines = StreamController<String>();
    final repo = _CountingCustomers();
    final container = ProviderContainer(
      overrides: [
        customersRepositoryProvider.overrideWithValue(repo),
        liveEventsProvider.overrideWithValue(LiveEvents(baseUrl: 'http://x', session: TokenHolder()..accessToken = 't', open: (_, _) => lines.stream)),
      ],
    );
    addTearDown(container.dispose);
    container.listen(liveSyncProvider, (_, _) {});
    container.listen(customerListProvider, (_, _) {});
    await container.read(customerListProvider.future);
    // The first line announces the connection, which reloads everything once.
    lines
      ..add('event: heartbeat')
      ..add('data: {}')
      ..add('');
    await Future<void>.delayed(const Duration(milliseconds: 700));
    final before = repo.lists;

    lines
      ..add('event: data.changed')
      ..add('data: {"table":"payments"}')
      ..add('');
    await Future<void>.delayed(const Duration(milliseconds: 700));
    expect(repo.lists, before, reason: 'payments do not show customers');

    lines
      ..add('event: data.changed')
      ..add('data: {"table":"customers"}')
      ..add('');
    await Future<void>.delayed(const Duration(milliseconds: 700));
    expect(repo.lists, before + 1);
    await lines.close();
  });
}

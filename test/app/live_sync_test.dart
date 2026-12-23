import 'package:companion/app/live_sync.dart';
import 'package:companion/core/api/session_tokens.dart';
import 'package:companion/core/live/live_stream.dart';
import 'package:companion/features/customers/data/customer_models.dart';
import 'package:companion/features/customers/data/customers_repository.dart';
import 'package:companion/features/customers/state/customers_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_stream_server.dart';

class _CountingCustomers implements CustomersRepository {
  int lists = 0;

  @override
  Future<CustomerPage> list({String? query, CustomerSort sort = CustomerSort.recent, String? cursor, int limit = 50, bool blacklisted = false}) async {
    lists++;
    return const CustomerPage(items: []);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

void main() {
  test('an entity change reloads the screens that show it, and only those', () async {
    final server = await FakeStreamServer.start();
    addTearDown(server.close);
    final repo = _CountingCustomers();
    final container = ProviderContainer(
      overrides: [
        customersRepositoryProvider.overrideWithValue(repo),
        liveStreamProvider.overrideWithValue(LiveStream(baseUrl: server.baseUrl, session: TokenHolder()..accessToken = 't')),
      ],
    );
    addTearDown(container.dispose);
    container.listen(liveSyncProvider, (_, _) {});
    container.listen(customerListProvider, (_, _) {});
    await container.read(customerListProvider.future);
    await server.connected(1);
    server.send({'type': 'live', 'cursor': '1:1'});
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final before = repo.lists;

    Map<String, dynamic> change(String entity) => {
      'type': 'changes',
      'cursor': '2:2',
      'changes': [
        {'entity': entity, 'id': 'x', 'op': 'upsert'},
      ],
    };
    server.send(change('payment'));
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(repo.lists, before, reason: 'payments do not show customers');

    server.send(change('customer'));
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(repo.lists, before + 1);

    server.send({'type': 'reset', 'cursor': '3:3'});
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(repo.lists, before + 2, reason: 'a reset reloads every screen');
  });
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inkmind_api/inkmind_api.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/api/problem_mapper.dart';
import 'import_batches.dart';
import 'past_chat_models.dart';

/// The calls behind the studio's WhatsApp history (BC-202). Plain calls, with the app's own models.
class PastChatsRepository {
  PastChatsRepository(this._api);
  final InkmindApi _api;

  static const _root = '/v1/past-chats';

  Future<PastChatsPage> list({String query = '', int limit = 50, String? cursor}) => guard(() async {
    final r = await _api.dio.get<Object?>(_root, queryParameters: {if (query.isNotEmpty) 'q': query, 'limit': limit, 'cursor': ?cursor});
    final json = r.data! as Map;
    return PastChatsPage(
      chats: [for (final c in json['items'] as List) _chat(c as Map)],
      total: json['total'] as int,
      nextCursor: json['nextCursor'] as String?,
    );
  });

  Future<PastChat> get(String id) => guard(() async => _chat((await _api.dio.get<Object?>('$_root/$id')).data! as Map));

  /// The newest messages; pass [before] (a message's id) for the ones before it. Oldest first in the result.
  Future<PastMessagesPage> messages(String id, {String? before, int limit = 50}) => guard(() async {
    final r = await _api.dio.get<Object?>('$_root/$id/messages', queryParameters: {'limit': limit, 'before': ?before});
    final json = r.data! as Map;
    return PastMessagesPage(messages: [for (final m in json['messages'] as List) _message(m as Map)], hasMore: json['hasMore'] as bool);
  });

  /// Brings chats in. Sending the same ones again adds nothing twice. Answers how many of them belong to people who
  /// already have a conversation here: those show above it, not in the archive.
  Future<int> bring(ImportBatch batch) => guard(() async {
    final r = await _api.dio.post<Object?>('$_root/import', data: {'chats': batch.chats});
    return (r.data! as Map)['joined'] as int;
  });

  Future<void> remove(String id) => guard(() async => _api.dio.delete<Object?>('$_root/$id'));

  /// Deletes the whole archive. A chat that became a conversation is part of it by now, and stays.
  Future<void> removeAll() => guard(() async => _api.dio.delete<Object?>(_root));
}

PastChat _chat(Map<Object?, Object?> c) {
  final id = c['id']! as String;
  return PastChat(
    id: id,
    name: c['name'] as String?,
    profileName: c['profileName'] as String?,
    phone: c['phone']! as String,
    conversationId: c['conversationId'] as String?,
    messageCount: c['messageCount']! as int,
    last: PastMessage(
      id: '$id-last',
      fromStudio: c['lastMessageFromStudio']! as bool,
      kind: PastKind.of(c['lastMessageKind']! as String),
      body: c['lastMessagePreview']! as String,
      sentAt: DateTime.parse(c['lastMessageAt']! as String),
    ),
  );
}

PastMessage _message(Map<Object?, Object?> m) => PastMessage(
  id: m['id']! as String,
  fromStudio: m['fromStudio']! as bool,
  kind: PastKind.of(m['kind']! as String),
  body: m['body']! as String,
  sentAt: DateTime.parse(m['sentAt']! as String),
);

final pastChatsRepositoryProvider = Provider<PastChatsRepository>((ref) => PastChatsRepository(ref.watch(apiClientProvider).api));

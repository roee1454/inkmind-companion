import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inkmind_api/inkmind_api.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/api/problem_mapper.dart';
import 'notification_models.dart';

/// Everything the notifications feature asks the server. Screens never see the generated DTOs.
class NotificationsRepository {
  NotificationsRepository(this._api);
  final InkmindApi _api;

  NotificationsApi get _notifications => _api.getNotificationsApi();

  /// Newest first. [kind] null lists every kind. Pass the previous page's `nextCursor` as [cursor].
  Future<NotificationPage> list({
    NotificationKind? kind,
    String? cursor,
    int limit = 30,
  }) => guard(() async {
    final page = (await _notifications.notificationsControllerList(
      kind: kind?.wire,
      limit: limit,
      cursor: cursor,
    )).data!;
    return NotificationPage(
      items: [
        for (final d in page.items)
          AppNotification(
            id: d.id,
            title: d.title,
            message: d.message,
            type: _typeOf(d.type.value),
            kind: _kindOf(d.kind.value),
            read: d.read,
            link: d.link,
            createdAt: d.createdAt,
          ),
      ],
      nextCursor: page.nextCursor,
    );
  });

  Future<int> unreadCount({NotificationKind? kind}) => guard(
    () async => (await _notifications.notificationsControllerUnreadCount(
      kind: kind?.wire,
    )).data!.count,
  );

  /// Marks read; returns how many were unread before.
  Future<int> markRead(NotificationSelector selector) => guard(
    () async => (await _notifications.notificationsControllerMarkRead(
      notificationSelectorDto: _dto(selector),
    )).data!.affected,
  );

  /// Deletes for everyone, for good; returns how many were deleted.
  Future<int> delete(NotificationSelector selector) => guard(
    () async => (await _notifications.notificationsControllerRemoveMany(
      notificationSelectorDto: _dto(selector),
    )).data!.affected,
  );

  NotificationSelectorDto _dto(NotificationSelector s) =>
      NotificationSelectorDto(
        ids: s.ids,
        kind: s.kind == null
            ? null
            : (s.kind == NotificationKind.system
                  ? NotificationSelectorDtoKindEnum.system
                  : NotificationSelectorDtoKindEnum.whatsappMessage),
        all: s.all ? true : null,
      );
}

/// An unknown value from a newer server is shown as a plain "info".
NotificationType _typeOf(String s) => switch (s) {
  'warning' => NotificationType.warning,
  'error' => NotificationType.error,
  'success' => NotificationType.success,
  _ => NotificationType.info,
};

NotificationKind _kindOf(String s) => s == 'whatsapp_message'
    ? NotificationKind.whatsapp
    : NotificationKind.system;

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => NotificationsRepository(ref.watch(apiClientProvider).api),
);

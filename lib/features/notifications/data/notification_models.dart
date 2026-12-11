/// How a notification looks: the server's four tones.
enum NotificationType { info, warning, error, success }

/// Where a notification comes from. The notifications page has a tab for each.
enum NotificationKind {
  system('system'),
  whatsapp('whatsapp_message');

  const NotificationKind(this.wire);

  /// The value the server sends and accepts.
  final String wire;
}

/// One notification, as the list needs it. Matches the server's `notification`. Notifications are shared by the whole team:
/// reading one reads it for everyone.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.kind,
    required this.read,
    required this.createdAt,
    this.link,
  });

  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final NotificationKind kind;
  final bool read;

  /// A route of the app (`/conversations/abc`, `/calendar`), not a web address. Null when there is nowhere to go.
  final String? link;
  final DateTime createdAt;

  bool get isWhatsApp => kind == NotificationKind.whatsapp;

  AppNotification copyWith({bool? read}) => AppNotification(
    id: id,
    title: title,
    message: message,
    type: type,
    kind: kind,
    read: read ?? this.read,
    link: link,
    createdAt: createdAt,
  );
}

/// One page of the list, newest first. [nextCursor] is passed back for the next page; null on the last one.
class NotificationPage {
  const NotificationPage({required this.items, this.nextCursor});
  final List<AppNotification> items;
  final String? nextCursor;
}

/// What an action applies to. Exactly one of the three, like the server demands, so an empty selector cannot exist.
class NotificationSelector {
  const NotificationSelector.ids(List<String> this.ids)
    : kind = null,
      all = false;
  const NotificationSelector.kind(NotificationKind this.kind)
    : ids = null,
      all = false;
  const NotificationSelector.everything() : ids = null, kind = null, all = true;

  final List<String>? ids;
  final NotificationKind? kind;
  final bool all;
}

/// The numbers on the tabs and on the navigation bar.
class UnreadCounts {
  const UnreadCounts({required this.total, required this.whatsapp});
  final int total;
  final int whatsapp;

  int get system => (total - whatsapp).clamp(0, total);
  static const zero = UnreadCounts(total: 0, whatsapp: 0);
}

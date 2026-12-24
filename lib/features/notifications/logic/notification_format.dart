import '../../../core/routing/route_guard.dart';
import '../../shell/destinations.dart';
import '../data/notification_models.dart';

String _two(int n) => n.toString().padLeft(2, '0');
DateTime _day(DateTime t) => DateTime(t.year, t.month, t.day);

/// The section a notification sits under: today, yesterday, the last week, earlier.
enum DayGroup {
  today('היום'),
  yesterday('אתמול'),
  week('השבוע האחרון'),
  earlier('קודם');

  const DayGroup(this.label);
  final String label;
}

DayGroup dayGroupOf(DateTime t, DateTime now) {
  final days = _day(now).difference(_day(t.toLocal())).inDays;
  if (days <= 0) return DayGroup.today;
  if (days == 1) return DayGroup.yesterday;
  if (days < 7) return DayGroup.week;
  return DayGroup.earlier;
}

/// The time on a row: "עכשיו", "לפני 5 דקות", the clock today, "אתמול 14:32", else the date.
String notificationTime(DateTime t, DateTime now) {
  final local = t.toLocal();
  final diff = now.difference(local);
  if (diff.inMinutes < 1) return 'עכשיו';
  if (diff.inMinutes < 60)
    return diff.inMinutes == 1 ? 'לפני דקה' : 'לפני ${diff.inMinutes} דקות';
  final clock = '${_two(local.hour)}:${_two(local.minute)}';
  final days = _day(now).difference(_day(local)).inDays;
  if (days <= 0) return clock;
  if (days == 1) return 'אתמול $clock';
  return '${local.day}.${local.month}.${local.year} $clock';
}

/// The time on a computer's row, which stands beside the name of its day: the same words within the hour, then the clock
/// alone today and yesterday, and the date with it further back.
String notificationTimeInDay(DateTime t, DateTime now) {
  final local = t.toLocal();
  if (now.difference(local).inMinutes < 60) return notificationTime(t, now);
  final clock = '${_two(local.hour)}:${_two(local.minute)}';
  return switch (dayGroupOf(t, now)) {
    DayGroup.today || DayGroup.yesterday => clock,
    _ when local.year == now.year => '${local.day}.${local.month} · $clock',
    _ => '${local.day}.${local.month}.${local.year}\n$clock',
  };
}

/// Rows grouped by day, in the order given (the server already sends newest first).
List<(DayGroup, List<AppNotification>)> groupByDay(
  List<AppNotification> items,
  DateTime now,
) {
  final out = <(DayGroup, List<AppNotification>)>[];
  for (final n in items) {
    final g = dayGroupOf(n.createdAt, now);
    if (out.isNotEmpty && out.last.$1 == g) {
      out.last.$2.add(n);
    } else {
      out.add((g, [n]));
    }
  }
  return out;
}

/// The in-app location of a notification's `link`, or null when the app has no such page.
///
/// The server writes its own routes (`/conversations/ID`; older notifications `/settings/ai`); the app's pages are
/// `/chats/ID` and `/settings/customer-bot`. Anything else is kept when it is one of the app's destinations.
String? appRouteForLink(String? link) {
  final raw = link?.trim();
  if (raw == null || raw.isEmpty || !raw.startsWith('/')) return null;
  final uri = Uri.tryParse(raw);
  if (uri == null) return null;
  final path = uri.path;
  final mapped = path.startsWith('/conversations/')
      ? '${Paths.chats}/${path.substring('/conversations/'.length)}'
      : path == '/conversations'
      ? Paths.chats
      : path == '/settings/ai' || path == '/settings/bot'
      ? '${Paths.settings}/customer-bot'
      : path;
  // The notifications page itself is where the user already is.
  if (mapped == Paths.notifications) return null;
  return destinationFor(mapped) == null ? null : mapped;
}

/// The conversation a notification leads to, or null when it leads elsewhere.
String? conversationOf(String? link) {
  final route = appRouteForLink(link);
  if (route == null) return null;
  final path = Uri.parse(route).path;
  return path.startsWith('${Paths.chats}/') ? path.substring(Paths.chats.length + 1) : null;
}

/// "2 התראות", "התראה אחת".
String notificationCount(int n) => n == 1 ? 'התראה אחת' : '$n התראות';

/// The numbers under the page title: "3 שלא נקראו" or "הכל נקרא".
String unreadSummary(int unread) => unread == 0
    ? 'הכל נקרא'
    : unread == 1
    ? 'אחת שלא נקראה'
    : '$unread שלא נקראו';

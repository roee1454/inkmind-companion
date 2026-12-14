import 'package:material_ui/material_ui.dart';

import '../../core/routing/route_guard.dart';
import '../../ui/ui.dart';

/// One page of the app: where it lives, what it is called and how it looks in the navigation.
class Destination {
  const Destination({required this.path, required this.label, required this.icon, this.tab = false});

  /// The path is the web URL, the in-app route and the deep link, all one string.
  final String path;
  final String label;
  final IconData icon;

  /// A tab of the phone's bottom bar; the rest are listed under "More".
  final bool tab;
}

/// The single list behind the bottom bar, the side navigation, the More sheet and the router.
const destinations = [
  Destination(path: Paths.chats, label: 'שיחות', icon: AppIcons.chat, tab: true),
  Destination(path: Paths.calendar, label: 'יומן', icon: AppIcons.calendar, tab: true),
  Destination(path: Paths.customers, label: 'לקוחות', icon: AppIcons.users, tab: true),
  Destination(path: Paths.projects, label: 'פרויקטים', icon: AppIcons.folder),
  Destination(path: Paths.payments, label: 'תשלומים', icon: AppIcons.wallet),
  Destination(path: Paths.notifications, label: 'התראות', icon: AppIcons.bell, tab: true),
  Destination(path: Paths.team, label: 'צוות', icon: AppIcons.team),
  Destination(path: Paths.closures, label: 'סגירות', icon: AppIcons.closures),
  Destination(path: Paths.faq, label: 'שאלות נפוצות', icon: AppIcons.helpCircle),
  Destination(path: Paths.botCards, label: 'כרטיסי החלטה', icon: AppIcons.sparkle),
  Destination(path: Paths.waitlist, label: 'רשימת המתנה', icon: AppIcons.clock),
  Destination(path: Paths.settings, label: 'הגדרות', icon: AppIcons.settings),
];

final tabDestinations = [for (final d in destinations) if (d.tab) d];
final moreDestinations = [for (final d in destinations) if (!d.tab) d];

/// The destination a location belongs to (`/chats/123` belongs to `/chats`), or null.
Destination? destinationFor(String location) {
  final path = Uri.parse(location).path;
  for (final d in destinations) {
    if (path == d.path || path.startsWith('${d.path}/')) return d;
  }
  return null;
}
